import Foundation
import Darwin
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage
import AstarothReports

@main enum AstarothBenchmark {
    static func main() async throws {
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
