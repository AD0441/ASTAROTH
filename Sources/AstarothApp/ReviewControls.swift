import SwiftUI
import AstarothCore
import AstarothAnalysis

struct ReviewControls:View {
    @Bindable var workspace:Workspace
    private var metric:Binding<ReviewMetric> {Binding(get:{workspace.reviewMetric},set:{workspace.selectReviewMetric($0)})}
    private var format:Binding<String> {Binding(get:{workspace.reviewFormat},set:{workspace.selectReviewFormat($0)})}
    var body:some View {
        ViewThatFits(in:.horizontal) {
            HStack {metricPicker;formatPicker;adjustment}
            VStack(alignment:.leading,spacing:8) {HStack {metricPicker;formatPicker};adjustment}
        }
    }
    private var metricPicker:some View {Picker("Método",selection:metric) {ForEach(ReviewMetric.allCases) {Text($0.rawValue).tag($0)}}.frame(maxWidth:300)}
    private var formatPicker:some View {Picker("Formato",selection:format) {ForEach(["Todos","Texto","DOCX","PDF","XLSX"],id:\.self) {Text($0)}}.frame(maxWidth:155)}
    private var adjustment:some View {
        Toggle("Ajustar por referencia",isOn:Binding(get:{workspace.effectiveReviewAdjustment},set:{workspace.reviewAdjusted=$0}))
            .disabled(!workspace.compatibleReviewReference)
            .help(workspace.compatibleReviewReference ? "Usa la referencia "+(workspace.reference?.name ?? ""):"Este método necesita una referencia del tipo compatible.")
    }
}
struct TextCoverageView:View {
    @Bindable var workspace:Workspace
    let compact:Bool
    private var adjusted:Bool {workspace.reviewAdjusted && workspace.textCoverage?.referenceHash != nil}
    private func score(_ side:WordCoverage)->String {(adjusted ? side.adjustedScore:side.score).map {$0.formatted(.percent.precision(.fractionLength(1)))} ?? "N/D"}
    var body:some View {
        if let report=workspace.textCoverage {
            if compact {
                DisclosureGroup("Texto compartido · A \(score(report.left)) · B \(score(report.right))") {details(report)}
            } else {details(report)}
        } else {
            HStack {Text("Cobertura por palabras sin calcular.").font(.caption);Button("Calcular cobertura") {workspace.compare()}.disabled(workspace.busy != nil)}
        }
    }
    private func details(_ report:TextCoverageReport)->some View {
        VStack(alignment:.leading,spacing:8) {
            HStack {Text("Texto compartido por documento").font(.headline);HelpButton(topic:.wordCoverage);Spacer()}
            Toggle("Excluir palabras cubiertas por referencia",isOn:Binding(get:{adjusted},set:{workspace.reviewAdjusted=$0})).disabled(report.referenceHash==nil)
            Grid(alignment:.leading,horizontalSpacing:18,verticalSpacing:6) {
                GridRow {Text("Lado");Text("Cobertura");Text("Palabras compartidas / base")}.font(.caption)
                coverageRow("A",report.left);coverageRow("B",report.right)
            }
            if let reason=report.left.unavailableReason ?? (adjusted ? report.left.adjustedUnavailableReason:nil) {Text(reason).font(.callout)}
            Text("Grupos de tres palabras, sin duplicar posiciones. Base bruta: todo el texto extraído. Palabras en bloques de menos de tres: A \(report.left.words-report.left.wordsInGroups), B \(report.right.words-report.right.wordsInGroups). No equivale al porcentaje de Jaccard.").font(.caption)
            if let a=report.left.referenceWords,let b=report.right.referenceWords {Text("Referencia: cubre \(a) palabras de A y \(b) de B; al excluirla se quitan del numerador y la base.").font(.caption)}
        }.padding(.vertical,6).foregroundStyle(.primary)
    }
    private func coverageRow(_ label:String,_ value:WordCoverage)->some View {
        GridRow {
            Text(label);Text(score(value)).monospacedDigit()
            Text(value.unavailableReason != nil || (adjusted && value.adjustedUnavailableReason != nil) ? "N/D" : adjusted ? "\(value.sharedOutsideReference ?? 0) / \(value.adjustedDenominator ?? 0)":"\(value.sharedWords) / \(value.words)").monospacedDigit()
        }
    }
}
struct PagedEvidenceText:View {
    let value:String
    @State private var page=0
    private var pages:Int {max(1,(value.count+11999)/12000)}
    var body:some View {
        VStack(alignment:.leading,spacing:6) {
            Text(String(value.dropFirst(page*12000).prefix(12000))).textSelection(.enabled).fixedSize(horizontal:false,vertical:true)
            if pages>1 {HStack {Button("Texto anterior") {page-=1}.disabled(page==0);Text("\(page+1) / \(pages)").font(.caption);Button("Más texto") {page+=1}.disabled(page+1==pages)}}
        }.onChange(of:value) {page=0}
    }
}
