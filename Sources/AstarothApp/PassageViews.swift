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
    @State private var hideReference = false
    @State private var showDifferences = false
    private var report: PassageReport? { workspace.passages }
    private var visible: [MatchedPassage] { (report?.passages ?? []).filter { !hideReference || !$0.allGramsInReference } }
    private var selected: MatchedPassage? { visible.first { $0.id == workspace.selectedPassageID } ?? visible.first }
    var body: some View {
        VStack(alignment:.leading,spacing:0) {
            TextCoverageView(workspace:workspace,compact:true).padding(.horizontal,20).padding(.vertical,6)
            HStack {
                Toggle("Ocultar pasajes con todos sus grupos en referencia",isOn:$hideReference).disabled(workspace.reference == nil)
                Spacer()
                Toggle(workspace.leftDocument?.parsed.pdf != nil || workspace.rightDocument?.parsed.pdf != nil ? "Fichas de texto":"Diferencias de párrafo",isOn:$showDifferences).toggleStyle(.button)
            }.padding(.horizontal,20).padding(.vertical,10)
            if showDifferences { FragmentComparison(workspace:workspace,dimension:.text) }
            else if let report {
                if report.partial { Label("Vista de pasajes parcial: consulta la cobertura de documentos, referencia y los límites de búsqueda.",systemImage:"info.circle").font(.callout).padding(.horizontal,20).padding(.bottom,8) }
                if visible.isEmpty { ContentUnavailableView("Sin pasajes visibles",systemImage:"text.alignleft",description:Text(hideReference ? "Desactiva el filtro para revisar los pasajes de referencia." : "No se localizaron grupos consecutivos de al menos tres palabras. Consulta cobertura y diferencias.")) }
                else {
                    HSplitView {
                        List(visible,selection:$workspace.selectedPassageID) { passage in
                            VStack(alignment:.leading,spacing:5) {
                                Text("\(passage.words) palabras consecutivas").fontWeight(.medium)
                                Text(String(passage.left.text.prefix(100))).lineLimit(3)
                                if passage.allGramsInReference { Label("Todos sus grupos aparecen en referencia",systemImage:"doc.text").font(.caption).foregroundStyle(.primary) }
                                else if passage.referenceGrams > 0 { Text("Incluye tramos de referencia").font(.caption).foregroundStyle(.primary) }
                            }.padding(.vertical,5).tag(passage.id)
                        }.frame(minWidth:180,idealWidth:220,maxWidth:270)
                        if let selected { PassageDetail(workspace:workspace,passage:selected,visible:visible).id(selected.id) }
                    }
                }
                VStack(alignment:.leading,spacing:6) {
                    Text("\(visible.count) de \(report.passages.count) pasajes mostrados.")
                    DisclosureGroup("Ver cobertura y límites") { Text(report.coverage) }
                }.font(.caption).foregroundStyle(.primary).padding(12)
            } else {
                ContentUnavailableView("Actualiza la comparación",systemImage:"text.magnifyingglass",description:Text("Calcula el par para obtener pasajes completos."))
            }
        }
    }
}
struct PassageDetail: View {
    let workspace: Workspace
    let passage: MatchedPassage
    let visible: [MatchedPassage]
    @State private var textPage=0
    private var textPages: Int { max(1,(max(passage.left.text.count,passage.right.text.count)+11999)/12000) }
    private var index: Int { visible.firstIndex { $0.id == passage.id } ?? 0 }
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(alignment:.leading,spacing:18) {
                    HStack {
                        Text("Pasaje \(index+1) de \(visible.count)").font(.headline)
                        HelpButton(topic:.text)
                        Spacer()
                        Button("Anterior") { workspace.selectedPassageID=visible[index-1].id }.disabled(index == 0)
                        Button("Siguiente") { workspace.selectedPassageID=visible[index+1].id }.disabled(index+1 == visible.count)
                    }
                    Text("\(passage.words) palabras consecutivas en ambos documentos. Coincidencia normalizada; puntuación original conservada.").font(.callout).foregroundStyle(.primary)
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
                    if let context=workspace.makeReviewContext(passage.id,title:"Pasaje de \(passage.words) palabras · " + String(passage.left.text.prefix(100))) { AnnotationEditor(workspace:workspace,context:context) }
                }.padding(20)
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
            if let document,let pdf=value.location.pdf {PDFPagePreview(document:document,source:pdf,expected:value.text).frame(height:400)}
            Text(attributed(value.runs)).textSelection(.enabled).frame(maxWidth:.infinity,alignment:.leading)
            if value.text.count > 12000 { Text("Usa Más texto para leer el pasaje completo en páginas de 12 000 caracteres.").font(.caption).foregroundStyle(.primary) }
            Text("Palabras \((value.location.tokenStart ?? 0)+1)…\((value.location.tokenStart ?? 0)+(value.location.tokenCount ?? 0)) · " + value.location.part).font(.caption).foregroundStyle(.primary)
            if let document { Button("Abrir origen " + side) { workspace.sourceSelection=SourceSelection(document:document,location:value.location) }.buttonStyle(.link) }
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
