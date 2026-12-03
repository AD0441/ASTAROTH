import Foundation
import AstarothCore

public enum ReportExporter {
    public static func json(_ project: Project) throws -> Data {
        let comparison=project.activePair?.comparison ?? project.comparison
        guard comparison != nil || project.corpus != nil || !(project.reviewEvents ?? []).isEmpty else { throw AstarothError.invalid("compara documentos o añade una anotación antes de exportar") }
        struct Source: Codable {
            var id: UUID; var name: String; var role: DocumentRole; var sha256: String; var bytes: Int; var acquiredAt: Date; var fileModifiedAt: Date?; var parsed: ParsedDocument
        }
        struct Report: Codable {
            var schema=2
            var project:String
            var sources:[Source]
            var runAt:Date?
            var comparison:Comparison?
            var activePair:PairAnalysis?
            var corpus:CorpusResult?
            var reviewEvents:[ReviewEvent]
            var errors:[String]
        }
        let sources=project.documents.map { Source(id:$0.id,name:$0.name,role:$0.role,sha256:$0.sha256,bytes:$0.bytes.count,acquiredAt:$0.acquiredAt,fileModifiedAt:$0.fileModifiedAt,parsed:$0.parsed) }
        let encoder=JSONEncoder();encoder.outputFormatting=[.prettyPrinted,.sortedKeys];encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(Report(project:project.name,sources:sources,runAt:project.lastRunAt,comparison:comparison,activePair:project.activePair,corpus:project.corpus,reviewEvents:project.reviewEvents ?? [],errors:project.errors))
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
            pairs=[CorpusPair(leftID:pair.leftID,rightID:pair.rightID,raw:pair.comparison.raw,adjusted:pair.comparison.adjusted,binaryEqual:pair.comparison.binaryEqual)]
        } else if pairs.isEmpty, let c=project.comparison, subjects.count == 2 {
            pairs=[CorpusPair(leftID:subjects[0].id,rightID:subjects[1].id,raw:c.raw,adjusted:c.adjusted,binaryEqual:c.binaryEqual)]
        }
        guard !pairs.isEmpty else { throw AstarothError.invalid("no hay pares calculados para CSV; exporta el cuaderno mediante JSON") }
        let header=["proyecto","documento_A","documento_B","hash_A","hash_B","identidad_binaria","3gramas_comunes","3gramas_union","jaccard_bruto","jaccard_ajustado","excluidos_A","excluidos_B","metodo","limites","estado_par","anotaciones_manuales"]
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
            let row:[String]=[project.name,a?.name ?? "",b?.name ?? "",a?.sha256 ?? "",b?.sha256 ?? "",String(pair.binaryEqual),pair.raw.map { String($0.shared) } ?? "",pair.raw.map { String($0.union) } ?? "",rawScore,adjustedScore,excludedLeft,excludedRight,project.configuration.version,limitations,pair.issue ?? (pair.raw?.score == nil ? "no disponible" : "calculado"),String(notes)]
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
