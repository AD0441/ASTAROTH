import SwiftUI
import AstarothCore
import AstarothParsers
import AstarothAnalysis

extension FieldState {
    var title: String { switch self { case .available: "Disponible"; case .absent: "Ausente"; case .unsupported: "No soportado"; case .unreadable: "No legible"; case .error: "Error" } }
}
struct DocumentsView: View {
    @Bindable var workspace: Workspace
    @State private var query = ""
    private var documents: [DocumentSnapshot] {
        workspace.project.documents.filter { query.isEmpty || $0.name.localizedCaseInsensitiveContains(query) || $0.format.localizedCaseInsensitiveContains(query) }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ReviewPageHeader(title: "Documentos", subtitle: "Archivos adquiridos, propiedades y fuentes originales", topic: .coverage) {
                Button("Incorporar…") { workspace.chooseDocuments(role: .subject) }.disabled(workspace.busy != nil || workspace.subjects.count >= CorpusBudget.subjects)
            }
            HStack {
                TextField("Buscar por nombre o formato", text: $query).textFieldStyle(.roundedBorder).frame(maxWidth: 360)
                Spacer()
                Text("\(documents.count) archivos").font(.caption).foregroundStyle(.secondary)
            }
            if workspace.project.documents.isEmpty {
                ContentUnavailableView("Aún no hay documentos", systemImage: "doc.on.doc", description: Text("Incorpora DOCX, PDF o XLSX para revisar sus fuentes."))
            } else if documents.isEmpty {
                ContentUnavailableView("Sin documentos visibles", systemImage: "magnifyingglass", description: Text("Prueba otro nombre o formato."))
            } else {
                HSplitView {
                    List(documents, selection: $workspace.selectedDocument) { document in
                        HStack(alignment: .top, spacing: 9) {
                            DocumentFormatIcon(format: document.format)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(document.name).fontWeight(.medium).lineLimit(2)
                                Text((document.role == .reference ? "Referencia · " : "") + document.format).font(.caption).foregroundStyle(.secondary)
                            }
                        }.padding(.vertical, 7).tag(document.id)
                    }.listStyle(.inset).frame(minWidth: 180, idealWidth: 220, maxWidth: 275)
                    if let document = documents.first(where: { $0.id == workspace.selectedDocument }) ?? documents.first {
                        DocumentInspector(document: document).id(document.id).frame(minWidth: 360)
                    }
                }.reviewPanel()
            }
        }.padding(20)
    }
}
struct DocumentInspector: View {
    let document: DocumentSnapshot
    @State private var tab = "Propiedades"
    @State private var source: SourceSelection?
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 8) {
                HStack { DocumentFormatIcon(format: document.format); Text(document.name).font(.title2).fontWeight(.semibold).lineLimit(2).help(document.name).textSelection(.enabled); HelpButton(topic: tab == "Texto" ? .text : tab == "Estructura" ? .structure : tab == "Cobertura" ? .coverage : .metadata) }
                Text(document.role == .reference ? "Referencia común · copia adquirida" : "Documento sujeto a comparación · copia adquirida").foregroundStyle(.secondary)
                Text("SHA-256  " + document.sha256).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                Text("Adquisición: \(document.acquiredAt.formatted(date: .abbreviated, time: .standard)) · \(document.bytes.count.formatted()) bytes").font(.caption).foregroundStyle(.secondary)
                if let modified = document.fileModifiedAt { Text("Modificación en sistema de archivos: \(modified.formatted(date: .abbreviated, time: .standard))").font(.caption).foregroundStyle(.secondary) }
            }.padding(.horizontal, 18).padding(.top, 16)
            Picker("Inspección", selection: $tab) {
                ForEach((document.parsed.pdf != nil ? ["Propiedades","Texto","Cobertura"] : ["Propiedades", document.parsed.workbook == nil ? "Texto":"Celdas", "Estructura", "Cobertura"]), id: \.self) { Text(LocalizedStringKey($0)).tag($0) }
            }.pickerStyle(.segmented).padding(.horizontal, 20)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 16) {
                    switch tab {
                    case "Propiedades":
                        Text("Valores originales declarados por el archivo. No equivalen a autoría verificada ni a una cronología completa.").font(.callout).foregroundStyle(.secondary)
                        ForEach(Array(document.parsed.properties.prefix(2000))) { property in
                            VStack(alignment: .leading, spacing: 5) {
                                HStack(alignment: .top) {
                                    Text(shortKey(property.key)).font(.headline)
                                    Spacer(); Text(property.state.title).font(.caption).foregroundStyle(.secondary)
                                }
                                Text(property.original ?? "—").textSelection(.enabled)
                                Button { source = SourceSelection(document: document, location: property.source) } label: { Text(property.source.part).font(.caption) }.buttonStyle(.link)
                            }
                            Divider()
                        }
                        Text("Hasta 2000 propiedades visibles; JSON conserva todas las extraídas.").font(.caption).foregroundStyle(.secondary)
                    case "Celdas": SpreadsheetCellsView(document:document) { source=SourceSelection(document:document,location:$0) }
                    case "Texto":
                        Text(document.parsed.pdf != nil ? "Texto seleccionable por página, en el orden de lectura de PDFKit. Sin OCR ni recomposición de columnas o guiones." : "Texto extraído. No es un renderizado completo de Word. Las inserciones también forman parte del texto actual; sus rastros se muestran por separado.").font(.callout).foregroundStyle(.secondary)
                        ForEach(Array(document.parsed.segments.prefix(1000))) { segment in
                            VStack(alignment: .leading, spacing: 6) {
                                Text(kindTitle(segment.kind)).font(.caption).foregroundStyle(.secondary)
                                Text(segment.text.isEmpty ? "(Párrafo vacío)" : String(segment.text.prefix(12000))).textSelection(.enabled)
                                if segment.text.count > 12000 { Text("Vista abreviada a 12 000 caracteres.").font(.caption).foregroundStyle(.secondary) }
                                Button("Revisar origen") { source = SourceSelection(document: document, location: segment.source) }.buttonStyle(.link).font(.caption)
                            }
                            Divider()
                        }
                        Text("Hasta 1000 segmentos visibles; exportación JSON sin esta abreviación.").font(.caption).foregroundStyle(.secondary)
                    case "Estructura":
                        Text("Bloques en orden de aparición y estilos explícitos. No representa el diseño visual de Word o Excel.").foregroundStyle(.secondary)
                        ForEach(Array(document.parsed.structure.prefix(1000)), id: \.source) { block in
                            HStack { Text(block.signature).font(.system(.body, design: .monospaced)); Spacer(); Button("Origen") { source = SourceSelection(document: document, location: block.source) }.buttonStyle(.link) }
                        }
                        Text("\(min(document.parsed.structure.count, 1000)) de \(document.parsed.structure.count) bloques visibles; JSON conserva todos los extraídos.").font(.caption).foregroundStyle(.secondary)
                        Divider()
                        Text("Recursos incorporados (\(document.parsed.resources.count))").font(.headline)
                        ForEach(document.parsed.resources, id: \.part) { resource in
                            VStack(alignment: .leading, spacing: 4) {
                                Button(resource.part) { source = SourceSelection(document: document, location: Location(resource.part, "/(bytes)")) }.buttonStyle(.link)
                                Text("\(resource.bytes) bytes · SHA-256 \(resource.sha256)").font(.caption).textSelection(.enabled)
                            }
                        }
                    default:
                        Text("Ausente significa que la parte o el campo fue buscado y no se encontró. No soportado significa que esta versión no lo inspecciona.").foregroundStyle(.secondary)
                        ForEach(document.parsed.coverage) { property in
                            LabeledContent(property.key, value: property.state.title + (property.original.map { " · " + $0 } ?? ""))
                        }
                        if document.parsed.issues.isEmpty == false {
                            Divider(); Text("Problemas de lectura").font(.headline)
                            ForEach(Array(Set(document.parsed.issues)).sorted(), id: \.self) { Text($0).foregroundStyle(.secondary) }
                        }
                        Divider(); Text(document.parsed.pdf != nil ? "Páginas PDF (\(document.parsed.parts.count))" : "Inventario ZIP (\(document.parsed.parts.count) partes)").font(.headline)
                        ForEach(document.parsed.parts, id: \.self) { part in
                            Button(part) { source = SourceSelection(document: document, location: document.parsed.segments.first(where:{$0.source.part==part})?.source ?? Location(part, "/")) }.buttonStyle(.link).font(.caption)
                        }
                    }
                }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
            }
        }.sheet(item: $source) { SourceView(selection: $0) }
    }
    private func shortKey(_ key: String) -> String { key.split(separator: "}").last.map(String.init) ?? key }
}
func kindTitle(_ kind: TextKind) -> String {
    switch kind { case .current: "Texto actual"; case .inserted: "Inserción registrada"; case .deleted: "Eliminación registrada"; case .hidden: "Oculto explícito"; case .comment: "Comentario"; case .header: "Encabezado"; case .footer: "Pie" }
}
struct XMLSourceView: View {
    let selection: SourceSelection
    @Environment(\.dismiss) private var dismiss
    @State private var rawPart = "Cargando parte…"
    @State private var excerpt: SourceExcerpt?
    private var segment: Segment? {
        let candidates = selection.document.parsed.segments.filter { $0.source.part == selection.location.part }
        return candidates.first { $0.source.path == selection.location.path } ?? candidates.filter { selection.location.path.hasPrefix($0.source.path + "/") }.max { $0.source.path.count < $1.source.path.count }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack { Text("Origen verificable").font(.title2).fontWeight(.semibold); Spacer(); Button("Cerrar") { dismiss() }.keyboardShortcut(.cancelAction) }
            Text(selection.document.name).font(.headline)
            Text("SHA-256 " + selection.document.sha256).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
            ScrollView(.horizontal) { Text(selection.location.label).font(.system(.caption, design: .monospaced)).textSelection(.enabled) }
            if let segment {
                Text("Fragmento extraído · \(kindTitle(segment.kind))").font(.headline)
                if let match = excerpt?.match { Text("Rango señalado: " + match).fontWeight(.semibold).textSelection(.enabled) }
                ScrollView { Text(excerpt?.text ?? "Cargando fragmento…").textSelection(.enabled).frame(maxWidth: .infinity, alignment: .leading).padding(12) }
                    .frame(maxHeight: 160).background(Color(nsColor: .textBackgroundColor))
            }
            Text("Parte original en texto · vista abreviada a 100 000 caracteres").font(.headline)
            ScrollView([.horizontal, .vertical]) { Text(rawPart).font(.system(.caption, design: .monospaced)).textSelection(.enabled).padding(12) }
                .frame(maxWidth: .infinity, maxHeight: .infinity).background(Color(nsColor: .textBackgroundColor))
            Text("Vista de inspección, sin ejecutar contenido ni resolver enlaces. No es el documento renderizado por Word o Excel.").font(.caption).foregroundStyle(.secondary)
        }.padding(24).frame(minWidth: 720, idealWidth: 850, minHeight: 560, idealHeight: 650)
            .task(id: selection.id) {
                do {
                    if let segment { excerpt = try await SourceContext.load(segment.text, tokenStart: selection.location.tokenStart, tokenCount: selection.location.tokenCount) }
                    rawPart = try await DOCXParser.inspectPart(selection.document.bytes, part: selection.location.part)
                }
                catch is CancellationError { }
                catch { rawPart = error.localizedDescription }
            }
    }
}
