import SwiftUI
import AstarothCore
import AstarothAnalysis

struct MatrixView: View {
    @Bindable var workspace: Workspace
    @State private var adjusted=true
    @State private var metricChoice:ReviewMetric = .text
    @State private var query=""
    private var docs:[DocumentSnapshot] { workspace.subjects }
    private var shown:[DocumentSnapshot] { docs.filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) } }
    private var pairs:[String:CorpusPair] { Dictionary(uniqueKeysWithValues:(workspace.project.corpus?.pairs ?? []).map { ($0.id,$0) }) }
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            HStack { Text("Matriz del corpus").font(.largeTitle).fontWeight(.semibold); HelpButton(topic:.matrix); Spacer(); Button("Calcular matriz",action:workspace.analyzeCorpus).buttonStyle(.borderedProminent).disabled(docs.count < 2 || workspace.busy != nil) }
            Text("\(docs.count) documentos · \(docs.count * max(0,docs.count-1)/2) pares posibles. Hasta 40 sujetos, 64 MiB adquiridos y 500 000 tokens y celdas en los índices.").font(.callout).foregroundStyle(.primary)
            HStack { TextField("Filtrar nombres",text:$query).textFieldStyle(.roundedBorder); Picker("Métrica",selection:$metricChoice) { ForEach(ReviewMetric.allCases) { Text($0.rawValue).tag($0) } }; Toggle("Ajustado por referencia",isOn:$adjusted).disabled(workspace.reference == nil) }
            Text("Selecciona una celda para abrir sus evidencias. La intensidad representa Jaccard, no probabilidad de copia. — = pendiente; N/D = método no aplicable o unión vacía; Error = no se pudo calcular. N/A = formatos distintos.").font(.caption).foregroundStyle(.primary)
            if docs.count < 2 { ContentUnavailableView("Añade dos archivos del mismo formato",systemImage:"square.grid.3x3",description:Text("Incorpora documentos desde la barra de herramientas o Proyecto.")) }
            else {
                let lookup=pairs
                ScrollView([.horizontal,.vertical]) {
                    LazyVStack(alignment:.leading,spacing:3) {
                        HStack(spacing:3) {
                            Text("Documento / índice").frame(width:180,alignment:.leading)
                            ForEach(shown) { d in Text(label(d)).font(.caption).frame(width:58,height:30).help(d.name) }
                        }
                        ForEach(shown) { row in
                            HStack(spacing:3) {
                                Text(label(row) + " · " + row.name).font(.callout).lineLimit(2).frame(width:180,alignment:.leading)
                                ForEach(shown) { column in cell(row,column,lookup:lookup) }
                            }
                        }
                        Divider().padding(.vertical,10)
                        frequencyTable
                    }.padding(8)
                }.background(Color(nsColor:.textBackgroundColor))
            }
            HStack {
                Button("Gestionar documentos") { workspace.section = .project }
                Spacer()
                Menu("Exportar") { Button("Informe PDF…") { workspace.export("pdf") }; Button("Informe JSON…") { workspace.export("json") }; Button("Matriz CSV…") { workspace.export("csv") } }.disabled(workspace.project.corpus == nil || workspace.busy != nil)
            }
        }.padding(24).onAppear { if docs.allSatisfy({$0.parsed.workbook != nil}) { metricChoice = .values } }
    }
    private func label(_ document:DocumentSnapshot)->String { String((docs.firstIndex { $0.id == document.id } ?? 0)+1) }
    private func cell(_ a:DocumentSnapshot,_ b:DocumentSnapshot,lookup:[String:CorpusPair])->some View {
        let pair=lookup[a.id.uuidString+b.id.uuidString] ?? lookup[b.id.uuidString+a.id.uuidString]
        let useAdjusted=adjusted && workspace.reference != nil
        let metric:TextMetric?
        switch metricChoice {
        case .text:metric=useAdjusted ? pair?.adjusted:pair?.raw
        case .values:metric=useAdjusted ? pair?.spreadsheet?.adjustedValues:pair?.spreadsheet?.values
        case .formulas:metric=useAdjusted ? pair?.spreadsheet?.adjustedFormulas:pair?.spreadsheet?.formulas
        case .shifted:metric=useAdjusted ? pair?.spreadsheet?.adjustedShifted:pair?.spreadsheet?.shifted
        }
        let text=a.id == b.id ? "·" : a.format != b.format ? "N/A" : pair == nil ? "—" : pair?.issue != nil ? "Error" : metric?.score.map { $0.formatted(.percent.precision(.fractionLength(0))) } ?? "N/D"
        return Button { workspace.openPair(a.id,b.id) } label: {
            Text(text).font(.system(.caption,design:.monospaced)).frame(width:58,height:32)
                .background(a.id == b.id ? Color.clear : Color.accentColor.opacity((metric?.score ?? 0)*0.25))
                .overlay(Rectangle().stroke(Color(nsColor:.separatorColor),lineWidth:0.5))
        }.buttonStyle(.plain).disabled(a.id == b.id || a.format != b.format || workspace.busy != nil)
            .help(a.format != b.format ? "Formatos distintos: estas métricas no se aplican.":pair?.issue ?? (a.name + " ↔ " + b.name + " · " + text))
            .accessibilityLabel(a.name + ", " + b.name + ", " + text)
    }
    private var frequencyTable:some View {
        VStack(alignment:.leading,spacing:10) {
            Text("Elementos textuales comunes DOCX").font(.title2).fontWeight(.semibold)
            Text("Primeros 200 grupos compartidos, ordenados por frecuencia. Cada documento cuenta una vez. La frecuencia no se descuenta automáticamente; solo la referencia ajusta el texto.").font(.caption).foregroundStyle(.primary).frame(maxWidth:680,alignment:.leading)
            ForEach(workspace.project.corpus?.frequencies ?? []) { item in
                HStack {
                    Text(item.text).textSelection(.enabled).frame(width:360,alignment:.leading)
                    Text("\(item.documents) de \(workspace.subjects.filter { $0.parsed.workbook == nil && workspace.project.corpus?.indexedDocumentIDs.contains($0.id) == true }.count) documentos indexados").monospacedDigit()
                    if item.inReference { Label("Referencia",systemImage:"doc.text").foregroundStyle(.primary) }
                }.font(.callout)
            }
            if workspace.project.corpus == nil { Text("Calcula la matriz para obtener frecuencias.").foregroundStyle(.primary) }
            if workspace.project.corpus != nil && docs.contains { workspace.project.corpus?.indexedDocumentIDs.contains($0.id) != true } { Text("Hay documentos sin índice: sus pares muestran Error. Las frecuencias solo cuentan los archivos indexados correctamente.").font(.caption).foregroundStyle(.primary) }
        }
    }
}
