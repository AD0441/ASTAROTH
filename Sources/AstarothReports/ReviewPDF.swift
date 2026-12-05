import Foundation
import CoreGraphics
import CoreText
import AstarothCore
import AstarothAnalysis

public enum ReviewPDF {
    struct Block { enum Style { case title,heading,body,mono };let text:String;let style:Style }
    static func content(_ project:Project,at date:Date) throws -> [Block] {
        var blocks:[Block]=[],bytes=0
        func add(_ text:String,_ style:Block.Style = .body) throws {
            try Task.checkCancellation();bytes += text.utf8.count
            guard bytes<=16*1024*1024 else { throw AstarothError.limit("16 MiB de texto del informe PDF; usa JSON para el conjunto completo") }
            blocks.append(Block(text:text.isEmpty ? "(vacío)":text,style:style))
        }
        func name(_ id:UUID)->String { project.documents.first { $0.id==id }?.name ?? "Documento retirado (\(id.uuidString))" }
        func metric(_ title:String,_ value:TextMetric) throws {
            let percent=value.score.map { String(format:"%.2f %%",locale:Locale(identifier:"en_US_POSIX"),$0*100) } ?? (value.unavailableReason ?? "No disponible (unión vacía)")
            try add("\(title): \(percent). Grupos compartidos \(value.shared), unión \(value.union); A \(value.left), B \(value.right). Excluidos por referencia: A \(value.excludedLeft), B \(value.excludedRight).")
        }
        let subjects=project.documents.filter { $0.role == .subject }
        let pair:PairAnalysis?
        if let active=project.activePair { pair=active }
        else if let comparison=project.comparison,subjects.count == 2 {
            pair=PairAnalysis(leftID:subjects[0].id,rightID:subjects[1].id,comparison:comparison,passages:try PassageEngine.run(subjects[0],subjects[1],reference:project.documents.first { $0.role == .reference }))
        } else { pair=nil }
        let comparison=pair?.comparison ?? project.comparison
        func sourceID(_ id:UUID)->String {
            guard let index=project.documents.firstIndex(where: { $0.id == id }) else { return name(id) }
            return "[D\(index+1)] "+name(id)
        }
        guard comparison != nil || project.corpus != nil || !(project.reviewEvents ?? []).isEmpty else { throw AstarothError.invalid("sin resultados o anotaciones para el informe") }
        try add("ASTAROTH",.title);try add("Informe de revisión documental",.heading);try add(project.name,.heading)
        try add("Generado (UTC): "+date.ISO8601Format()+"\nMétodo textual: "+project.configuration.version+" / "+project.configuration.normalization)
        try add("Este informe reúne hechos observados, fuentes y anotaciones manuales. Una coincidencia no demuestra copia, autoría o intención. No es una certificación ni una conclusión automática.")
        let global=GlobalReview.build(project)
        try add("Resumen global",.heading)
        try add("Archivos sujetos: DOCX \(global.docx), PDF \(global.pdf), XLSX \(global.xlsx). Pares compatibles \(global.comparable), calculados \(global.calculated), pendientes \(global.pending), parciales \(global.partial).")
        try add("Anotaciones vigentes \(global.currentAnnotations), requieren contraste \(global.contrast), marcadores \(global.bookmarks). Son estados manuales por contexto, no revisión completa de todos los pares. Contextos históricos: \(global.historicalAnnotations).")
        try add("Cada métrica conserva su método y denominador. No se promedian texto, fórmulas e imágenes ni se calcula probabilidad de plagio.")
        try add("Fuentes adquiridas",.heading)
        for document in project.documents {
            if let pdf=document.parsed.pdf {try add("PDF: \(pdf.pages.count) páginas; \(pdf.pages.filter {$0.state != .available}.count) sin texto extraíble. Orden PDFKit, sin OCR ni recomposición de columnas o guiones.")}
            try add(sourceID(document.id)+" · "+document.format+" - "+(document.role == .reference ? "Referencia común":"Documento a revisar"))
            try add("ID: "+document.id.uuidString+"\nSHA-256: "+document.sha256,.mono)
            try add("Adquisición UTC: "+document.acquiredAt.ISO8601Format()+". Bytes: \(document.bytes.count).")
            for issue in document.parsed.issues { try add("Cobertura de extracción: "+issue) }
        }
        if let comparison {
            try add("Par revisado",.heading)
            if let pair { try add("A: "+sourceID(pair.leftID)+"\nB: "+sourceID(pair.rightID)) }
            else {
                let subjects=project.documents.filter { $0.role == .subject }
                if subjects.count == 2 { try add("A: "+subjects[0].name+"\nB: "+subjects[1].name) }
            }
            try add("Identidad binaria del documento: "+(comparison.binaryEqual ? "mismos bytes":"bytes diferentes"))
            if let sheet=comparison.spreadsheet {
                try metric("Valores guardados Excel",sheet.values);try metric("Fórmulas exactas Excel",sheet.formulas);try metric("Patrones A1 Excel",sheet.shifted)
                if let value=sheet.adjustedValues { try metric("Valores Excel ajustados",value) }
                if let value=sheet.adjustedFormulas { try metric("Fórmulas Excel ajustadas",value) }
                if let value=sheet.adjustedShifted { try metric("Patrones A1 ajustados",value) }
                try add("Cobertura Excel "+(sheet.partial ? "parcial":"dentro del alcance declarado")+". Fuera del método local: A \(sheet.unsupportedFormulasLeft), B \(sheet.unsupportedFormulasRight) fórmulas.")
            } else {
                try metric("Texto bruto",comparison.raw)
                if let adjusted=comparison.adjusted { try metric("Texto ajustado por referencia",adjusted) }
                else { try add("Sin referencia DOCX/PDF compatible para el ajuste textual.") }
            }
            if let coverage=pair?.textCoverage {
                try add("Cobertura de palabras por documento",.heading)
                func coverageSide(_ side:String,_ value:WordCoverage) throws {
                    let percent=value.score.map {String(format:"%.2f %%",locale:Locale(identifier:"en_US_POSIX"),$0*100)} ?? "No disponible"
                    try add("\(side): \(percent); \(value.sharedWords) palabras compartidas / \(value.words) palabras extraídas. En bloques de menos de tres palabras: \(value.words-value.wordsInGroups).")
                    if let reason=value.unavailableReason {try add(reason)}
                    if let reason=value.adjustedUnavailableReason {try add("Ajuste: "+reason)}
                    if let excluded=value.referenceWords,let outside=value.sharedOutsideReference,let base=value.adjustedDenominator {
                        let adjusted=value.adjustedScore.map {String(format:"%.2f %%",locale:Locale(identifier:"en_US_POSIX"),$0*100)} ?? "No disponible"
                        try add("\(side), excluyendo referencia: \(adjusted); \(outside) / \(base) palabras. Posiciones cubiertas por referencia excluidas: \(excluded).")
                    }
                }
                try coverageSide("A",coverage.left);try coverageSide("B",coverage.right)
                try add(TextCoverageEngine.explanation)
            }
            if let range=pair?.rangeComparison,let pair,
               let left=project.documents.first(where:{$0.id==pair.leftID}),let right=project.documents.first(where:{$0.id==pair.rightID}) {
                try add("Rangos Excel alineados",.heading)
                try add("A: "+range.leftSelection.sheetPart+"!"+range.leftSelection.range+"\nB: "+range.rightSelection.sheetPart+"!"+range.rightSelection.range)
                try add("\(range.rows) filas × \(range.columns) columnas. "+SpreadsheetRangeEngine.explanation)
                let a=try SpreadsheetRangeEngine.cells(left,selection:range.leftSelection),b=try SpreadsheetRangeEngine.cells(right,selection:range.rightSelection)
                for cell in range.cells {
                    try add("A \(cell.leftAddress) / B \(cell.rightAddress) · valor: \(cell.value.rawValue); fórmula: \(cell.formula.rawValue); patrón local: \(cell.pattern.rawValue)",.heading)
                    for (side,address,value) in [("A",cell.leftAddress,a[cell.leftAddress]),("B",cell.rightAddress,b[cell.rightAddress])] {
                        guard let value else {try add(side+" "+address+": sin celda guardada.");continue}
                        let saved=value.value=="" ? "cadena de texto vacía (0 caracteres)":value.value ?? "sin valor legible"
                        let text="Valor guardado: "+saved+"\nFórmula original: "+(value.formula ?? "sin fórmula")
                        try add(side+" "+address+" · "+String(text.prefix(2000))+(text.count>2000 ? "\n[Abreviado; original conservado en proyecto y JSON.]":""))
                        try add(value.source.label,.mono)
                    }
                }
            }
            for limit in comparison.limitations { try add(limit) }
            if comparison.spreadsheet == nil, let report=pair?.passages {
                try add("Pasajes consecutivos A/B",.heading)
                try add("\(report.passages.count) pasajes retenidos. Cobertura "+(report.partial ? "parcial. ":"dentro de los límites declarados. ")+report.coverage)
                for (i,passage) in report.passages.enumerated() {
                    try add("Pasaje \(i+1) - \(passage.words) palabras",.heading)
                    try add("A - "+passage.left.location.label,.mono);try add(passage.left.text)
                    try add("B - "+passage.right.location.label,.mono);try add(passage.right.text)
                    try add("Grupos de tres palabras presentes en referencia: \(passage.referenceGrams) de \(passage.words-2). No implica que el pasaje completo aparezca seguido en ella.")
                    for location in passage.referenceLocations { try add("Referencia - "+location.label,.mono) }
                    try add("ID del pasaje: "+passage.id,.mono)
                }
            }
            try add("Evidencias por dimensión",.heading)
            try add("Se incluyen las fichas retenidas por el motor; no son todos los elementos posibles de los documentos. Valores de más de 2000 caracteres se abrevian y se señalan; los pasajes anteriores conservan su texto completo.")
            for finding in comparison.findings {
                try add(finding.dimension+" - "+finding.description,.heading)
                try add("Método: "+finding.method+". Recuento: \(finding.numerator)/\(finding.denominator). "+finding.rule)
                try add("Cobertura: "+finding.coverage+"\nLímites: "+finding.limitations)
                for source in finding.sources {
                    try add("Lado "+source.side+" - SHA-256: "+source.sha256,.mono)
                    try add(String(source.value.prefix(2000))+(source.value.count>2000 ? "\n[Valor abreviado; consulta el proyecto o JSON.]":""))
                    if let occurrences=source.occurrences {
                        for occurrence in occurrences {
                            try add(occurrence.location.label,.mono)
                            try add(String(occurrence.value.prefix(2000))+(occurrence.value.count>2000 ? "\n[Ocurrencia abreviada; consulta la celda original.]":""))
                        }
                    }
                    for location in source.locations where source.occurrences?.contains(where:{$0.location==location}) != true { try add(location.label,.mono) }
                }
                try add("ID de evidencia: "+finding.id,.mono)
            }
        }
        if let visual=pair?.visual {
            try add("Revisión visual de imágenes",.heading)
            try add(visual.method+". "+VisualReport.limits)
            try add("Recursos examinados: A \(visual.left.images.count)/\(visual.left.totalResources), B \(visual.right.images.count)/\(visual.right.totalResources). Cobertura "+(visual.partial ? "parcial":"dentro del presupuesto")+". Candidatos omitidos: \(visual.omittedMatches).")
            if visual.matches.isEmpty { try add("Sin candidatos dentro del método y cobertura declarados. No equivale a ausencia de relación entre las imágenes.") }
            for match in visual.matches {
                try add("A: "+match.left.part+"\nB: "+match.right.part)
                try add("SHA-256 A: "+match.left.sha256+"\nSHA-256 B: "+match.right.sha256,.mono)
                try add(match.exactBytes ? "Identidad exacta por bytes." : "Candidato visual. Distancia: \(match.distance ?? 0) de 63 bits. Región muestreada en \(match.regionSide): "+match.region.label)
                try add("ID visual: "+match.id,.mono)
            }
            for (side,index) in [("A",visual.left),("B",visual.right)] {
                for issue in index.extractionIssues { try add("Incidencia de extracción "+side+": "+issue) }
                for image in index.images { if let issue=image.issue { try add(side+" - "+image.resource.part+": "+issue) } }
            }
        }
        else if comparison != nil { try add("Revisión visual pendiente: no se ejecutó la búsqueda de versiones de imágenes para este par.") }
        if let corpus=project.corpus {
            try add("Matriz del corpus",.heading)
            try add("\(corpus.documentIDs.count) documentos, \(corpus.indexedDocumentIDs.count) indexados, \(corpus.pairs.count) pares. Frecuencia no descontada automáticamente. Error o unión vacía no significan cero.")
            for pair in corpus.pairs {
                try add(sourceID(pair.leftID)+" / "+sourceID(pair.rightID))
                if let issue=pair.issue { try add("No disponible: "+issue) }
                else if let sheet=pair.spreadsheet {
                    try metric("Valores Excel",sheet.values);try metric("Fórmulas Excel",sheet.formulas);try metric("Patrones A1 Excel",sheet.shifted)
                    if let value=sheet.adjustedValues { try metric("Valores Excel ajustados",value) }
                    if let value=sheet.adjustedFormulas { try metric("Fórmulas Excel ajustadas",value) }
                    if let value=sheet.adjustedShifted { try metric("Patrones A1 ajustados",value) }
                    if sheet.partial { try add("Cobertura Excel parcial.") }
                } else { if let raw=pair.raw { try metric("Bruto",raw) };if let adjusted=pair.adjusted { try metric("Ajustado",adjusted) } }
            }
        }
        try add("Cuaderno: anotaciones manuales",.heading)
        try add("Se muestra el último registro de cada contexto, con autor declarado y fecha. Los estados y notas no cambian las evidencias. El historial completo permanece en el proyecto y JSON.")
        var seen=Set<String>();let latest=(project.reviewEvents ?? []).reversed().filter { seen.insert($0.context.key).inserted }
        if latest.isEmpty { try add("Sin anotaciones guardadas.") }
        for event in latest {
            try add(event.context.title,.heading)
            try add((event.context.isAvailable(in:project.documents) ? "Contexto actual":"Contexto histórico")+". A: "+sourceID(event.context.leftID)+". B: "+sourceID(event.context.rightID))
            try add("Hash A: "+event.context.leftHash+"\nHash B: "+event.context.rightHash+"\nReferencia: "+(event.context.referenceHash ?? "sin referencia"),.mono)
            try add("Estado manual: "+event.status.rawValue+". Revisor declarado: "+event.author+". Fecha UTC: "+event.recordedAt.ISO8601Format())
            try add(event.note.isEmpty ? "Sin comentario escrito.":event.note)
            try add("Marcador: "+(event.bookmarked ? "sí":"no")+". Objetivo: "+event.context.targetID,.mono)
        }
        for error in project.errors { try add("Incidencia registrada: "+error) }
        return blocks
    }
    public static func data(_ project:Project,generatedAt:Date=Date(),pageLimit:Int=200) throws -> Data {
        guard (1...200).contains(pageLimit) else { throw AstarothError.limit("PDF de 1 a 200 páginas") }
        let blocks=try content(project,at:generatedAt)
        let output=NSMutableData();var box=CGRect(x:0,y:0,width:595,height:842)
        guard let consumer=CGDataConsumer(data:output as CFMutableData),let context=CGContext(consumer:consumer,mediaBox:&box,[kCGPDFContextTitle:project.name,kCGPDFContextCreator:"ASTAROTH"] as CFDictionary) else { throw AstarothError.invalid("contexto PDF") }
        var page=0,top:CGFloat=770,open=false,closed=false
        defer { if !closed { if open { context.endPDFPage() };context.closePDF() } }
        func line(_ text:String,x:CGFloat,y:CGFloat,size:CGFloat) {
            let attributes:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName("Helvetica" as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):CGColor(gray:0.2,alpha:1)]
            context.textPosition=CGPoint(x:x,y:y);CTLineDraw(CTLineCreateWithAttributedString(NSAttributedString(string:text,attributes:attributes)),context)
        }
        func nextPage() throws {
            try Task.checkCancellation()
            guard page<pageLimit else { throw AstarothError.limit("informe de \(pageLimit) páginas; exporta JSON o reduce el corpus") }
            if open { context.endPDFPage() };context.beginPDFPage(nil);open=true;page += 1;top=770;context.textMatrix = .identity
            line("ASTAROTH | Informe de revisión",x:54,y:807,size:9)
            line("Página \(page) | Coincidencia no equivale a autoría",x:54,y:26,size:9)
        }
        try nextPage()
        for block in blocks {
            try Task.checkCancellation()
            if top<100 || ((block.style == .heading || block.style == .title) && top<150) { try nextPage() }
            let size:CGFloat=switch block.style { case .title:26;case .heading:15;case .body:11.5;case .mono:9 }
            let fontName=switch block.style { case .title,.heading:"Helvetica-Bold";case .body:"Helvetica";case .mono:"Menlo" }
            let attributes:[NSAttributedString.Key:Any]=[NSAttributedString.Key(kCTFontAttributeName as String):CTFontCreateWithName(fontName as CFString,size,nil),NSAttributedString.Key(kCTForegroundColorAttributeName as String):CGColor(gray:0.08,alpha:1)]
            let string=NSAttributedString(string:block.text,attributes:attributes),setter=CTFramesetterCreateWithAttributedString(string)
            var offset=0
            while offset<string.length {
                try Task.checkCancellation()
                let height=top-54,path=CGPath(rect:CGRect(x:54,y:54,width:487,height:height),transform:nil)
                let frame=CTFramesetterCreateFrame(setter,CFRange(location:offset,length:0),path,nil),visible=CTFrameGetVisibleStringRange(frame)
                guard visible.length>0,let lines=CTFrameGetLines(frame) as? [CTLine],let last=lines.last else { throw AstarothError.invalid("texto no representable en la página PDF") }
                CTFrameDraw(frame,context)
                var origins=[CGPoint](repeating:.zero,count:lines.count);CTFrameGetLineOrigins(frame,CFRange(location:0,length:0),&origins)
                var descent:CGFloat=0;_ = CTLineGetTypographicBounds(last,nil,&descent,nil)
                top -= height-(origins.last?.y ?? 0)+descent+8
                offset += visible.length
                if offset<string.length { try nextPage() }
            }
        }
        context.endPDFPage();open=false;context.closePDF();closed=true
        return output as Data
    }
}
