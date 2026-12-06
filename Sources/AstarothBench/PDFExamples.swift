import Foundation
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage
import AstarothReports

enum PDFExamples {
    static func generate(input:URL,output:URL) async throws {
        try FileManager.default.createDirectory(at:output,withIntermediateDirectories:true)
        for kind in ["PDF","Word-PDF"] {
            var project=Project(name:"Revisión sintética 0.7 · "+kind)
            let names=kind=="PDF" ? ["pdf-base.pdf","pdf-copy.pdf","pdf-empty.pdf"]:["control-base.docx","pdf-base.pdf","pdf-copy.pdf"]
            for name in names {project.documents.append(try await DocumentImporter.acquire(input.appendingPathComponent(name),role:.subject))}
            let reference=try await DocumentImporter.acquire(input.appendingPathComponent("pdf-mixed.pdf"),role:.reference)
            project.documents.append(reference);project.schema=project.storageSchema
            let a=project.documents[0],b=project.documents[1]
            var pair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try await ComparisonEngine.compare(a,b,reference:reference),passages:try await PassageEngine.analyze(a,b,reference:reference))
            pair.textCoverage=try await TextCoverageEngine.analyze(a,b,reference:reference)
            project.activePair=pair;project.corpus=try await CorpusEngine.analyze(Array(project.documents.dropLast()),reference:reference)
            if let passage=pair.passages.passages.first {
                let context=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:reference.sha256,targetID:passage.id,title:"Control artificial · PDF 0.7")
                project.reviewEvents=[ReviewEvent(context:context,previousID:nil,status:.contrast,note:"Ejemplo íntegramente sintético. La referencia contiene una página sin texto extraíble; el ajuste tiene cobertura parcial. Revisar el texto y su página original.",bookmarked:true,author:"Revisor sintético")]
            }
            let path=output.appendingPathComponent("Revision-07-"+kind)
            try await ProjectStore.save(project,to:path.appendingPathExtension("astaroth"))
            let reopened=try await ProjectStore.open(path.appendingPathExtension("astaroth"))
            guard reopened==project else {throw AstarothError.integrity}
            for format in ["pdf","json","csv"] {try await ReportExporter.write(project,to:path.appendingPathExtension(format),format:format)}
            print("PASS",kind,"schema",project.schema,"passages",pair.passages.passages.count,"raw",pair.comparison.raw.score as Any,"partial",pair.passages.partial)
        }
    }
}
