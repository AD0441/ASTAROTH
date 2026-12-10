import SwiftUI
import AstarothCore

struct PassageBrowser: View {
    @Bindable var workspace: Workspace
    let passages: [MatchedPassage]
    @Binding var previewSide: String
    private var selected: MatchedPassage? { passages.first { $0.id == workspace.selectedPassageID } ?? passages.first }
    private var selection: Binding<String?> {
        Binding(get: { selected?.id }, set: { value in
            guard workspace.commitReviewDraft() else { return }
            workspace.selectedPassageID = value; workspace.reviewDraft = nil
        })
    }
    var body: some View {
        GeometryReader { geometry in
            if let selected {
                if geometry.size.width >= 860 {
                    HStack(alignment: .top, spacing: 14) {
                        reading(selected).frame(maxWidth: .infinity)
                        PassagePreview(workspace: workspace, passage: selected, side: $previewSide)
                            .frame(width: min(380, geometry.size.width * 0.34)).reviewPanel()
                    }
                } else {
                    VStack(spacing: 12) {
                        matches(compact: true).frame(height: 112).reviewPanel()
                        ScrollView {
                            VStack(spacing: 12) {
                                DisclosureGroup("Vista previa del origen") {
                                    PassagePreview(workspace: workspace, passage: selected, side: $previewSide).frame(height: 420)
                                }.padding(12).reviewPanel()
                                PassageDetail(workspace: workspace, passage: selected, visible: passages, showPDFPages: false)
                                    .id(selected.id).frame(minHeight: 500).reviewPanel()
                            }
                        }
                    }
                }
            }
        }
    }
    private func reading(_ passage: MatchedPassage) -> some View {
        VStack(spacing: 12) {
            matches(compact: false).frame(height: 145).reviewPanel()
            PassageDetail(workspace: workspace, passage: passage, visible: passages, showPDFPages: false)
                .id(passage.id).reviewPanel()
        }
    }
    private func matches(compact: Bool) -> some View {
        Table(passages, selection: selection) {
            TableColumn("Pasaje") { passage in
                VStack(alignment: .leading, spacing: 3) {
                    Text(String(passage.left.text.prefix(250))).lineLimit(compact ? 1 : 2)
                    if !compact && passage.allGramsInReference { Text("Grupos presentes en referencia").font(.caption).foregroundStyle(.secondary) }
                    else if !compact && passage.referenceGrams > 0 { Text("Incluye tramos de referencia").font(.caption).foregroundStyle(.secondary) }
                }.padding(.vertical, compact ? 0 : 3)
            }.width(min: 150, ideal: 270)
            TableColumn("Palabras") { Text($0.words.formatted()).monospacedDigit() }.width(58)
            TableColumn("Ubicación") { passage in
                VStack(alignment: .leading, spacing: 3) {
                    Text(sourceLabel("A", passage.left.location))
                    Text(sourceLabel("B", passage.right.location))
                }.font(.caption).foregroundStyle(.secondary)
            }.width(min: 80, ideal: 105)
        }.tableStyle(.inset(alternatesRowBackgrounds: true))
    }
    private func sourceLabel(_ side: String, _ source: Location) -> String {
        if let pdf = source.pdf { return side + " pág. \(pdf.pageIndex + 1)" }
        return side + " palabras \((source.tokenStart ?? 0) + 1)…\((source.tokenStart ?? 0) + (source.tokenCount ?? 0))"
    }
}

struct PassagePreview: View {
    let workspace: Workspace
    let passage: MatchedPassage
    @Binding var side: String
    private var document: DocumentSnapshot? { side == "A" ? workspace.leftDocument : workspace.rightDocument }
    private var value: PassageSide { side == "A" ? passage.left : passage.right }
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(value.location.pdf == nil ? "Texto de origen" : "Página original").font(.headline)
                Spacer(minLength: 8)
                if let document {
                    Button { workspace.sourceSelection = SourceSelection(document: document, location: value.location) } label: { Image(systemName: "arrow.up.right.square") }
                        .buttonStyle(.borderless).help("Abrir origen " + side).accessibilityLabel("Abrir origen " + side)
                }
                Picker("Origen mostrado", selection: $side) { Text("A").tag("A"); Text("B").tag("B") }
                    .pickerStyle(.segmented).labelsHidden().frame(width: 72)
            }
            if let document {
                Text(document.name).font(.caption).foregroundStyle(.secondary).lineLimit(2).help(document.name)
                if let source = value.location.pdf {
                    PDFPagePreview(document: document, source: source, expected: value.text)
                        .frame(maxHeight: .infinity)
                } else {
                    ScrollView { PagedEvidenceText(value: value.text).frame(maxWidth: .infinity, alignment: .leading) }
                    ReviewNotice(text: "Texto extraído de Word. No representa su diseño ni su paginación.")
                }
            }
        }.padding(14).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
