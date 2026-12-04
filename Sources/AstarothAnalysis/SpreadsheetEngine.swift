import Foundation
import AstarothCore

struct SpreadsheetIndex: Sendable {
    var values:[String:[SpreadsheetCell]]=[:],formulas:[String:[SpreadsheetCell]]=[:],shifted:[String:[SpreadsheetCell]]=[:]
    let cost:Int
    var unsupported=0
    let partial:Bool
    init(_ document:DocumentSnapshot,deadline:ContinuousClock.Instant?=nil) throws {
        guard let book=document.parsed.workbook else { throw AstarothError.invalid("se requiere XLSX") }
        cost=book.cellsCount;partial=book.incompleteValues
        for sheet in book.sheets {
            for cell in sheet.cells {
                try Task.checkCancellation()
                if let deadline,ContinuousClock.now>=deadline {throw AstarothError.limit("tiempo de comparación Excel")}
                if let key=SpreadsheetEngine.savedValueKey(cell) {
                    if values[key,default:[]].count<8 { values[key,default:[]].append(cell) }
                }
                if cell.supportsFormula,let formula=cell.formula {
                    if formulas[formula,default:[]].count<8 { formulas[formula,default:[]].append(cell) }
                    if let signature=FormulaSignature.local(formula,at:cell.address) {
                        if shifted[signature,default:[]].count<8 { shifted[signature,default:[]].append(cell) }
                    } else { unsupported += 1 }
                } else if cell.isFormula { unsupported += 1 }
            }
        }
    }
}
public enum SpreadsheetEngine {
    static func savedValueKey(_ cell:SpreadsheetCell)->String? {
        guard let value=cell.value,!value.isEmpty,["n","s","inlineStr","str","b","e","d"].contains(cell.kind) else {return nil}
        let kind=["s","inlineStr","str"].contains(cell.kind) ? "s":cell.kind
        return kind+"|"+String(value.utf8.count)+":"+value
    }
    public static let limits="xlsx-compare-1. Jaccard de conjuntos únicos, independiente de la posición. Valores: tipo y texto guardado exactos, incluida caché de fórmulas; puede estar desactualizada. Fórmulas: texto original exacto solo de fórmulas normales. Referencias locales: firma léxica de A1, anclajes absolutos y desplazamientos; admite operadores y funciones sin interpretarlas, excluye cadenas, nombres definidos, hojas externas, tablas y sintaxis no soportada. No demuestra equivalencia matemática. Hasta 100 grupos por método y 8 ubicaciones por lado. La referencia XLSX descuenta claves del mismo método; no atribuye copia o autoría."
    static func metric(_ a:Set<String>,_ b:Set<String>,reference:Set<String>?=nil)->TextMetric {
        let x=reference.map { a.subtracting($0) } ?? a,y=reference.map { b.subtracting($0) } ?? b
        return TextMetric(shared:x.intersection(y).count,union:x.union(y).count,left:x.count,right:y.count,excludedLeft:reference.map { a.intersection($0).count } ?? 0,excludedRight:reference.map { b.intersection($0).count } ?? 0)
    }
    static func metrics(_ a:SpreadsheetIndex,_ b:SpreadsheetIndex,reference:SpreadsheetIndex?)->SpreadsheetMetrics {
        let av=Set(a.values.keys),bv=Set(b.values.keys),af=Set(a.formulas.keys),bf=Set(b.formulas.keys),asf=Set(a.shifted.keys),bsf=Set(b.shifted.keys)
        return SpreadsheetMetrics(values:metric(av,bv),formulas:metric(af,bf),shifted:metric(asf,bsf),adjustedValues:reference.map { metric(av,bv,reference:Set($0.values.keys)) },adjustedFormulas:reference.map { metric(af,bf,reference:Set($0.formulas.keys)) },adjustedShifted:reference.map { metric(asf,bsf,reference:Set($0.shifted.keys)) },unsupportedFormulasLeft:a.unsupported,unsupportedFormulasRight:b.unsupported,partial:a.partial || b.partial || reference?.partial == true || a.unsupported>0 || b.unsupported>0 || (reference?.unsupported ?? 0)>0)
    }
    public static func compare(_ left:DocumentSnapshot,_ right:DocumentSnapshot,reference:DocumentSnapshot?=nil,limits:Limits=Limits()) throws -> Comparison {
        let deadline=ContinuousClock.now.advanced(by:.seconds(limits.seconds))
        try Task.checkCancellation()
        guard ContinuousClock.now<deadline else {throw AstarothError.limit("tiempo de comparación Excel")}
        let a=try SpreadsheetIndex(left,deadline:deadline),b=try SpreadsheetIndex(right,deadline:deadline)
        let ref=try reference.flatMap { $0.parsed.workbook == nil ? nil:try SpreadsheetIndex($0,deadline:deadline) }
        let stats=metrics(a,b,reference:ref)
        var findings:[Finding]=[]
        func source(_ side:String,_ doc:DocumentSnapshot,_ value:String,_ locations:[Location])->SourceEvidence {
            let display=String(value.prefix(12000))+(value.count>12000 ? "\n[Vista abreviada a 12000 caracteres; consulta la celda o el original.]":"")
            return SourceEvidence(side,doc.sha256,display,locations)
        }
        for (dimension,x,y,referenceKeys) in [
            ("Valores Excel",a.values,b.values,ref.map { Set($0.values.keys) }),
            ("Fórmulas Excel",a.formulas,b.formulas,ref.map { Set($0.formulas.keys) }),
            ("Referencias Excel",a.shifted,b.shifted,ref.map { Set($0.shifted.keys) })
        ] {
            let shared=Set(x.keys).intersection(y.keys)
            let denominator=Set(x.keys).union(y.keys).count
            for key in shared.sorted().prefix(100) {
                try Task.checkCancellation()
                guard ContinuousClock.now<deadline else {throw AstarothError.limit("tiempo de comparación Excel")}
                guard let ac=x[key],let bc=y[key],let first=ac.first else { continue }
                let original=dimension=="Referencias Excel" ? "Patrón A1: "+key:dimension=="Valores Excel" ? first.value ?? "":first.formula ?? ""
                func occurrences(_ cells:[SpreadsheetCell])->[SourceOccurrence] {
                    cells.map { cell in
                        let value=dimension=="Valores Excel" ? cell.value ?? "":cell.formula ?? ""
                        return SourceOccurrence(value:String(value.prefix(12000))+(value.count>12000 ? "\n[Abreviado; original conservado.]":""),location:cell.source)
                    }
                }
                var sources=[source("A",left,original,ac.flatMap { [$0.source]+($0.valueSource.map {[$0]} ?? []) }),source("B",right,dimension=="Valores Excel" ? bc.first?.value ?? "":bc.first?.formula ?? "",bc.flatMap { [$0.source]+($0.valueSource.map {[$0]} ?? []) })]
                sources[0].occurrences=occurrences(ac);sources[1].occurrences=occurrences(bc)
                if dimension=="Referencias Excel" {sources[1].value="Patrón A1: "+key}
                let inReference=referenceKeys?.contains(key)==true
                if inReference,let reference,let ref {
                    let rc=dimension=="Valores Excel" ? ref.values[key]:dimension=="Fórmulas Excel" ? ref.formulas[key]:ref.shifted[key]
                    if let rc {
                        var item=source("Referencia",reference,dimension=="Referencias Excel" ? "Patrón A1: "+key:dimension=="Valores Excel" ? rc.first?.value ?? "":rc.first?.formula ?? "",rc.flatMap { [$0.source]+($0.valueSource.map {[$0]} ?? []) })
                        item.occurrences=occurrences(rc);sources.append(item)
                    }
                }
                findings.append(Finding(dimension:dimension,description:(dimension=="Referencias Excel" ? "Patrón de referencias locales compartido":"Contenido guardado compartido")+(inReference ? " · presente en la referencia":""),sources:sources,method:dimension=="Referencias Excel" ? "xlsx-local-a1-1":"xlsx-exact-1",numerator:1,denominator:denominator,coverage:"\(min(100,shared.count)) de \(shared.count) grupos compartidos retenidos; hasta 8 celdas por lado. Fórmulas fuera del método local: A \(a.unsupported), B \(b.unsupported).",limitations:Self.limits))
            }
        }
        if left.sha256==right.sha256 { findings.append(Finding(dimension:"Identidad binaria",description:"Los bytes adquiridos tienen el mismo SHA-256.",sources:[source("A",left,left.sha256,[Location("(bytes)","/")]),source("B",right,right.sha256,[Location("(bytes)","/")])],method:"SHA-256",numerator:1,denominator:1,coverage:"Todos los bytes adquiridos",limitations:"No identifica a su autor ni una infracción.")) }
        let bp=Dictionary(grouping:right.parsed.properties.filter { $0.state == .available },by:{$0.key+"\0"+($0.original ?? "")})
        for property in left.parsed.properties.prefix(2000) where property.state == .available {
            if let value=property.original,!value.isEmpty,let other=bp[property.key+"\0"+value] {
                findings.append(Finding(dimension:"Metadatos",description:"Valor declarado compartido: "+property.key,sources:[source("A",left,value,[property.source]),source("B",right,value,other.prefix(8).map(\.source))],method:"exact-property-1",numerator:1,denominator:left.parsed.properties.count,coverage:"Propiedades declaradas extraídas; no ausencias.",limitations:"Datos declarados, sin identidad de persona ni cronología verificadas."))
            }
        }
        let bm=Dictionary(grouping:right.parsed.resources,by:\.sha256)
        for media in left.parsed.resources.prefix(200) {
            if let other=bm[media.sha256] { findings.append(Finding(dimension:"Recursos",description:"Recurso incorporado binariamente idéntico",sources:[source("A",left,media.sha256,[Location(media.part,"/(bytes)")]),source("B",right,media.sha256,other.map { Location($0.part,"/(bytes)") })],method:"SHA-256 · resource-1",numerator:1,denominator:left.parsed.resources.count,coverage:"Hasta 200 recursos A; inventario de recursos XLSX.",limitations:"Puede ser un logotipo o recurso de la plantilla.")) }
        }
        var result=Comparison(configuration:AnalysisConfiguration(),leftHash:left.sha256,rightHash:right.sha256,referenceHash:reference?.sha256,binaryEqual:left.sha256==right.sha256,raw:TextMetric(shared:0,union:0,left:0,right:0),adjusted:nil,findings:findings.sorted { ($0.dimension,$0.id)<($1.dimension,$1.id) },limitations:[Self.limits,"Texto de párrafos DOCX no aplicable a XLSX; las métricas Excel se muestran por separado."])
        result.spreadsheet=stats
        try Task.checkCancellation()
        guard ContinuousClock.now<deadline else {throw AstarothError.limit("tiempo de comparación Excel")}
        return result
    }
}
