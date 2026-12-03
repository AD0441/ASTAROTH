import Foundation
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage

@main enum WorkspaceVisualCheck {
    @MainActor static func settled(_ workspace:Workspace) async {
        while workspace.busy != nil { await Task.yield() }
        precondition(workspace.errorMessage == nil,workspace.errorMessage ?? "")
    }
    @MainActor static func main() async throws {
        let folder=URL(fileURLWithPath:CommandLine.arguments[1])
        var docs:[DocumentSnapshot]=[]
        for name in ["visual-base","visual-cropped","visual-different"] {
            docs.append(try await DocumentImporter.acquire(folder.appendingPathComponent(name+".docx"),role:.subject))
        }
        let a=docs[0],b=docs[1],w=Workspace();w.project.documents=docs;w.leftSelection=a.id;w.rightSelection=b.id
        w.analyzeVisual();await settled(w)
        let visual=try requireVisual(w)
        let id=visual.matches[0].id
        w.compare();await settled(w);precondition(w.visualReport == visual)
        let finding=w.comparison!.findings[0]
        let textual=w.makeReviewContext(finding.id,title:"Ficha sintética")!
        w.openReviewedPair(textual);await settled(w);precondition(w.visualReport == visual)
        let context=w.makeReviewContext("visual:"+id,title:"Imagen sintética")!
        w.choosePair(left:a.id,right:docs[2].id);await settled(w);precondition(w.visualReport == nil)
        w.openReviewedPair(context);await settled(w)
        precondition(w.visualReport == visual && w.selectedVisualID == id && w.visualMode)
        let prior=w.project
        w.analyzeVisual();w.cancel();await settled(w);precondition(w.project == prior)
        print("PASS: repetir par y abrir ficha preservan visual; otro par no lo hereda; cuaderno recompone candidato dirigido; cancelación conserva proyecto.")
    }
    @MainActor static func requireVisual(_ w:Workspace) throws -> VisualReport {
        guard let result=w.visualReport,!result.matches.isEmpty else { throw AstarothError.invalid("falta resultado visual") }
        return result
    }
}
