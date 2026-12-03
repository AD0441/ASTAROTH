import Foundation
import AstarothCore

public enum XLSXParser {
    static let transitional="http://schemas.openxmlformats.org/spreadsheetml/2006/main"
    static let strict="http://purl.oclc.org/ooxml/spreadsheetml/main"
    static func spreadsheet(_ node:XMLNode)->Bool { node.uri==transitional || node.uri==strict }
    static func children(_ node:XMLNode,_ name:String)->[XMLNode] { node.children.filter { spreadsheet($0) && $0.name==name } }
    static func richText(_ node:XMLNode)->String {
        if node.name=="t",spreadsheet(node) { return node.content }
        return node.children.filter { spreadsheet($0) && ["si","is","r","t"].contains($0.name) }.map(richText).joined()
    }
    static func canonical(_ node:XMLNode)->String {
        let attributes=node.attributes.sorted {$0.key<$1.key}.map { $0.key+"="+$0.value }.joined(separator:"|")
        return "{"+node.uri+"}"+node.name+"["+attributes+"]"+node.text+node.children.map(canonical).joined()
    }
    public static func parse(_ data:Data,limits:Limits=Limits(),modelByteLimit:Int=32*1024*1024) throws -> ParsedDocument {
        let package=try OPCPackage(data,limits:limits),main=try package.main()
        guard main.1=="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml" else { throw AstarothError.unsupported }
        return try parse(package,main:main.0,modelByteLimit:modelByteLimit)
    }
    static func parse(_ package:OPCPackage,main:String,modelByteLimit:Int=32*1024*1024) throws -> ParsedDocument {
        guard (1...32*1024*1024).contains(modelByteLimit) else {throw AstarothError.limit("presupuesto del modelo XLSX")}
        var modelBytes=0
        func charge(_ strings:[String?],overhead:Int=0) throws {
            // Six bytes per UTF8 byte bounds JSON control-character escapes.
            // Charge each logical occurrence, even when SST strings share storage.
            for value in strings { modelBytes += (value?.utf8.count ?? 0)*6 }
            modelBytes += overhead
            guard modelBytes<=modelByteLimit else {throw AstarothError.limit("modelo XLSX expandido antes de serializar")}
        }
        let root=try package.xml(main)
        guard spreadsheet(root),root.name=="workbook" else { throw AstarothError.invalid("libro SpreadsheetML") }
        let relationships=try package.relations(main)
        var incompleteValues=false
        var issues=Set<String>(),properties:[Property]=[],structure:[StructureBlock]=[]
        func check() throws {
            try Task.checkCancellation()
            guard ContinuousClock.now<package.deadline else { throw AstarothError.limit("tiempo de extracción XLSX") }
        }
        var sharedStringsPart=""
        func related(_ kind:String) throws -> XMLNode? {
            let matches=relationships.filter { $0.kind==kind && !$0.external }
            guard matches.count<=1 else { throw AstarothError.invalid("parte XLSX ambigua: "+kind) }
            guard let rel=matches.first else { return nil }
            let path=try package.resolve(rel.target,from:main)
            if kind=="sharedStrings" { sharedStringsPart=path }
            return try package.xml(path)
        }
        var strings:[String]=[],stringSources:[Location]=[]
        if let table=try related("sharedStrings") {
            guard spreadsheet(table),table.name=="sst" else { throw AstarothError.invalid("tabla de cadenas XLSX") }
            let items=children(table,"si")
            guard items.count<=100000 else { throw AstarothError.limit("100000 cadenas XLSX") }
            strings=try items.map { try SpreadsheetString.decoded(richText($0)) }
            stringSources=items.map { Location(sharedStringsPart,$0.path) }
        }
        var styles:[String]=[]
        if let table=try related("styles") {
            guard spreadsheet(table),table.name=="styleSheet" else { throw AstarothError.invalid("estilos XLSX") }
            let items=children(table,"cellXfs").flatMap { children($0,"xf") }
            guard items.count<=4096 else { throw AstarothError.limit("4096 estilos XLSX") }
            styles=items.map(canonical)
            try charge(styles.map(Optional.some),overhead:styles.count*32)
            properties.append(Property("XLSX:estilos",String(styles.count),.available,Location(main,"styles relacionados; sin resolver herencia")))
        }
        let declared=children(root,"sheets").flatMap { children($0,"sheet") }
        guard !declared.isEmpty,declared.count<=64 else { throw AstarothError.limit("1 a 64 hojas XLSX") }
        var names=Set<String>(),parts=Set<String>(),sheets:[SpreadsheetSheet]=[],cellCount=0
        for sheet in declared {
            try check()
            guard let name=sheet.attr("name"),!name.isEmpty,names.insert(name.lowercased()).inserted else { throw AstarothError.invalid("nombre de hoja ausente o duplicado") }
            let relationID=sheet.attr("id",uri:"http://schemas.openxmlformats.org/officeDocument/2006/relationships") ?? sheet.attr("id",uri:"http://purl.oclc.org/ooxml/officeDocument/relationships")
            guard let relation=relationships.first(where:{$0.id==relationID && $0.kind=="worksheet" && !$0.external}) else { throw AstarothError.invalid("hoja sin relación worksheet compatible") }
            let part=try package.resolve(relation.target,from:main)
            guard parts.insert(part).inserted else { throw AstarothError.invalid("parte de hoja duplicada") }
            let tree=try package.xml(part)
            guard spreadsheet(tree),tree.name=="worksheet" else { throw AstarothError.invalid("worksheet no válido") }
            var hiddenColumns=[Bool](repeating:false,count:16385),columnWork=0
            for column in children(tree,"cols").flatMap({children($0,"col")}) where ["1","true"].contains(column.attr("hidden") ?? "") {
                guard let min=Int(column.attr("min") ?? ""),let max=Int(column.attr("max") ?? ""),min>=1,max<=16384,min<=max else { throw AstarothError.invalid("columnas XLSX") }
                columnWork += max-min+1;guard columnWork<=100000 else { throw AstarothError.limit("rangos de columnas XLSX") }
                for index in min...max { hiddenColumns[index]=true }
            }
            var cells:[SpreadsheetCell]=[],addresses=Set<String>()
            for row in children(tree,"sheetData").flatMap({children($0,"row")}) {
                let hiddenRow=["1","true"].contains(row.attr("hidden") ?? "")
                for cell in children(row,"c") {
                    try check();cellCount += 1
                    guard cellCount<=100000 else { throw AstarothError.limit("100000 celdas por libro") }
                    guard let address=cell.attr("r"),let position=CellAddress(address),addresses.insert(address).inserted else { throw AstarothError.invalid("celda sin dirección A1 válida o duplicada") }
                    if let rowID=row.attr("r"),Int(rowID) != position.row { throw AstarothError.invalid("celda fuera de su fila declarada") }
                    let values=children(cell,"v"),formulas=children(cell,"f")
                    guard values.count<=1,formulas.count<=1 else { throw AstarothError.invalid("valor o fórmula de celda duplicados") }
                    let kind=cell.attr("t") ?? "n",raw=values.first?.content
                    var value=raw,valueSource:Location?
                    if ["str","d"].contains(kind),let raw { value=try SpreadsheetString.decoded(raw) }
                    if kind=="s" {
                        if let raw,let index=Int(raw),strings.indices.contains(index) { value=strings[index];valueSource=stringSources[index] }
                        else { value=nil;incompleteValues=true;issues.insert("Índices de cadenas compartidas no legibles; celdas no disponibles.") }
                    } else if kind=="inlineStr" { value=try children(cell,"is").first.map { try SpreadsheetString.decoded(richText($0)) } }
                    else if !["n","b","e","str","d"].contains(kind) { incompleteValues=true;issues.insert("Tipos de celda no soportados; se conserva su valor original.") }
                    let formula=formulas.first
                    let formulaKind=formula?.attr("t")
                    if formula != nil && !(formulaKind == nil || formulaKind=="normal") { issues.insert("Fórmulas compartidas, matriciales o de tabla conservadas sin expansión; fuera de métricas de fórmulas.") }
                    let style=cell.attr("s").flatMap(Int.init)
                    if cell.attr("s") != nil && (style == nil || !styles.indices.contains(style ?? -1)) { issues.insert("Índices de estilo no resueltos; sin interpretación visual del formato.") }
                    var model=SpreadsheetCell(address:address,kind:kind,rawValue:raw,value:value,formula:formula.map(\.content),formulaKind:formulaKind,formulaAttributes:formula?.attributes ?? [:],styleIndex:style,hidden:hiddenRow || hiddenColumns[position.column],source:Location(part,name+"!"+address+" · "+cell.path))
                    model.valueSource=valueSource
                    try charge([model.address,model.kind,model.rawValue,model.value,model.formula,model.formulaKind,model.source.part,model.source.path,model.valueSource?.part,model.valueSource?.path]+model.formulaAttributes.flatMap {[$0.key,$0.value]},overhead:512)
                    cells.append(model)
                }
            }
            cells.sort { let a=CellAddress($0.address)!,b=CellAddress($1.address)!;return (a.row,a.column)<(b.row,b.column) }
            let merged=children(tree,"mergeCells").flatMap { children($0,"mergeCell") }.compactMap { $0.attr("ref") }
            guard merged.count<=10000 else { throw AstarothError.limit("10000 rangos combinados") }
            for range in merged { guard range.split(separator:":").allSatisfy({CellAddress(String($0)) != nil}),range.split(separator:":").count<=2 else { throw AstarothError.invalid("rango combinado no válido") } }
            let state=sheet.attr("state") ?? "visible",dimension=children(tree,"dimension").first?.attr("ref")
            sheets.append(SpreadsheetSheet(name:name,part:part,state:state,dimension:dimension,mergedRanges:merged,cells:cells))
            structure.append(StructureBlock("Hoja \(name) · \(state) · \(cells.count) celdas · \(merged.count) rangos combinados",source:Location(part,"/worksheet")))
            if !children(tree,"extLst").isEmpty { issues.insert("Extensiones de hoja presentes; sin interpretar todas sus funciones.") }
        }
        var media=Set(package.parts.keys.filter { $0.hasPrefix("xl/media/") })
        var externalCount=0
        for path in package.parts.keys.sorted() where path.hasSuffix(".rels") {
            try check()
            let owner:String
            if path=="_rels/.rels" { owner="" }
            else {
                guard let range=path.range(of:"/_rels/") else { continue }
                owner=String(path[..<range.lowerBound])+"/"+String(path[range.upperBound...].dropLast(5))
            }
            for relation in try package.relations(owner) {
                if relation.external { externalCount += 1;continue }
                if relation.kind=="image" { media.insert(try package.resolve(relation.target,from:owner)) }
            }
        }
        if externalCount>0 { issues.insert("\(externalCount) relaciones externas registradas; no se abrieron.") }
        var resources:[Resource]=[]
        for part in media.sorted() {
            guard let bytes=package.parts[part] else { issues.insert(ExtractionIssue.missingResource);continue }
            resources.append(Resource(part,bytes.count,Hashing.sha256(bytes)))
        }
        for relation in try package.relations("") where !relation.external && ["core-properties","extended-properties","custom-properties"].contains(relation.kind) {
            let path=try package.resolve(relation.target,from:"")
            let metadata:XMLNode
            do { metadata=try package.xml(path) }
            catch is CancellationError { throw CancellationError() }
            catch let error as AstarothError {
                if case .limit=error { throw error }
                if case .invalid(let reason)=error,reason.contains("DTD") || reason.contains("entidad") { throw error }
                issues.insert("Metadatos opcionales no legibles: "+relation.kind);continue
            }
            if relation.kind=="custom-properties" {
                for property in metadata.children where property.name=="property" {
                    guard let name=property.attr("name"),!name.isEmpty else {issues.insert("Propiedad personalizada sin nombre; no se compara.");continue}
                    for value in property.children {
                        guard value.children.isEmpty else {issues.insert("Propiedades personalizadas compuestas conservadas en XML; fuera del método exacto.");continue}
                        let key="custom:"+name+"|{"+value.uri+"}"+value.name
                        try charge([key,value.content,path,value.path],overhead:128)
                        properties.append(Property(key,value.content,.available,Location(path,value.path)))
                    }
                }
            } else {
                try metadata.walk { node in
                    if node.children.isEmpty {
                        let key="{"+node.uri+"}"+node.name
                        try charge([key,node.content,path,node.path],overhead:128)
                        properties.append(Property(key,node.content,.available,Location(path,node.path)))
                    }
                }
            }
        }
        let definedNodes=children(root,"definedNames").flatMap { children($0,"definedName") }
        let defined:[String]=definedNodes.map { node in
            let name=node.attr("name") ?? ""
            let scope=node.attr("localSheetId") ?? "global"
            return "\(name) [hoja=\(scope)]=\(node.content)"
        }
        try charge(defined.map { Optional($0) },overhead:defined.count*32)
        for sheet in sheets { try charge([sheet.name,sheet.part,sheet.state,sheet.dimension]+sheet.mergedRanges.map(Optional.some),overhead:256) }
        let coverage=[Property("XLSX:hojas/celdas","Hasta 64 hojas y 100000 celdas explícitas; sin recalcular fórmulas ni fechas; valores de caché pueden estar desactualizados.",.available,Location(main,"/workbook")),Property("XLSX:estilos","Índices y xf originales; sin cascada visual ni equivalencia de formatos.",.available,Location(main,"styles")),Property("XLSX:funciones no interpretadas","Gráficos, tablas dinámicas, objetos, comentarios y formato condicional completos",.unsupported,Location(main,"/"))]
        var parsed=ParsedDocument(mainPart:main,properties:properties,segments:[],identifiers:[],resources:resources,structure:structure,parts:package.parts.keys.sorted(),coverage:coverage,issues:issues.sorted())
        parsed.parserVersion="xlsx-1"
        parsed.workbook=SpreadsheetBook(date1904:["1","true"].contains(children(root,"workbookPr").first?.attr("date1904") ?? ""),sheets:sheets,styles:styles,definedNames:defined)
        parsed.workbook?.incompleteValues=incompleteValues
        return parsed
    }
}
