import SwiftUI
import AstarothCore
import AstarothAnalysis

struct MetadataComparison: View {
    let workspace: Workspace
    let left: DocumentSnapshot
    let right: DocumentSnapshot
    private var rows: [MetadataComparisonRow] { ReviewProjection.metadata(left: left.parsed, right: right.parsed) }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Table(Array(rows.prefix(2000))) {
                TableColumn("Campo") { row in Text(row.title).help(row.key) }.width(min: 110, ideal: 180)
                TableColumn("Documento A") { row in PropertyValues(properties: row.left, document: left, workspace: workspace) }
                TableColumn("Documento B") { row in PropertyValues(properties: row.right, document: right, workspace: workspace) }
            }.tableStyle(.inset)
            Text("\(min(rows.count, 2000)) de \(rows.count) campos visibles. Fechas y valores originales; sin normalización cronológica. No extraído puede deberse a una parte no legible: consulta Cobertura.").font(.caption).foregroundStyle(.secondary).padding(.horizontal, 20).padding(.bottom, 12)
        }
    }
}
struct PropertyValues: View {
    let properties: [Property]
    let document: DocumentSnapshot
    let workspace: Workspace
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            if properties.isEmpty { Text("No extraído · ver cobertura").foregroundStyle(.secondary) }
            ForEach(Array(properties.prefix(8))) { property in
                Text(property.original.map { $0.isEmpty ? "(Cadena vacía)" : $0 } ?? "—").lineLimit(3).textSelection(.enabled)
                HStack {
                    Text(property.state.title).font(.caption).foregroundStyle(.secondary)
                    Button("Origen") { workspace.sourceSelection = SourceSelection(document: document, location: property.source) }.buttonStyle(.link).font(.caption)
                }
            }
            if properties.count > 8 { Text("Primeros 8 de \(properties.count) valores; inspector y JSON conservan los originales.").font(.caption).foregroundStyle(.secondary) }
        }.padding(.vertical, 7)
    }
}
struct IdentifierComparison: View {
    let workspace: Workspace
    let left: DocumentSnapshot
    let right: DocumentSnapshot
    private var rows: [IdentifierComparisonRow] { ReviewProjection.identifiers(left: left.parsed, right: right.parsed) }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if rows.isEmpty { ContentUnavailableView("Sin identificadores observados", systemImage: "number", description: Text("La ausencia no prueba manipulación. Consulta la cobertura de cada documento.")) }
            else {
                Table(Array(rows.prefix(2000))) {
                    TableColumn("Clase", value: \.kind).width(min: 60, ideal: 90)
                    TableColumn("Valor original") { Text($0.value).font(.system(.body, design: .monospaced)).textSelection(.enabled) }
                    TableColumn("A · ocurrencias") { row in IdentifierSource(items: row.left, document: left, workspace: workspace) }
                    TableColumn("B · ocurrencias") { row in IdentifierSource(items: row.right, document: right, workspace: workspace) }
                    TableColumn("Comparación") { Text($0.left.isEmpty == false && $0.right.isEmpty == false ? "Compartido" : "Observado en un lado").font(.callout) }
                }.tableStyle(.inset)
            }
            Text("\(min(rows.count, 2000)) de \(rows.count) valores visibles. Recuento de ocurrencias extraídas, no frecuencia en un corpus ni rareza. Un RSID compartido puede proceder de una plantilla.").font(.caption).foregroundStyle(.secondary).padding(.horizontal, 20).padding(.bottom, 12)
        }
    }
}
struct IdentifierSource: View {
    let items: [Identifier]
    let document: DocumentSnapshot
    let workspace: Workspace
    var body: some View {
        HStack {
            Text(items.count.formatted()).monospacedDigit()
            if let first = items.first { Button("Origen") { workspace.sourceSelection = SourceSelection(document: document, location: first.source) }.buttonStyle(.link) }
        }
    }
}
struct ExactResourceComparison: View {
    let workspace: Workspace
    let left: DocumentSnapshot
    let right: DocumentSnapshot
    private var rows: [ResourceComparisonRow] { ReviewProjection.resources(left: left.parsed, right: right.parsed) }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if rows.isEmpty { ContentUnavailableView("Sin recursos incorporados observados", systemImage: "photo.on.rectangle", description: Text("Se revisan las imágenes relacionadas soportadas y el inventario word/media. No se resuelven enlaces externos.")) }
            else {
                Table(Array(rows.prefix(2000))) {
                    TableColumn("SHA-256") { Text($0.hash).font(.system(.caption, design: .monospaced)).lineLimit(2).textSelection(.enabled).help($0.hash) }
                    TableColumn("Documento A") { ResourceSources(items: $0.left, document: left, workspace: workspace) }
                    TableColumn("Documento B") { ResourceSources(items: $0.right, document: right, workspace: workspace) }
                    TableColumn("Resultado") { Text($0.left.isEmpty == false && $0.right.isEmpty == false ? "Mismos bytes" : "Observado en un lado") }
                }.tableStyle(.inset)
            }
            Text("\(min(rows.count, 2000)) de \(rows.count) hashes visibles. Identidad binaria del recurso; el modo «Parecido visual» busca posibles versiones editadas.").font(.caption).foregroundStyle(.secondary).padding(.horizontal, 20).padding(.bottom, 12)
        }
    }
}
struct ResourceSources: View {
    let items: [Resource]
    let document: DocumentSnapshot
    let workspace: Workspace
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            if items.isEmpty { Text("No observado").foregroundStyle(.secondary) }
            ForEach(Array(items.prefix(8)), id: \.part) { item in
                ResourcePreview(document:document,resource:item)
                Button(item.part) { workspace.sourceSelection = SourceSelection(document: document, location: Location(item.part, "/(bytes)")) }.buttonStyle(.link)
                Text("\(item.bytes.formatted()) bytes").font(.caption).foregroundStyle(.secondary)
            }
            if items.count > 8 { Text("8 de \(items.count) recursos; resto en el inspector.").font(.caption).foregroundStyle(.secondary) }
        }.padding(.vertical, 6)
    }
}
struct StructureComparison: View {
    let workspace: Workspace
    let left: DocumentSnapshot
    let right: DocumentSnapshot
    private var firstDifference: Int? {
        (0..<max(left.parsed.structure.count, right.parsed.structure.count)).first { index in
            index >= left.parsed.structure.count || index >= right.parsed.structure.count || left.parsed.structure[index].signature != right.parsed.structure[index].signature
        }
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(left.parsed.structure.isEmpty && right.parsed.structure.isEmpty ? "Sin bloques soportados para comparar. Consulta la cobertura." : firstDifference.map { "Primera divergencia: bloque \($0 + 1)" } ?? "Las secuencias soportadas coinciden.").font(.headline)
                Spacer()
                if let finding = workspace.comparison?.findings.first(where: { $0.dimension == "Estructura" }) { Button("Ficha de evidencia") { workspace.showEvidence(finding) } }
            }.padding(.horizontal, 20).padding(.top, 18)
            HSplitView {
                StructureColumn(side: "A", document: left, differingIndex: firstDifference, workspace: workspace)
                StructureColumn(side: "B", document: right, differingIndex: firstDifference, workspace: workspace)
            }
        }
    }
}
struct StructureColumn: View {
    let side: String
    let document: DocumentSnapshot
    let differingIndex: Int?
    let workspace: Workspace
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(side + " · " + document.name).font(.headline).lineLimit(2)
            ScrollViewReader { proxy in
                List(Array(document.parsed.structure.prefix(1000)), id: \.source) { block in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) { Text(block.signature); Text(block.source.part).font(.caption).foregroundStyle(.secondary) }
                        Spacer()
                        Button("Origen") { workspace.sourceSelection = SourceSelection(document: document, location: block.source) }.buttonStyle(.link)
                    }
                    .listRowBackground(differingIndex.flatMap { document.parsed.structure.indices.contains($0) ? document.parsed.structure[$0].source : nil } == block.source ? Color.accentColor.opacity(0.12) : Color.clear)
                    .id(block.source)
                }
                .onChange(of: differingIndex, initial: true) {
                    if let index = differingIndex, index < min(1000, document.parsed.structure.count) { proxy.scrollTo(document.parsed.structure[index].source, anchor: .center) }
                }
            }
            Text("\(min(1000, document.parsed.structure.count)) de \(document.parsed.structure.count) bloques visibles.").font(.caption).foregroundStyle(.secondary)
        }.padding(16).frame(minWidth: 240)
    }
}
struct EditingComparison: View {
    let workspace: Workspace
    let left: DocumentSnapshot
    let right: DocumentSnapshot
    var body: some View {
        HSplitView {
            EditingColumn(side: "A", document: left, workspace: workspace)
            EditingColumn(side: "B", document: right, workspace: workspace)
        }
    }
}
struct EditingColumn: View {
    let side: String
    let document: DocumentSnapshot
    let workspace: Workspace
    private var segments: [Segment] { document.parsed.segments.filter { [.inserted, .deleted, .hidden, .comment].contains($0.kind) } }
    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 15) {
                Text(side + " · " + document.name).font(.headline)
                if segments.isEmpty { Text("Sin rastros soportados registrados. No equivale a ausencia de edición.").foregroundStyle(.secondary) }
                ForEach(Array(segments.prefix(1000))) { segment in
                    Text(kindTitle(segment.kind)).font(.caption).fontWeight(.medium)
                    Text(String(segment.text.prefix(12000))).textSelection(.enabled)
                    if segment.text.count > 12000 { Text("Vista abreviada a 12 000 caracteres. Abre el origen para revisar el contexto conservado; el proyecto y JSON mantienen el texto extraído completo.").font(.caption).foregroundStyle(.secondary) }
                    Button("Origen") { workspace.sourceSelection = SourceSelection(document: document, location: segment.source) }.buttonStyle(.link)
                    Divider()
                }
                Text("\(min(1000, segments.count)) de \(segments.count) segmentos visibles. Las inserciones también están en el texto actual.").font(.caption).foregroundStyle(.secondary)
                DisclosureGroup("Autores, fechas e identificadores declarados") {
                    ForEach(document.parsed.properties.filter { ["ins.", "del.", "comment."].contains(where: $0.key.hasPrefix) }) { property in
                        Text(property.key + ": " + (property.original ?? property.state.title)).font(.callout).textSelection(.enabled)
                        Button("Origen") { workspace.sourceSelection = SourceSelection(document: document, location: property.source) }.buttonStyle(.link)
                    }
                }
            }.padding(20).frame(maxWidth: .infinity, alignment: .leading)
        }.frame(minWidth: 240)
    }
}
