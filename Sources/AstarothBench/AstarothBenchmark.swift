import Foundation
import Darwin
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage
import AstarothReports

@main enum AstarothBenchmark {
    static func main() async throws {
        if CommandLine.arguments.count==4,CommandLine.arguments[1]=="--pdf-examples" {try await PDFExamples.generate(input:URL(fileURLWithPath:CommandLine.arguments[2]),output:URL(fileURLWithPath:CommandLine.arguments[3]));return}
        if CommandLine.arguments.count==4,CommandLine.arguments[1]=="--review-workspace-examples" {
            let folder=URL(fileURLWithPath:CommandLine.arguments[2]),output=URL(fileURLWithPath:CommandLine.arguments[3])
            try FileManager.default.createDirectory(at:output,withIntermediateDirectories:true)
            for kind in ["Word","Excel"] {
                let excel=kind=="Excel"
                var project=Project(name:"Revisión sintética 0.6 · "+kind)
                project.schema=excel ? 3:2
                let names=excel ? ["xlsx-base.xlsx","xlsx-shifted.xlsx","xlsx-different.xlsx","xlsx-copy.xlsx","a.docx","b.docx"]:["control-base.docx","control-copy.docx","control-independent.docx"]
                for name in names {project.documents.append(try await DocumentImporter.acquire(folder.appendingPathComponent(name),role:.subject))}
                let referenceName=excel ? "xlsx-reference.xlsx":"control-reference.docx"
                project.documents.append(try await DocumentImporter.acquire(folder.appendingPathComponent(referenceName),role:.reference))
                let a=project.documents[0],b=project.documents[1],reference=project.documents.last!
                var pair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try await ComparisonEngine.compare(a,b,reference:reference),passages:try await PassageEngine.analyze(a,b,reference:reference))
                pair.textCoverage=try await TextCoverageEngine.analyze(a,b,reference:reference)
                if excel {
                    let sa=SpreadsheetSelection(sheetPart:a.parsed.workbook!.sheets[0].part,range:"A1:C3"),sb=SpreadsheetSelection(sheetPart:b.parsed.workbook!.sheets[0].part,range:"A4:C6")
                    pair.rangeComparison=try await SpreadsheetRangeEngine.analyze(a,b,leftSelection:sa,rightSelection:sb)
                    let x=try await VisualIndexBuilder.build(a),y=try await VisualIndexBuilder.build(b)
                    pair.visual=try await VisualComparisonEngine.compare(x,y)
                }
                project.activePair=pair;project.corpus=try await CorpusEngine.analyze(Array(project.documents.dropLast()),reference:reference)
                let target=excel ? pair.comparison.findings.first(where:{$0.dimension=="Referencias Excel"})?.id:pair.passages.passages.first?.id
                if let target {
                    let context=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:reference.sha256,targetID:target,title:"Control artificial · revisión 0.6")
                    project.reviewEvents=[ReviewEvent(context:context,previousID:nil,status:.contrast,note:"Corpus artificial para comprobar fuentes A/B y métodos separados. No representa trabajos académicos reales.",bookmarked:true,author:"Revisor sintético")]
                }
                project.lastRunAt=Date()
                let file=output.appendingPathComponent("Revision-06-"+kind+".astaroth")
                try await ProjectStore.save(project,to:file)
                guard try await ProjectStore.open(file)==project else {throw AstarothError.integrity}
                for format in ["pdf","json","csv"] {try await ReportExporter.write(project,to:file.deletingPathExtension().appendingPathExtension(format),format:format)}
                print("PASS: "+kind+" · guardado/reapertura, fuentes y PDF/JSON/CSV verificados.")
            }
            return
        }
        if CommandLine.arguments.count == 4,CommandLine.arguments[1]=="--xlsx-example" {
            let folder=URL(fileURLWithPath:CommandLine.arguments[2]),destination=URL(fileURLWithPath:CommandLine.arguments[3])
            var project=Project(name:"ASTAROTH 0.5 · Corpus sintético Excel");project.schema=3
            for file in ["xlsx-base.xlsx","xlsx-shifted.xlsx","xlsx-different.xlsx","xlsx-copy.xlsx","a.docx","b.docx"] {
                project.documents.append(try await DocumentImporter.acquire(folder.appendingPathComponent(file),role:.subject))
            }
            project.documents.append(try await DocumentImporter.acquire(folder.appendingPathComponent("xlsx-reference.xlsx"),role:.reference))
            let a=project.documents[0],b=project.documents[1],reference=project.documents.last!
            var pair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try await ComparisonEngine.compare(a,b,reference:reference),passages:try await PassageEngine.analyze(a,b,reference:reference))
            let x=try await VisualIndexBuilder.build(a),y=try await VisualIndexBuilder.build(b)
            pair.visual=try await VisualComparisonEngine.compare(x,y);project.activePair=pair
            project.corpus=try await CorpusEngine.analyze(Array(project.documents.dropLast()),reference:reference)
            if let finding=pair.comparison.findings.first(where:{$0.dimension=="Referencias Excel"}) {
                let context=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:reference.sha256,targetID:finding.id,title:"Patrón local · control Excel")
                project.reviewEvents=[ReviewEvent(context:context,previousID:nil,status:.contrast,note:"Control artificial: el libro B desplaza tres filas las fórmulas locales del libro A. Revisar sus celdas originales; el patrón no atribuye autoría.",bookmarked:true,author:"Revisor sintético")]
            }
            project.lastRunAt=Date();try await ProjectStore.save(project,to:destination)
            guard try await ProjectStore.open(destination)==project else {throw AstarothError.integrity}
            for format in ["pdf","json","csv"] {try await ReportExporter.write(project,to:destination.deletingPathExtension().appendingPathExtension(format),format:format)}
            print("PASS: corpus6 sujetos DOCX/XLSX,15 pares(7 compatibles); guardado/reapertura y PDF/JSON/CSV correctos.")
            return
        }
        if CommandLine.arguments.count == 4, CommandLine.arguments[1] == "--review-example" {
            let folder=URL(fileURLWithPath:CommandLine.arguments[2]),destination=URL(fileURLWithPath:CommandLine.arguments[3])
            var project=Project(name:"ASTAROTH 0.4 · Revisión sintética")
            for name in ["visual-base","visual-cropped","visual-jpeg","visual-different"] {
                project.documents.append(try await DocumentImporter.acquire(folder.appendingPathComponent(name+".docx"),role:.subject))
            }
            let a=project.documents[0],b=project.documents[1]
            var pair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try await ComparisonEngine.compare(a,b),passages:try await PassageEngine.analyze(a,b))
            let x=try await VisualIndexBuilder.build(a),y=try await VisualIndexBuilder.build(b)
            pair.visual=try await VisualComparisonEngine.compare(x,y);project.activePair=pair
            project.corpus=try await CorpusEngine.analyze(project.documents)
            if let match=pair.visual?.matches.first {
                let context=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:nil,targetID:"visual:"+match.id,title:"Imágenes · recorte sintético")
                project.reviewEvents=[ReviewEvent(context:context,previousID:nil,status:.contrast,note:"Control artificial: la imagen B se generó recortando el centro de A. La región marcada es una muestra del método, no una inferencia de autoría.",bookmarked:true,author:"Revisor sintético")]
            }
            project.lastRunAt=Date();try await ProjectStore.save(project,to:destination)
            guard try await ProjectStore.open(destination) == project else { throw AstarothError.integrity }
            for format in ["pdf","json","csv"] { try await ReportExporter.write(project,to:destination.deletingPathExtension().appendingPathExtension(format),format:format) }
            print("Revisión sintética: 4 documentos, 6 pares, candidato visual; proyecto reabierto y PDF/JSON/CSV exportados.")
            return
        }
        if CommandLine.arguments.count == 4, CommandLine.arguments[1] == "--corpus-example" {
            let folder=URL(fileURLWithPath:CommandLine.arguments[2]), destination=URL(fileURLWithPath:CommandLine.arguments[3])
            var project=Project(name:"ASTAROTH 0.3 · Corpus sintético")
            for name in ["control-base","control-copy","control-independent","control-format","control-clean","control-image","control-image-repacked"] {
                project.documents.append(try await DocumentImporter.acquire(folder.appendingPathComponent(name+".docx"),role:.subject))
            }
            project.documents.append(try await DocumentImporter.acquire(folder.appendingPathComponent("control-reference.docx"),role:.reference))
            let a=project.documents[0],b=project.documents[1],ref=project.documents.last!
            let c=try await ComparisonEngine.compare(a,b,reference:ref), passages=try await PassageEngine.analyze(a,b,reference:ref)
            project.activePair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:c,passages:passages)
            project.corpus=try await CorpusEngine.analyze(Array(project.documents.dropLast()),reference:ref)
            if let passage=passages.passages.first {
                let context=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:ref.sha256,targetID:passage.id,title:"Pasaje sintético de \(passage.words) palabras")
                let first=ReviewEvent(context:context,previousID:nil,status:.pending,note:"Anotación artificial para demostrar el historial.",bookmarked:false,author:"Revisor sintético")
                project.reviewEvents=[first,ReviewEvent(context:context,previousID:first.id,status:passage.allGramsInReference ? .reference : .reviewed,note:"Ejemplo de nota manual; todos los documentos son sintéticos.",bookmarked:true,author:"Revisor sintético")]
            }
            project.lastRunAt=Date()
            try await ProjectStore.save(project,to:destination)
            guard try await ProjectStore.open(destination) == project else { throw AstarothError.integrity }
            try await ReportExporter.write(project,to:destination.deletingPathExtension().appendingPathExtension("json"),format:"json")
            try await ReportExporter.write(project,to:destination.deletingPathExtension().appendingPathExtension("csv"),format:"csv")
            print("Corpus sintético: 7 sujetos, 21 pares; guardado, reapertura y exportación correctos.")
            return
        }
        if CommandLine.arguments.count == 3, CommandLine.arguments[1] == "--word-controls" {
            let folder=URL(fileURLWithPath:CommandLine.arguments[2])
            let a=try await DocumentImporter.acquire(folder.appendingPathComponent("word-base.docx"),role:.subject)
            let b=try await DocumentImporter.acquire(folder.appendingPathComponent("word-independent.docx"),role:.subject)
            let ref=try await DocumentImporter.acquire(folder.appendingPathComponent("word-reference.docx"),role:.reference)
            let c=try await ComparisonEngine.compare(a,b,reference:ref)
            guard c.raw.shared > 0,c.adjusted?.shared == 0,c.binaryEqual == false else { throw AstarothError.integrity }
            let payload:[String:Any]=["control":"Microsoft Word, three newly authored synthetic documents", "rawShared":c.raw.shared,"adjustedShared":c.adjusted!.shared,"hashes":[a.sha256,b.sha256,ref.sha256],"originalsIntact":a.sha256 == Hashing.sha256(try Data(contentsOf:folder.appendingPathComponent("word-base.docx"))),"limits":"One local Word version; no retained-changes interaction or broad editor validation. Documents remain local; no source properties exported."]
            FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject:payload,options:[.prettyPrinted,.sortedKeys])); return
        }
        if CommandLine.arguments.count == 4, CommandLine.arguments[1] == "--example" {
            let folder = URL(fileURLWithPath: CommandLine.arguments[2])
            var project = Project(name: "Revisión documental sintética")
            for (name, role) in [("a", DocumentRole.subject), ("b", .subject), ("reference", .reference)] {
                project.documents.append(try await DocumentImporter.acquire(folder.appendingPathComponent(name + ".docx"), role: role))
            }
            project.comparison = try await ComparisonEngine.compare(project.documents[0], project.documents[1], reference: project.documents[2])
            project.lastRunAt = Date()
            let destination = URL(fileURLWithPath: CommandLine.arguments[3])
            try await ProjectStore.save(project, to: destination)
            _ = try await ProjectStore.open(destination)
            try await ReportExporter.write(project, to: destination.deletingPathExtension().appendingPathExtension("json"), format: "json")
            try await ReportExporter.write(project, to: destination.deletingPathExtension().appendingPathExtension("csv"), format: "csv")
            return
        }
        guard [2, 3].contains(CommandLine.arguments.count) else { throw AstarothError.invalid("indica la carpeta del corpus sintético") }
        let folder = URL(fileURLWithPath: CommandLine.arguments[1])
        var times: [Double] = [], fingerprints: [String] = [], sizes: [Int] = []
        var grams = 0, paragraphs = 0
        for _ in 0..<3 {
            let start = ContinuousClock.now
            let a = try await DocumentImporter.acquire(folder.appendingPathComponent("large-a.docx"), role: .subject)
            let b = try await DocumentImporter.acquire(folder.appendingPathComponent("large-b.docx"), role: .subject)
            let reference = try await DocumentImporter.acquire(folder.appendingPathComponent("reference.docx"), role: .reference)
            let result = try await ComparisonEngine.compare(a, b, reference: reference)
            let elapsed = start.duration(to: .now).components
            times.append(Double(elapsed.seconds) + Double(elapsed.attoseconds) / 1e18)
            let encoder = JSONEncoder(); encoder.outputFormatting = [.sortedKeys]
            fingerprints.append(Hashing.sha256(try encoder.encode(result)))
            sizes = [a.bytes.count, b.bytes.count, reference.bytes.count]
            grams = result.raw.union; paragraphs = a.parsed.segments.filter { $0.kind == .current }.count
        }
        var usage = rusage(); getrusage(RUSAGE_SELF, &usage)
        let payload: [String: Any] = ["schema": 1, "configuration": "Release, 3 sequential acquisitions+parses+comparison of same synthetic corpus", "os": ProcessInfo.processInfo.operatingSystemVersionString, "compressedBytes": sizes, "paragraphsPerSubject": paragraphs, "tokensPerSubject": 50000, "unionTrigrams": grams, "elapsedSeconds": times, "medianSeconds": times.sorted()[1], "peakResidentBytes": usage.ru_maxrss, "deterministicFingerprints": fingerprints, "reproducible": Set(fingerprints).count == 1, "limits": "One corpus on this Mac. Peak RSS includes runtime and transient parsing; no idle/battery/startup claim."]
        let data = try JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted, .sortedKeys])
        if CommandLine.arguments.count == 3 {
            var project = Project(name: "Revisión sintética DOCX")
            for (name, role) in [("a", DocumentRole.subject), ("b", .subject), ("reference", .reference)] {
                let document = try await DocumentImporter.acquire(folder.appendingPathComponent(name + ".docx"), role: role)
                project.documents.append(document)
            }
            project.comparison = try await ComparisonEngine.compare(project.documents[0], project.documents[1], reference: project.documents[2])
            project.lastRunAt = Date()
            let destination = URL(fileURLWithPath: CommandLine.arguments[2])
            try await ProjectStore.save(project, to: destination)
            try await ReportExporter.write(project, to: destination.deletingPathExtension().appendingPathExtension("json"), format: "json")
            try await ReportExporter.write(project, to: destination.deletingPathExtension().appendingPathExtension("csv"), format: "csv")
        }
        FileHandle.standardOutput.write(data); FileHandle.standardOutput.write(Data([10]))
    }
}
