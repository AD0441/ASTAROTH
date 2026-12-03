import Foundation
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage

@main enum WorkspaceCheck {
    @MainActor static func main() async throws {
        let folder=URL(fileURLWithPath:CommandLine.arguments[1])
        let a=try await DocumentImporter.acquire(folder.appendingPathComponent("a.docx"),role:.subject)
        let b=try await DocumentImporter.acquire(folder.appendingPathComponent("b.docx"),role:.subject)
        let w=Workspace();w.project.documents=[a,b]
        let c=try await ComparisonEngine.compare(a,b)
        w.project.activePair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:c,passages:try await PassageEngine.analyze(a,b))
        w.leftSelection=a.id;w.rightSelection=b.id
        let previous=w.project
        w.choosePair(left:b.id,right:a.id);w.cancel()
        while w.busy != nil { await Task.yield() }
        precondition(w.project == previous && w.leftSelection == a.id && w.rightSelection == b.id)
        let context=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:nil,targetID:"control",title:"Prueba sintética")
        w.prepareReview(context)
        w.editReview(contextKey:"incorrect",note:"No debe cambiar")
        precondition(w.reviewDraft?.modified == false)
        w.editReview(contextKey:context.key,note:"Nota de control")
        precondition(w.commitReviewDraft() && w.project.reviewEvents?.count == 1)
        let savedEvents=w.project.reviewEvents
        let oversized="a"+String(repeating:"\u{0301}",count:5_000_000)
        w.editReview(contextKey:context.key,note:oversized)
        precondition(!w.commitReviewDraft() && w.project.reviewEvents == savedEvents)
        w.discardReviewDraft()
        precondition(w.reviewDraft == nil && w.commitReviewDraft() && w.project.reviewEvents == savedEvents)
        let url=URL(fileURLWithPath:"/private/tmp/astaroth-workspace-verified.astaroth")
        try await ProjectStore.save(w.project,to:url)
        let reopened=try await ProjectStore.open(url)
        precondition(reopened == w.project)
        print("PASS: cancelación conserva par/selección; contexto ajeno no edita; borrador demasiado grande se rechaza y descarta; notas previas se guardan/reabren.")
    }
}
