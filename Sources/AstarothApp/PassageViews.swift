import SwiftUI
import AstarothCore
import AstarothAnalysis

struct PairSelectors: View {
    @Bindable var workspace: Workspace
    var body: some View {
        HStack {
            Picker("Documento A", selection: Binding(get: { workspace.leftDocument?.id }, set: { workspace.choosePair(left:$0,right:workspace.rightDocument?.id) })) {
                ForEach(workspace.subjects) { Text($0.name).tag(Optional($0.id)) }
            }
            Picker("Documento B", selection: Binding(get: { workspace.rightDocument?.id }, set: { workspace.choosePair(left:workspace.leftDocument?.id,right:$0) })) {
                ForEach(workspace.subjects.filter { $0.id != workspace.leftDocument?.id && workspace.leftDocument?.canCompare(to:$0) == true }) { Text($0.name).tag(Optional($0.id)) }
            }
        }.disabled(workspace.busy != nil)
    }
}
struct PassageComparisonView: View {
    @Bindable var workspace: Workspace
    @Binding var hideReference: Bool
    @Binding var mode: String
    @Binding var previewSide: String
    var includePreview = true
    private var report: PassageReport? { workspace.passages }
    private var visible: [MatchedPassage] { (report?.passages ?? []).filter { !hideReference || !$0.allGramsInReference } }
    private var selected: MatchedPassage? { visible.first { $0.id == workspace.selectedPassageID } ?? visible.first }
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ViewThatFits(in: .horizontal) {
                HStack { modes; Spacer(); referenceFilter }
                VStack(alignment: .leading, spacing: 8) { modes; referenceFilter }
            }
            if mode == "Fichas" { FragmentComparison(workspace: workspace, dimension: .text) }
            else if let report {
                if report.partial { ReviewNotice(text: "Pasajes parciales: revisa la cobertura de documentos, referencia y límites de búsqueda.") }
                if visible.isEmpty {
                    ContentUnavailableView("Sin pasajes visibles", systemImage: "text.alignleft", description: Text(hideReference ? "Desactiva el filtro de referencia para revisar los pasajes." : "No se localizaron grupos consecutivos de al menos tres palabras. Consulta la cobertura."))
                } else if mode == "Vista A/B", let selected {
                    PassageDetail(workspace: workspace, passage: selected, visible: visible).id(selected.id).reviewPanel()
                } else {
                    PassageBrowser(workspace: workspace, passages: visible, previewSide: $previewSide, includePreview: includePreview)
                }
                DisclosureGroup("\(visible.count) de \(report.passages.count) pasajes · cobertura y límites") {
                    VStack(alignment: .leading, spacing: 10) {
                        Text(report.coverage)
                        TextCoverageView(workspace: workspace, compact: false)
                    }
                }.font(.caption)
            } else {
                ContentUnavailableView("Actualiza la comparación", systemImage: "text.magnifyingglass", description: Text("Calcula el par para obtener pasajes completos."))
            }
        }
    }
    private var modes: some View {
        Picker("Lectura", selection: $mode) {
            Text("Pasajes (\(visible.count))").tag("Coincidencias")
            Text("Vista A/B").tag("Vista A/B")
            Text("Fichas de texto").tag("Fichas")
        }.pickerStyle(.menu).labelsHidden().frame(width: 160)
    }
    private var referenceFilter: some View {
        Toggle("Ocultar grupos de referencia", isOn: $hideReference).font(.caption)
            .disabled(workspace.reference == nil)
            .help("Oculta pasajes cuyos grupos completos ya aparecen en la referencia común.")
    }
}
struct PassageDetail: View {
    let workspace: Workspace
    let passage: MatchedPassage
    let visible: [MatchedPassage]
    var showPDFPages = true
    @State private var textPage=0
    private var textPages: Int { max(1,(max(passage.left.text.count,passage.right.text.count)+11999)/12000) }
    private var index: Int { visible.firstIndex { $0.id == passage.id } ?? 0 }
    var body: some View {
        GeometryReader { geometry in
            ScrollViewReader { reader in
            ScrollView {
                VStack(alignment:.leading,spacing:12) {
                    HStack {
                        Text("Fragmento \(index+1) de \(visible.count)").font(.headline)
                        HelpButton(topic:.text)
                        Spacer()
                        Button("Anterior") { if workspace.commitReviewDraft() { workspace.selectedPassageID=visible[index-1].id; workspace.reviewDraft=nil } }.disabled(index == 0)
                        Button("Siguiente") { if workspace.commitReviewDraft() { workspace.selectedPassageID=visible[index+1].id; workspace.reviewDraft=nil } }.disabled(index+1 == visible.count)
                    }
                    HStack(spacing: 12) {
                        if let document = workspace.leftDocument {
                            Button("Abrir origen A") { workspace.sourceSelection = SourceSelection(document: document, location: passage.left.location) }.buttonStyle(.link)
                        }
                        if let document = workspace.rightDocument {
                            Button("Abrir origen B") { workspace.sourceSelection = SourceSelection(document: document, location: passage.right.location) }.buttonStyle(.link)
                        }
                        Spacer(minLength: 0)
                        Button("Anotar en cuaderno") { reader.scrollTo("annotation", anchor: .top) }
                    }.font(.caption)
                    if textPages > 1 {
                        HStack {
                            Button("Texto anterior") { textPage -= 1 }.disabled(textPage == 0)
                            Text("Texto: página \(textPage+1) de \(textPages)").font(.caption)
                            Button("Más texto") { textPage += 1 }.disabled(textPage+1 == textPages)
                        }
                    }
                    if geometry.size.width >= 620 {
                        HStack(alignment:.top,spacing:20) { column("A",workspace.leftDocument,passage.left); Divider(); column("B",workspace.rightDocument,passage.right) }
                    } else {
                        column("A",workspace.leftDocument,passage.left); Divider(); column("B",workspace.rightDocument,passage.right)
                    }
                    Text("\(passage.words) palabras consecutivas en ambos documentos. Coincidencia normalizada; puntuación original conservada.").font(.callout).foregroundStyle(.primary)
                    if let reference=workspace.reference, passage.referenceGrams > 0 {
                        Divider()
                        HStack { Label("Coincidencias de grupos con la referencia",systemImage:"doc.text").font(.headline); HelpButton(topic:.reference) }
                        Text("El texto subrayado pertenece a grupos de tres palabras presentes en la referencia: \(passage.referenceGrams) de \(passage.words-2) grupos del pasaje. No implica que todo el pasaje provenga de allí.").font(.callout).foregroundStyle(.primary)
                        if let first=passage.referenceLocations.first { referenceLink(reference,first) }
                        if passage.referenceLocations.count > 1 {
                            DisclosureGroup("Otras ubicaciones de ejemplo (\(passage.referenceLocations.count-1))") {
                                ForEach(Array(passage.referenceLocations.dropFirst()),id:\.self) { referenceLink(reference,$0) }
                            }
                        }
                    }
                    Divider()
                    if let context=workspace.makeReviewContext(passage.id,title:"Pasaje de \(passage.words) palabras · " + String(passage.left.text.prefix(100))) { AnnotationEditor(workspace:workspace,context:context).id("annotation") }
                }.padding(14)
            }
            }
        }
    }
    private func referenceLink(_ reference:DocumentSnapshot,_ location:Location) -> some View {
        Button("Revisar referencia · " + reference.name + " · palabras \((location.tokenStart ?? 0)+1)…\((location.tokenStart ?? 0)+(location.tokenCount ?? 3))") {
            workspace.sourceSelection=SourceSelection(document:reference,location:location)
        }.buttonStyle(.link)
    }
    private func column(_ side:String,_ document:DocumentSnapshot?,_ value:PassageSide) -> some View {
        VStack(alignment:.leading,spacing:10) {
            Text(side + " · " + (document?.name ?? "Documento")).font(.headline)
            if showPDFPages, let document,let pdf=value.location.pdf {PDFPagePreview(document:document,source:pdf,expected:value.text).frame(height:400)}
            Text(attributed(value.runs)).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading)
            if value.text.count > 12000 { Text("Usa Más texto para leer el pasaje completo en páginas de 12 000 caracteres.").font(.caption).foregroundStyle(.primary) }
            Text("Palabras \((value.location.tokenStart ?? 0)+1)…\((value.location.tokenStart ?? 0)+(value.location.tokenCount ?? 0)) · " + value.location.part).font(.caption).foregroundStyle(.primary)
        }.frame(maxWidth:.infinity,alignment:.leading)
    }
    private func attributed(_ runs:[PassageTextRun]) -> AttributedString {
        var result=AttributedString(), remaining=12000, skip=textPage*12000
        for run in runs where remaining > 0 {
            if skip >= run.text.count { skip -= run.text.count; continue }
            let text=String(run.text.dropFirst(skip).prefix(remaining)); skip=0; remaining -= text.count
            var value=AttributedString(text)
            if run.inReference { value.foregroundColor = .primary; value.underlineStyle = .single }
            result.append(value)
        }
        return result
    }
}
