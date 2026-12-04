import Foundation
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage

@main enum WorkspaceReviewCheck {
    @MainActor static func settled(_ w:Workspace) async {
        while w.busy != nil {await Task.yield()}
        precondition(w.errorMessage==nil,w.errorMessage ?? "")
    }
    @MainActor static func main() async throws {
        let folder=URL(fileURLWithPath:CommandLine.arguments[1]),w=Workspace()
        w.openURL(folder.appendingPathComponent("Revision-06-Excel.astaroth"));await settled(w)
        let range=w.rangeReport!,visual=w.visualReport
        precondition(range.leftSelection.range=="A1:C3" && range.rightSelection.range=="A4:C6")
        w.selectReviewMetric(.formulas);w.reviewAdjusted=true;w.section = .matrix
        precondition(w.reviewMetric == .formulas && w.reviewFormat=="XLSX" && w.effectiveReviewAdjustment)
        w.section = .project;precondition(w.reviewMetric == .formulas)
        w.selectReviewFormat("DOCX");precondition(w.reviewMetric == .text && !w.effectiveReviewAdjustment)
        w.selectReviewFormat("XLSX");precondition(w.reviewMetric == .values && w.effectiveReviewAdjustment)
        w.compare();await settled(w);precondition(w.rangeReport==range && w.visualReport==visual)
        let prior=w.project
        w.compareRanges(leftSelection:range.leftSelection,rightSelection:range.rightSelection);w.cancel();await settled(w)
        precondition(w.project==prior)
        let a=w.leftDocument!,b=w.rightDocument!,sheets=a.parsed.workbook!.sheets
        let first=SpreadsheetSelection(sheetPart:sheets[0].part,range:"A1"),second=SpreadsheetSelection(sheetPart:sheets[1].part,range:"A1")
        let key1=RangeSourceKey(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,left:first,right:first)
        let key2=RangeSourceKey(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,left:second,right:first)
        let x=try await SpreadsheetRangeEngine.selectedCells(a,selection:first),y=try await SpreadsheetRangeEngine.selectedCells(a,selection:second)
        var load=RangeSourceLoadState.loaded(LoadedRangeSources(key:key1,left:x,right:x))
        precondition(load.sources(for:key1)?.left["A1"]?.value=="11" && load.sources(for:key2)==nil)
        load = .loading(key2);precondition(load.sources(for:key2)==nil)
        load = .failed(key2,"Error sintético");precondition(load.sources(for:key2)==nil && load.error(for:key2)=="Error sintético" && load.error(for:key1)==nil)
        load = .loaded(LoadedRangeSources(key:key2,left:y,right:x))
        precondition(load.sources(for:key2)?.left["A1"]?.value=="1" && load.sources(for:key1)==nil)
        let words=w.subjects.filter {$0.format=="DOCX"}
        w.choosePair(left:words[0].id,right:words[1].id);await settled(w)
        precondition(w.rangeReport==nil && w.textCoverage != nil && w.textCoverage?.referenceHash==nil)
        let note=w.makeReviewContext(w.passages!.passages[0].id,title:"Pasaje sintético")!
        w.prepareReview(note);w.editReview(contextKey:note.key,note:"Control de revisión 0.6",status:.reviewed,bookmarked:true)
        precondition(w.commitReviewDraft())
        let destination=URL(fileURLWithPath:"/private/tmp/astaroth-v06-workspace.astaroth")
        try await ProjectStore.save(w.project,to:destination)
        let restored=try await ProjectStore.open(destination);precondition(restored==w.project)
        let word=Workspace();word.openURL(folder.appendingPathComponent("Revision-06-Word.astaroth"));await settled(word)
        precondition(word.textCoverage?.left.referenceWords != nil)
        let before=word.textCoverage;word.compare();await settled(word);precondition(word.textCoverage==before)
        print("PASS: preferencias compartidas; rangos/visual preservados al repetir; cancelación atómica; cambio a Word con cobertura; notas y reapertura; estado de fuentes impide datos de otra hoja y ausencias falsas durante carga/error.")
    }
}
