import Foundation
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage
@main enum WorkspaceExcelCheck {
    @MainActor static func settled(_ w:Workspace) async { while w.busy != nil {await Task.yield()}; precondition(w.errorMessage == nil,w.errorMessage ?? "") }
    @MainActor static func main() async throws {
        let folder=URL(fileURLWithPath:CommandLine.arguments[1]),w=Workspace()
        w.importDocuments(["xlsx-base.xlsx","xlsx-shifted.xlsx","a.docx","b.docx"].map {folder.appendingPathComponent($0)},role:.subject)
        await settled(w);precondition(w.subjects.count==4 && w.project.storageSchema==3)
        let x=w.subjects[0],y=w.subjects[1],a=w.subjects[2],b=w.subjects[3]
        w.choosePair(left:x.id,right:y.id);await settled(w);precondition(w.comparison?.spreadsheet != nil && w.comparisonTab == .spreadsheet)
        w.analyzeVisual();await settled(w);let visual=w.visualReport;precondition(visual != nil)
        w.showActiveEvidence(.spreadsheet);precondition(w.visualReport==visual && w.comparisonTab == .spreadsheet)
        let finding=w.comparison!.findings.first { $0.dimension=="Referencias Excel" }!
        let context=w.makeReviewContext(finding.id,title:"Control Excel")!;w.prepareReview(context)
        w.editReview(contextKey:context.key,note:"Nota sintética con hoja y celda",status:.contrast,bookmarked:true)
        precondition(w.commitReviewDraft());precondition(w.latestReview(context)?.bookmarked==true)
        w.choosePair(left:a.id,right:y.id);await settled(w);precondition(w.leftDocument?.id==a.id && w.rightDocument?.id==b.id && w.comparison?.spreadsheet==nil)
        w.openReviewedPair(context);await settled(w);precondition(w.leftDocument?.id==x.id && w.rightDocument?.id==y.id && w.selectedFindingID==finding.id)
        let prior=w.project;w.analyzeCorpus();w.cancel();await settled(w);precondition(w.project==prior)
        let file=URL(fileURLWithPath:"/private/tmp/astaroth-v05-workspace.astaroth")
        try await ProjectStore.save(w.project,to:file);let reopened=try await ProjectStore.open(file);precondition(reopened==w.project)
        let restored=Workspace();restored.openURL(file);await settled(restored);precondition(restored.project==w.project && !restored.dirty)
        print("PASS: adquisición XLSX esquema3; cambio Excel/DOCX compatible; fuentes y nota dirigidas; enlace visual preservado; cancelación atómica; guardado y reapertura MainActor.")
    }
}
