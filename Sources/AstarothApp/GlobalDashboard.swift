import SwiftUI
import AstarothCore
import AstarothAnalysis

struct GlobalDashboard:View {
    @Bindable var workspace:Workspace
    @State private var metric:ReviewMetric = .text
    @State private var adjusted=false
    @State private var query=""
    @State private var format="Todos"
    @State private var attentionFirst=true
    @State private var onlyBookmarks=false
    private var summary:GlobalReview { GlobalReview.build(workspace.project) }
    private func rows(_ summary:GlobalReview)->[GlobalReviewRow] {
        summary.rows.filter { row in
            (format=="Todos" || row.format==format) && (!onlyBookmarks || row.bookmarks>0) && (query.isEmpty || (row.leftName+" "+row.rightName).localizedCaseInsensitiveContains(query))
        }.sorted { a,b in
            if attentionFirst,a.contrast != b.contrast { return a.contrast>b.contrast }
            let x=metric.metric(a,adjusted:adjusted)?.score,y=metric.metric(b,adjusted:adjusted)?.score
            if x != y { return (x ?? -1)>(y ?? -1) }
            return (a.leftName,a.rightName,a.id)<(b.leftName,b.rightName,b.id)
        }
    }
    var body:some View {
        let summary=self.summary
        ScrollView {
            VStack(alignment:.leading,spacing:20) {
                HStack(alignment:.top) {
                    Text("Resumen global").font(.largeTitle).fontWeight(.semibold)
                    HelpButton(topic:.global)
                    Spacer()
                    Button("Guardar…",action:workspace.save).disabled(workspace.busy != nil)
                    Menu("Exportar") {
                        Button("Informe PDF…") { workspace.export("pdf") }
                        Button("Evidencias JSON…") { workspace.export("json") }
                        Button("Matriz CSV…") { workspace.export("csv") }
                    }.fixedSize().disabled(!workspace.hasExport || workspace.busy != nil)
                }
                TextField("Nombre del proyecto",text:Binding(get:{workspace.project.name},set:{workspace.rename($0)})).textFieldStyle(.roundedBorder).frame(maxWidth:490).disabled(workspace.busy != nil)
                Text("Coincidencias por método y atención marcada por el revisor. Abre cada par para comprobar sus fuentes.").font(.title3)
                Grid(alignment:.leading,horizontalSpacing:24,verticalSpacing:10) {
                    GridRow { Text("Archivos");Text("\(summary.docx) DOCX · \(summary.xlsx) XLSX").monospacedDigit() }
                    GridRow { Text("Pares compatibles");Text("\(summary.calculated) calculados de \(summary.comparable) · \(summary.pending) pendientes").monospacedDigit() }
                    GridRow { Text("Cobertura");Text("\(summary.partial) pares parciales · \(summary.rows.filter { $0.comparable && $0.issue != nil }.count) con error").monospacedDigit() }
                    GridRow { Text("Revisión manual");Text("Anotaciones vigentes: \(summary.currentAnnotations) · requieren contraste: \(summary.contrast) · marcadores: \(summary.bookmarks)").monospacedDigit() }
                }
                HStack {
                    Button("Calcular matriz",action:workspace.analyzeCorpus).buttonStyle(.borderedProminent).disabled(workspace.subjects.count<2 || workspace.busy != nil)
                    Button("Abrir matriz") { workspace.section = .matrix }
                    Button("Cuaderno") { workspace.section = .notebook }
                }
                Divider()
                HStack { Text("Pares para revisar").font(.title2).fontWeight(.semibold);HelpButton(topic:.global);Spacer() }
                ViewThatFits(in:.horizontal) {
                    HStack { metricPicker;Toggle("Ajustado por referencia",isOn:$adjusted).disabled(workspace.reference == nil) }
                    VStack(alignment:.leading) { metricPicker;Toggle("Ajustado por referencia",isOn:$adjusted).disabled(workspace.reference == nil) }
                }
                HStack {
                    TextField("Filtrar archivos",text:$query).textFieldStyle(.roundedBorder)
                    Picker("Formato",selection:$format) { ForEach(["Todos","DOCX","XLSX"],id:\.self) { Text($0) } }.frame(maxWidth:170)
                    Toggle("Marcadores",isOn:$onlyBookmarks)
                }
                Toggle("Atención manual primero",isOn:$attentionFirst)
                let shown=rows(summary)
                if shown.isEmpty {
                    ContentUnavailableView("Sin pares visibles",systemImage:"doc.on.doc",description:Text(workspace.subjects.count<2 ? "Incorpora al menos dos documentos del mismo formato.":"Prueba otro filtro o incorpora archivos del mismo formato."))
                } else {
                    Table(shown) {
                        TableColumn("Documento A") { Text($0.leftName).lineLimit(2) }.width(min:100,ideal:150)
                        TableColumn("Documento B") { Text($0.rightName).lineLimit(2) }.width(min:100,ideal:150)
                        TableColumn("Coincidencia") { row in
                            VStack(alignment:.leading,spacing:3) {
                                Text(metric.metric(row,adjusted:adjusted)?.score.map {$0.formatted(.percent.precision(.fractionLength(1)))} ?? "N/D").monospacedDigit()
                                if let value=metric.metric(row,adjusted:adjusted) { Text("\(value.shared) / \(value.union) grupos").font(.caption) }
                            }
                        }.width(min:90,ideal:115)
                        TableColumn("Estado") { row in
                            VStack(alignment:.leading,spacing:3) {
                                Text(row.state).help(row.issue ?? row.format)
                                Text(row.contrast>0 ? "Contraste manual":"\(row.annotations) notas").font(.caption)
                            }
                        }.width(min:90,ideal:110)
                        TableColumn("Detalles") { row in
                            VStack(alignment:.leading,spacing:3) {
                                if row.binaryEqual { Text("Mismos bytes").fontWeight(.medium) }
                                if let count=row.passages {
                                    Button("\(count) pasajes retenidos") { workspace.showActiveEvidence(.text) }.buttonStyle(.link)
                                } else if let sheet=row.spreadsheet { Text("\(sheet.formulas.shared) fórmulas · \(sheet.shifted.shared) patrones") }
                                else if let text=row.raw { Text("\(text.shared) grupos de texto") }
                                if let count=row.visualCandidates,let exact=row.visualExact {
                                    Button("Visual: \(count) candidatos · \(exact) pares idénticos") {workspace.showActiveEvidence(.resources,visual:true)}.buttonStyle(.link)
                                } else { Text("Visual: sin calcular") }
                                if row.bookmarks>0 { Label("\(row.bookmarks)",systemImage:"bookmark") }
                            }.font(.caption)
                        }.width(min:130,ideal:170)
                        TableColumn("") { row in Button("Revisar") { workspace.openPair(row.leftID,row.rightID) }.disabled(!row.comparable || workspace.busy != nil) }.width(65)
                    }.frame(height:320)
                }
                Text("N/D = método no aplicable o unión vacía. Cada porcentaje conserva su denominador; no se suman texto, fórmulas e imágenes. Los recuentos de pasajes e imágenes son los retenidos del par activo; visual sin calcular no significa ausencia. La prioridad manual proviene de las anotaciones, no de una probabilidad de plagio.").font(.caption)
                if summary.historicalAnnotations>0 { Text("\(summary.historicalAnnotations) contextos históricos fuera del corpus o referencia actuales; conservados en el cuaderno.").font(.caption) }
                Divider()
                HStack {
                    Text("Referencia común").font(.headline);HelpButton(topic:.reference)
                    Spacer()
                    if workspace.reference == nil { Button("Añadir referencia…") { workspace.chooseDocuments(role:.reference) }.disabled(workspace.busy != nil) }
                }
                Text(workspace.reference.map { $0.name+" · "+$0.format } ?? "Sin referencia. Cada formato aplica su propio ajuste.")
                DisclosureGroup("Documentos y referencia") {
                    ForEach(workspace.project.documents) { document in
                        HStack {
                            Text(document.name+" · "+document.format).lineLimit(2)
                            Spacer()
                            Button("Inspeccionar") { workspace.selectedDocument=document.id;workspace.section = .documents }
                            Button("Quitar") { workspace.remove(document.id) }.disabled(workspace.busy != nil)
                        }.padding(.vertical,5)
                    }
                }
                Button("Incorporar DOCX o XLSX…") { workspace.chooseDocuments(role:.subject) }.disabled(workspace.busy != nil || workspace.subjects.count>=CorpusBudget.subjects)
                ProjectIssues(documents:workspace.project.documents,errors:workspace.project.errors)
            }.padding(24).frame(maxWidth:1180,alignment:.leading).frame(maxWidth:.infinity,alignment:.leading)
        }.foregroundStyle(.primary).onAppear { if workspace.leftDocument?.parsed.workbook != nil { metric = .values } }
    }
    private var metricPicker:some View {
        Picker("Ordenar y mostrar",selection:$metric) { ForEach(ReviewMetric.allCases) { Text($0.rawValue).tag($0) } }.frame(maxWidth:350)
    }
}
