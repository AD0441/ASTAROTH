import SwiftUI
import AstarothCore
import AstarothAnalysis

struct GlobalDashboard:View {
    @Bindable var workspace:Workspace
    @State private var query=""
    @State private var attentionFirst=true
    @State private var onlyBookmarks=false
    private func rows(_ summary:GlobalReview)->[GlobalReviewRow] {
        summary.rows.filter { row in
            (workspace.reviewFormat=="Todos" || row.format==workspace.reviewFormat || (workspace.reviewFormat=="Texto" && !row.format.contains("XLSX"))) && (!onlyBookmarks || row.bookmarks>0) && (query.isEmpty || (row.leftName+" "+row.rightName).localizedCaseInsensitiveContains(query))
        }.sorted { a,b in
            if attentionFirst,a.contrast != b.contrast {return a.contrast>b.contrast}
            let x=workspace.reviewMetric.metric(a,adjusted:workspace.effectiveReviewAdjustment)?.score
            let y=workspace.reviewMetric.metric(b,adjusted:workspace.effectiveReviewAdjustment)?.score
            if x != y {return (x ?? -1)>(y ?? -1)}
            return (a.leftName,a.rightName,a.id)<(b.leftName,b.rightName,b.id)
        }
    }
    var body:some View {
        let summary=GlobalReview.build(workspace.project),shown=rows(summary)
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment:.leading,spacing:12) {
                    header
                    HStack(spacing: 22) {
                        projectCount("Documentos", "\(summary.docx + summary.pdf + summary.xlsx)")
                        projectCount("Pares calculados", "\(summary.calculated) / \(summary.comparable)")
                        projectCount("Pendientes", "\(summary.pending)")
                        projectCount("Parciales", "\(summary.partial)")
                        Spacer(minLength: 0)
                    }.padding(14).reviewPanel()
                    Text("\(summary.docx) DOCX · \(summary.pdf) PDF · \(summary.xlsx) XLSX").font(.caption).foregroundStyle(.secondary)
                    HStack(spacing: 7) {
                        Text("Referencia común:").foregroundStyle(.secondary)
                        if let reference = workspace.reference {
                            Button(reference.name) { workspace.selectedDocument = reference.id; workspace.section = .documents }.buttonStyle(.link).lineLimit(1).truncationMode(.middle).help(reference.name)
                        } else { Button("Añadir…") { workspace.chooseDocuments(role: .reference) }.buttonStyle(.link).disabled(workspace.busy != nil) }
                        HelpButton(topic: .reference)
                        Spacer(minLength: 0)
                    }.font(.caption)
                    ReviewControls(workspace:workspace)
                    filters
                    if shown.isEmpty {
                        ContentUnavailableView("Sin pares visibles",systemImage:"doc.on.doc",description:Text("Prueba otro formato o filtro; incorpora dos DOCX/PDF o dos XLSX para comparar."))
                            .frame(height:max(200,geometry.size.height-260))
                    } else {
                        GlobalPairTable(workspace:workspace,rows:shown,compact:geometry.size.width < 850).frame(height:max(220,geometry.size.height-340)).reviewPanel()
                    }
                    HStack {
                        Text("\(shown.count) pares visibles · contraste manual: \(summary.contrast) · marcadores: \(summary.bookmarks)").font(.caption)
                        Spacer();Button("Abrir matriz") {workspace.section = .matrix};Button("Cuaderno") {workspace.section = .notebook}
                    }
                    DisclosureGroup("Proyecto, referencia y cobertura") {projectDetails(summary)}
                    DisclosureGroup("Cómo interpretar los resultados") {
                        Text("N/D = método no aplicable o unión vacía. Cada porcentaje conserva su denominador. Los pasajes, cobertura por palabras e imágenes mostrados aquí pertenecen al par activo y son independientes de la matriz. Visual sin calcular no significa ausencia. Las notas son revisión manual, no probabilidad de plagio.").font(.callout)
                    }
                    ProjectIssues(documents:workspace.project.documents,errors:workspace.project.errors)
                }.padding(24).frame(maxWidth:1180,alignment:.leading).frame(maxWidth:.infinity,alignment:.leading)
            }
        }.foregroundStyle(.primary)
    }
    private var header:some View {
        ReviewPageHeader(title: "Resumen del proyecto", subtitle: workspace.project.name, topic: .global) {
            Button("Incorporar…") { workspace.chooseDocuments(role: .subject) }.disabled(workspace.busy != nil || workspace.subjects.count >= CorpusBudget.subjects)
            Button("Guardar…") { workspace.save() }.disabled(workspace.busy != nil)
        }
    }
    private func projectCount(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.caption).foregroundStyle(.secondary)
            Text(value).font(.system(size: 19, weight: .semibold)).monospacedDigit()
        }.accessibilityElement(children: .combine)
    }
    private var filters:some View {
        ViewThatFits(in:.horizontal) {
            HStack {search;Toggle("Marcadores",isOn:$onlyBookmarks);Toggle("Contraste primero",isOn:$attentionFirst);calculate}
            VStack(alignment:.leading,spacing:8) {search;HStack {Toggle("Marcadores",isOn:$onlyBookmarks);Toggle("Contraste primero",isOn:$attentionFirst);Spacer();calculate}}
        }
    }
    private var search:some View {TextField("Filtrar archivos",text:$query).textFieldStyle(.roundedBorder).frame(minWidth:130)}
    private var calculate:some View {Button("Calcular matriz") {workspace.analyzeCorpus()}.disabled(workspace.subjects.count<2 || workspace.busy != nil)}
    private func projectDetails(_ summary:GlobalReview)->some View {
        VStack(alignment:.leading,spacing:10) {
            TextField("Nombre del proyecto",text:Binding(get:{workspace.project.name},set:{workspace.rename($0)})).textFieldStyle(.roundedBorder).disabled(workspace.busy != nil)
            Text("Cobertura: \(summary.partial) pares parciales · \(summary.rows.filter {$0.comparable && $0.issue != nil}.count) con error. Anotaciones vigentes: \(summary.currentAnnotations); históricas: \(summary.historicalAnnotations).").font(.caption)
            HStack {
                Text("Referencia: "+(workspace.reference.map {$0.name+" · "+$0.format} ?? "Sin referencia"));HelpButton(topic:.reference)
                if workspace.reference==nil {Button("Añadir…") {workspace.chooseDocuments(role:.reference)}.disabled(workspace.busy != nil)}
            }
            DisclosureGroup("Archivos adquiridos") {
                ForEach(workspace.project.documents) {document in
                    HStack {
                        Text(document.name+" · "+document.format).lineLimit(2).help(document.name)
                        Spacer();Button("Inspeccionar") {workspace.selectedDocument=document.id;workspace.section = .documents}
                        Button("Quitar") {workspace.remove(document.id)}.disabled(workspace.busy != nil)
                    }.padding(.vertical,4)
                }
            }
        }.padding(.vertical,8)
    }
}
private struct GlobalPairTable:View {
    let workspace:Workspace
    let rows:[GlobalReviewRow]
    var compact = false
    var body:some View {
        if compact {
            List(rows) { row in
                VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(row.leftName).fontWeight(.medium).lineLimit(2)
                        Text(row.rightName).lineLimit(2)
                        Text(row.state + (row.active ? " · Par activo" : "")).font(.caption).foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity, alignment: .leading)
                    VStack(alignment: .trailing, spacing: 5) {
                        let metric = workspace.reviewMetric.metric(row, adjusted: workspace.effectiveReviewAdjustment)
                        Text(metric?.score.map { $0.formatted(.percent.precision(.fractionLength(1))) } ?? "N/D").monospacedDigit()
                        if let metric { Text("\(metric.shared) / \(metric.union) grupos").font(.caption).foregroundStyle(.secondary) }
                        Button("Revisar") { openRow(row) }.disabled(!row.comparable || workspace.busy != nil)
                    }.frame(width: 130, alignment: .trailing)
                }
                DisclosureGroup("Detalles del par") { GlobalPairDetails(workspace: workspace, row: row) }
                    .font(.caption)
                }.padding(.vertical, 6)
            }.listStyle(.inset)
        } else {
        Table(rows) {
            TableColumn("Documento A") {Text($0.leftName).lineLimit(2).help($0.leftName)}.width(min:90,ideal:150)
            TableColumn("Documento B") {Text($0.rightName).lineLimit(2).help($0.rightName)}.width(min:90,ideal:150)
            TableColumn("Coincidencia") {row in
                let metric=workspace.reviewMetric.metric(row,adjusted:workspace.effectiveReviewAdjustment)
                VStack(alignment:.leading,spacing:3) {
                    Text(metric?.score.map {$0.formatted(.percent.precision(.fractionLength(1)))} ?? "N/D").monospacedDigit()
                    if let metric {Text("\(metric.shared) / \(metric.union) grupos").font(.caption)}
                }
            }.width(min:85,ideal:115)
            TableColumn("Estado") {row in
                VStack(alignment:.leading,spacing:3) {
                    Text(row.state).help(row.issue ?? row.format)
                    if row.active {Text("Par activo").fontWeight(.medium)}
                    if row.contrast>0 {Text("Contraste manual")}
                }.font(.caption)
            }.width(min:85,ideal:110)
            TableColumn("Detalles") {row in GlobalPairDetails(workspace:workspace,row:row)}.width(min:110,ideal:180)
            TableColumn("") {row in Button("Revisar") {openRow(row)}.disabled(!row.comparable || workspace.busy != nil)}.width(65)
        }
        }
    }
    private func openRow(_ row: GlobalReviewRow) {
        if row.active, workspace.comparison != nil {
            workspace.showActiveEvidence(row.spreadsheet == nil ? .text : .spreadsheet)
        } else { workspace.openPair(row.leftID, row.rightID) }
    }
}
private struct GlobalPairDetails:View {
    let workspace:Workspace
    let row:GlobalReviewRow
    private func percent(_ value:Double?)->String {value.map {$0.formatted(.percent.precision(.fractionLength(0)))} ?? "N/D"}
    var body:some View {
        VStack(alignment:.leading,spacing:3) {
            if row.binaryEqual {Text("Mismos bytes").fontWeight(.medium)}
            if let count=row.passages {Button("\(count) pasajes") {workspace.showActiveEvidence(.text)}.buttonStyle(.link)}
            else if let sheet=row.spreadsheet {Text("Fórmulas: \(sheet.formulas.shared) · patrones: \(sheet.shifted.shared)").help("Grupos únicos compartidos: \(sheet.formulas.shared) fórmulas exactas y \(sheet.shifted.shared) patrones locales.")}
            else if let text=row.raw {Text("\(text.shared) grupos de texto")}
            if let coverage=row.textCoverage {Text("Palabras A \(percent(coverage.left.score)) · B \(percent(coverage.right.score))").help("Cobertura bruta del par activo; abre Texto para ver las bases y el ajuste.")}
            if let count=row.visualCandidates,let exact=row.visualExact {
                Button("Visual: \(count) candidatos · \(exact) idénticos") {workspace.showActiveEvidence(.resources,visual:true)}.buttonStyle(.link)
            } else {Text("Visual sin calcular")}
            if row.bookmarks>0 {Label("\(row.bookmarks)",systemImage:"bookmark")}
        }.font(.caption)
    }
}
