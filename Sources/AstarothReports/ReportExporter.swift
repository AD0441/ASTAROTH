import Foundation
import AstarothCore
import AstarothAnalysis

public enum ReportExporter {
    public static func json(_ project: Project) throws -> Data {
        let comparison=project.activePair?.comparison ?? project.comparison
        guard comparison != nil || project.corpus != nil || !(project.reviewEvents ?? []).isEmpty else { throw AstarothError.invalid("compara documentos o añade una anotación antes de exportar") }
        struct Source: Codable {
            var id: UUID; var name: String; var role: DocumentRole; var format:String; var sha256: String; var bytes: Int; var acquiredAt: Date; var fileModifiedAt: Date?; var parsed: ParsedDocument
        }
        struct Report: Codable {
            var schema=3
            var project:String
            var sources:[Source]
            var runAt:Date?
            var comparison:Comparison?
            var activePair:PairAnalysis?
            var corpus:CorpusResult?
            var reviewEvents:[ReviewEvent]
            var errors:[String]
        }
        let sources=project.documents.map { Source(id:$0.id,name:$0.name,role:$0.role,format:$0.format,sha256:$0.sha256,bytes:$0.bytes.count,acquiredAt:$0.acquiredAt,fileModifiedAt:$0.fileModifiedAt,parsed:$0.parsed) }
        let encoder=JSONEncoder();encoder.outputFormatting=[.prettyPrinted,.sortedKeys];encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(Report(schema:project.documents.contains {$0.parsed.pdf != nil} ? 4:3,project:project.name,sources:sources,runAt:project.lastRunAt,comparison:comparison,activePair:project.activePair,corpus:project.corpus,reviewEvents:project.reviewEvents ?? [],errors:project.errors))
    }
    public static func csvCell(_ value: String) -> String {
        let leading=value.trimmingCharacters(in:.whitespacesAndNewlines)
        let dangerous=leading.first.map { "=+-@".contains($0) } ?? false
        let safe=dangerous || value.first == "\t" || value.first == "\r" || value.first == "\n" ? "'"+value : value
        return "\""+safe.replacingOccurrences(of:"\"",with:"\"\"")+"\""
    }
    public static func csv(_ project: Project) throws -> Data {
        let subjects=project.documents.filter { $0.role == .subject }
        var pairs=project.corpus?.pairs ?? []
        if pairs.isEmpty, let pair=project.activePair {
            var row=CorpusPair(leftID:pair.leftID,rightID:pair.rightID,raw:pair.comparison.spreadsheet == nil ? pair.comparison.raw:nil,adjusted:pair.comparison.adjusted,binaryEqual:pair.comparison.binaryEqual)
            row.spreadsheet=pair.comparison.spreadsheet;pairs=[row]
        } else if pairs.isEmpty, let c=project.comparison, subjects.count == 2 {
            var row=CorpusPair(leftID:subjects[0].id,rightID:subjects[1].id,raw:c.spreadsheet == nil ? c.raw:nil,adjusted:c.adjusted,binaryEqual:c.binaryEqual)
            row.spreadsheet=c.spreadsheet;pairs=[row]
        }
        guard !pairs.isEmpty else { throw AstarothError.invalid("no hay pares calculados para CSV; exporta el cuaderno mediante JSON") }
        let header=["proyecto","documento_A","documento_B","hash_A","hash_B","identidad_binaria","3gramas_comunes","3gramas_union","jaccard_bruto","jaccard_ajustado","excluidos_A","excluidos_B","metodo","limites","estado_par","anotaciones_manuales","formato_A","formato_B","excel_valores","excel_valores_ajustados","excel_formulas","excel_formulas_ajustadas","excel_patrones_a1","excel_patrones_ajustados","excel_cobertura_parcial","cobertura_palabras_metodo","palabras_compartidas_A","palabras_base_A","palabras_compartidas_B","palabras_base_B","cobertura_palabras_A","cobertura_palabras_B","palabras_referencia_A","palabras_referencia_B","cobertura_palabras_ajustada_A","cobertura_palabras_ajustada_B","rango_metodo","rango_A","rango_B","rango_posiciones","rango_valores_iguales","rango_formulas_iguales","rango_patrones_iguales","pdf_paginas_A","pdf_paginas_B","pdf_paginas_sin_texto_A","pdf_paginas_sin_texto_B","referencia_nombre","referencia_sha256","referencia_formato","referencia_pdf_paginas","referencia_pdf_sin_texto","texto_cobertura_parcial","ajuste_cobertura_parcial"]
        let limitations="Grupos únicos de tres palabras; no autoría ni infracción. Frecuencia no descontada. Anotaciones manuales separadas de evidencias."
        var rows=[header]
        for pair in pairs {
            let a=subjects.first { $0.id == pair.leftID }, b=subjects.first { $0.id == pair.rightID }
            let rawScore=pair.raw?.score.map { String($0) } ?? "no disponible"
            let adjustedScore=pair.adjusted?.score.map { String($0) } ?? "no disponible"
            let matchingNotes=(project.reviewEvents ?? []).filter {
                let c=$0.context
                return c.isAvailable(in:project.documents) && ((c.leftID == pair.leftID && c.rightID == pair.rightID) || (c.leftID == pair.rightID && c.rightID == pair.leftID))
            }
            let notes=Set(matchingNotes.map { $0.context.key }).count
            let excludedLeft=pair.adjusted.map { String($0.excludedLeft) } ?? (pair.raw == nil ? "" : "0")
            let excludedRight=pair.adjusted.map { String($0.excludedRight) } ?? (pair.raw == nil ? "" : "0")
            var row:[String]=[project.name,a?.name ?? "",b?.name ?? "",a?.sha256 ?? "",b?.sha256 ?? "",String(pair.binaryEqual),pair.raw.map { String($0.shared) } ?? "",pair.raw.map { String($0.union) } ?? "",rawScore,adjustedScore,excludedLeft,excludedRight,pair.spreadsheet == nil ? project.configuration.version:"xlsx-compare-1",pair.spreadsheet == nil ? limitations:SpreadsheetEngine.limits,pair.issue ?? (pair.spreadsheet != nil ? "calculado":pair.raw?.score == nil ? "no disponible" : "calculado"),String(notes)]
            let sheet=pair.spreadsheet
            func score(_ value:TextMetric?)->String { value?.score.map { String($0) } ?? "no disponible" }
            row += [a?.format ?? "",b?.format ?? "",score(sheet?.values),score(sheet?.adjustedValues),score(sheet?.formulas),score(sheet?.adjustedFormulas),score(sheet?.shifted),score(sheet?.adjustedShifted),sheet.map { String($0.partial) } ?? "no aplicable"]
            let active=project.activePair
            let direct=active?.leftID==pair.leftID && active?.rightID==pair.rightID
            let reverse=active?.leftID==pair.rightID && active?.rightID==pair.leftID
            let coverage=(direct || reverse) ? active?.textCoverage:nil
            let leftCoverage=reverse ? coverage?.right:coverage?.left,rightCoverage=reverse ? coverage?.left:coverage?.right
            func number(_ value:Int?)->String {value.map {String($0)} ?? ""}
            func fraction(_ value:Double?)->String {value.map {String($0)} ?? "no disponible"}
            row += [coverage?.method ?? "",number(leftCoverage?.sharedWords),number(leftCoverage?.words),number(rightCoverage?.sharedWords),number(rightCoverage?.words)]
            row += [coverage == nil ? "":fraction(leftCoverage?.score),coverage == nil ? "":fraction(rightCoverage?.score),number(leftCoverage?.referenceWords),number(rightCoverage?.referenceWords)]
            row += [coverage == nil ? "":fraction(leftCoverage?.adjustedScore),coverage == nil ? "":fraction(rightCoverage?.adjustedScore)]
            let range=(direct || reverse) ? active?.rangeComparison:nil
            let rangeA=reverse ? range?.rightSelection:range?.leftSelection,rangeB=reverse ? range?.leftSelection:range?.rightSelection
            row += [range?.method ?? "",rangeA.map {$0.sheetPart+"!"+$0.range} ?? "",rangeB.map {$0.sheetPart+"!"+$0.range} ?? "",number(range?.cells.count)]
            row += [number(range?.cells.filter {$0.value == .equal}.count),number(range?.cells.filter {$0.formula == .equal}.count),number(range?.cells.filter {$0.pattern == .equal}.count)]
            row += [number(a?.parsed.pdf?.pages.count),number(b?.parsed.pdf?.pages.count),number(a?.parsed.pdf?.pages.filter {$0.state != .available}.count),number(b?.parsed.pdf?.pages.filter {$0.state != .available}.count)]
            if a?.parsed.pdf != nil || b?.parsed.pdf != nil || project.documents.contains(where:{$0.role == .reference && $0.parsed.pdf != nil}) {row[13] += " PDF: grupos dentro de páginas; orden PDFKit, sin OCR ni recomposición de columnas. " + [pair.raw?.unavailableReason,pair.adjusted?.unavailableReason].compactMap {$0}.joined(separator:" ")}
            let reference=project.documents.first {$0.role == .reference}
            let missingReference=reference?.parsed.pdf?.pages.filter {$0.state != .available}.count
            let partialText=(a?.parsed.pdf?.pages.contains {$0.state != .available} == true) || (b?.parsed.pdf?.pages.contains {$0.state != .available} == true)
            let partialAdjustment=pair.adjusted != nil && (partialText || (missingReference ?? 0)>0)
            row += [reference?.name ?? "",reference?.sha256 ?? "",reference?.format ?? "",number(reference?.parsed.pdf?.pages.count),number(missingReference),String(partialText),String(partialAdjustment)]
            if pair.raw != nil && (partialText || partialAdjustment) {row[14]="parcial"}
            if pair.adjusted != nil && (missingReference ?? 0)>0 {row[13] += " Referencia PDF: \(missingReference ?? 0) páginas sin texto extraíble; ajuste parcial."}
            rows.append(row)
        }
        return Data((rows.map { $0.map(csvCell).joined(separator:",") }.joined(separator:"\r\n")+"\r\n").utf8)
    }
    @concurrent public static func write(_ project:Project,to url:URL,format:String) async throws {
        let data:Data
        switch format {
        case "csv":data=try csv(project)
        case "json":data=try json(project)
        case "pdf":data=try ReviewPDF.data(project)
        default:throw AstarothError.invalid("formato de informe no compatible")
        }
        try Task.checkCancellation()
        let scope=url.startAccessingSecurityScopedResource();defer { if scope { url.stopAccessingSecurityScopedResource() } }
        try data.write(to:url,options:.atomic)
    }
}
