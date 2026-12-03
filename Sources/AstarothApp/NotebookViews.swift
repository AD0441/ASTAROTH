import SwiftUI
import AstarothCore

struct AnnotationEditor: View {
    @Bindable var workspace: Workspace
    let context: ReviewContext
    private var current: ReviewDraft? { workspace.reviewDraft?.context.key == context.key ? workspace.reviewDraft : nil }
    private var full: Bool { (workspace.project.reviewEvents?.count ?? 0) >= CorpusBudget.reviewEvents }
    var body: some View {
        VStack(alignment:.leading,spacing:12) {
            HStack { Label("Anotación del revisor",systemImage:"square.and.pencil").font(.headline); HelpButton(topic:.notebook); Spacer(); Button("Abrir cuaderno") { if workspace.commitReviewDraft() { workspace.section = .notebook } } }
            Text("Tu interpretación se guarda aparte del hecho observado. No modifica los documentos ni las métricas.").font(.caption).foregroundStyle(.primary)
            Picker("Estado manual",selection:Binding(get:{ current?.status ?? .pending },set:{ workspace.editReview(contextKey:context.key,status:$0) })) { ForEach(ReviewStatus.allCases) { Text($0.rawValue).tag($0) } }
            TextField("Revisor declarado",text:Binding(get:{ current?.author ?? "" },set:{ workspace.editReview(contextKey:context.key,author:$0) })).textFieldStyle(.roundedBorder)
            TextEditor(text:Binding(get:{ current?.note ?? "" },set:{ workspace.editReview(contextKey:context.key,note:$0) })).font(.body).frame(minHeight:90,maxHeight:150).border(Color(nsColor:.separatorColor)).accessibilityLabel("Nota del revisor")
            HStack {
                Toggle("Guardar como marcador",isOn:Binding(get:{ current?.bookmarked ?? false },set:{ workspace.editReview(contextKey:context.key,bookmarked:$0) }))
                Spacer(); Text("\(current?.note.count ?? 0) / 4000").font(.caption).foregroundStyle(.primary)
                Button("Guardar anotación") { workspace.commitReviewDraft() }.disabled(current?.modified != true)
            }
            if full { Text("Cuaderno completo: 2000 registros. Se conserva el historial existente.").font(.callout).foregroundStyle(.primary) }
            if let prior=workspace.latestReview(context) { Text("Último registro: " + prior.recordedAt.formatted(date:.abbreviated,time:.shortened) + " · " + prior.author).font(.caption).foregroundStyle(.primary) }
        }.disabled(full || workspace.busy != nil || current == nil)
            .task(id:context.key + (workspace.reviewDraft == nil ? "empty" : "draft")) { workspace.prepareReview(context) }
    }
}
struct NotebookView: View {
    @Bindable var workspace: Workspace
    @State private var query=""
    @State private var onlyBookmarks=false
    private var latest: [ReviewEvent] {
        var keys=Set<String>()
        return (workspace.project.reviewEvents ?? []).reversed().filter { keys.insert($0.context.key).inserted }.filter { (!onlyBookmarks || $0.bookmarked) && (query.isEmpty || ($0.context.title+" "+$0.note+" "+$0.author).localizedCaseInsensitiveContains(query)) }
    }
    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            HStack { Text("Cuaderno de revisión").font(.largeTitle).fontWeight(.semibold); HelpButton(topic:.notebook); Spacer(); HelpButton(topic:.report); Button("Informe PDF…") { workspace.export("pdf") }.disabled(!workspace.hasExport || workspace.busy != nil); Button("Guardar proyecto…",action:workspace.save).disabled(workspace.busy != nil) }
            Text("Estados y notas manuales, separados de las evidencias. El historial registra cada guardado; los nombres de revisor son declarados.").foregroundStyle(.primary)
            HStack { TextField("Buscar anotaciones",text:$query).textFieldStyle(.roundedBorder); Toggle("Solo marcadores",isOn:$onlyBookmarks) }
            if latest.isEmpty { ContentUnavailableView("Sin anotaciones visibles",systemImage:"book.closed",description:Text("Abre un pasaje o una ficha de evidencia y añade tu revisión.")) }
            else {
                List(latest) { event in
                    VStack(alignment:.leading,spacing:9) {
                        HStack { if event.bookmarked { Image(systemName:"bookmark.fill").accessibilityLabel("Marcador") }; Text(event.context.title).font(.headline); Spacer(); Text(event.status.rawValue).font(.callout) }
                        Text(event.note.isEmpty ? "Sin comentario escrito" : event.note).textSelection(.enabled)
                        Text(event.author + " · " + event.recordedAt.formatted(date:.abbreviated,time:.shortened)).font(.caption).foregroundStyle(.primary)
                        if event.context.isAvailable(in:workspace.project.documents) {
                            Button("Abrir comparación") { workspace.openReviewedPair(event.context) }.disabled(workspace.busy != nil)
                        } else { Text("El documento o la referencia de esta revisión ya no coincide con el proyecto actual. Se conserva la anotación histórica.").font(.caption).foregroundStyle(.primary) }
                        DisclosureGroup("Historial de esta anotación") {
                            ForEach((workspace.project.reviewEvents ?? []).filter { $0.context.key == event.context.key }) { revision in
                                VStack(alignment:.leading,spacing:4) {
                                    Text(revision.status.rawValue + " · " + revision.author).fontWeight(.medium)
                                    Text(revision.recordedAt.formatted(date:.abbreviated,time:.standard)).font(.caption)
                                    Text(revision.note.isEmpty ? "Sin comentario escrito" : revision.note).textSelection(.enabled)
                                }.padding(.vertical,6)
                            }
                        }
                    }.padding(.vertical,9)
                }
            }
            Text("\(latest.count) anotaciones visibles · \(workspace.project.reviewEvents?.count ?? 0) registros históricos. El proyecto conserva texto y metadatos sensibles.").font(.caption).foregroundStyle(.primary)
        }.padding(24).onAppear { workspace.commitReviewDraft() }
    }
}
