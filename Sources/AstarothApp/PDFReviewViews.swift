import SwiftUI
import PDFKit
import AstarothCore
import AstarothAnalysis

struct PDFPagePreview:View {
    let document:DocumentSnapshot
    let source:PDFTextSource
    let expected:String?
    @State private var zoom=1.0
    var body:some View {
        VStack(alignment:.leading,spacing:6) {
            HStack {
                Text("Página \(source.pageIndex+1)").font(.caption)
                HelpButton(topic:.pdf)
                Spacer()
                Button {zoom=max(1,zoom-0.5)} label:{Image(systemName:"minus.magnifyingglass")}.accessibilityLabel("Reducir PDF").help("Reducir PDF").disabled(zoom<=1)
                Button {zoom=min(4,zoom+0.5)} label:{Image(systemName:"plus.magnifyingglass")}.accessibilityLabel("Ampliar PDF").help("Ampliar PDF").disabled(zoom>=4)
            }
            NativePDFPage(document:document,source:source,expected:expected,zoom:zoom)
        }
    }
}

/// PDFKit owns rendering and selection; SwiftUI owns the acquired document and passage.
struct NativePDFPage:NSViewRepresentable {
    let document:DocumentSnapshot
    let source:PDFTextSource
    let expected:String?
    let zoom:Double
    func makeNSView(context:Context)->PDFPageHost {PDFPageHost()}
    func updateNSView(_ view:PDFPageHost,context:Context) {view.show(document,source:source,expected:expected,zoom:zoom)}
    static func dismantleNSView(_ view:PDFPageHost,coordinator:()) {view.clear()}
}
final class PassivePDFDelegate:NSObject,PDFViewDelegate {
    @objc(PDFViewWillClickOnLink:withURL:) func pdfViewWillClick(onLink sender:PDFView,with url:URL) {}
    func pdfViewPerformPrint(_ sender:PDFView) {}
}
final class PassivePDFView:PDFView {
    override func perform(_ action:PDFAction) { /* Acquired documents never launch actions or URLs. */ }
    override func menu(for event:NSEvent)->NSMenu? {nil}
    override func mouseDown(with event:NSEvent) {
        let area=areaOfInterest(for:convert(event.locationInWindow,from:nil))
        guard !area.contains(.linkArea),!area.contains(.annotationArea) else {return}
        super.mouseDown(with:event)
    }
}
final class PDFPageHost:NSView {
    private let pdf=PassivePDFView()
    private let passiveDelegate=PassivePDFDelegate()
    private let problem=NSTextField(wrappingLabelWithString:"")
    private var original:PDFDocument?
    private var sourceHash:String?
    private var displayed:PDFTextSource?
    private var expected:String?
    init() {
        super.init(frame:.zero)
        pdf.delegate=passiveDelegate
        pdf.displayMode = .singlePage;pdf.autoScales=true;pdf.displaysPageBreaks=false
        pdf.backgroundColor = .textBackgroundColor
        for child in [pdf,problem] {child.translatesAutoresizingMaskIntoConstraints=false;addSubview(child)}
        NSLayoutConstraint.activate([pdf.leadingAnchor.constraint(equalTo:leadingAnchor),pdf.trailingAnchor.constraint(equalTo:trailingAnchor),pdf.topAnchor.constraint(equalTo:topAnchor),pdf.bottomAnchor.constraint(equalTo:bottomAnchor),problem.leadingAnchor.constraint(equalTo:leadingAnchor,constant:16),problem.trailingAnchor.constraint(equalTo:trailingAnchor,constant:-16),problem.centerYAnchor.constraint(equalTo:centerYAnchor)])
        problem.isHidden=true
    }
    required init?(coder:NSCoder) {nil}
    func clear() {pdf.document=nil;original=nil;sourceHash=nil;displayed=nil;expected=nil}
    private func scale(_ zoom:Double) {
        pdf.autoScales=zoom==1
        if zoom != 1 {pdf.scaleFactor=max(0.1,pdf.scaleFactorForSizeToFit)*zoom}
    }
    func show(_ snapshot:DocumentSnapshot,source:PDFTextSource,expected:String?,zoom:Double) {
        if sourceHash==snapshot.sha256,displayed==source,self.expected==expected {scale(zoom);return}
        if sourceHash != snapshot.sha256 {original=PDFDocument(data:snapshot.bytes);sourceHash=snapshot.sha256}
        displayed=source;self.expected=expected;pdf.highlightedSelections=nil;pdf.document=nil
        guard let original,!original.isEncrypted,source.pageIndex>=0,source.pageIndex<original.pageCount,
              let page=original.page(at:source.pageIndex),let copied=page.copy() as? PDFPage,
              let extracted=snapshot.parsed.segments.first(where:{$0.source.pdf?.pageIndex==source.pageIndex})?.text,
              (copied.string ?? "")==extracted else {fail("La página no coincide con el texto adquirido. Vuelve a importar una copia estable.");return}
        let text=extracted as NSString
        guard source.start>=0,source.count>=0,source.start<=text.length,source.count<=text.length-source.start else {fail("El rango de texto no se puede verificar.");return}
        let range=NSRange(location:source.start,length:source.count)
        if let expected,text.substring(with:range) != expected {fail("El resaltado no coincide con el pasaje. Consulta el texto extraído y vuelve a comparar.");return}
        let single=PDFDocument();single.insert(copied,at:0);pdf.document=single
        if source.count>0 {
            guard let selection=copied.selection(for:range),selection.string==text.substring(with:range) else {fail("PDFKit no pudo representar el resaltado exacto. Consulta el texto extraído.");return}
            selection.color=NSColor.systemYellow.withAlphaComponent(0.45)
            pdf.highlightedSelections=[selection];pdf.go(to:selection)
        }
        pdf.setAccessibilityLabel("Página \(source.pageIndex+1) de \(original.pageCount) · \(snapshot.name)")
        problem.isHidden=true;pdf.isHidden=false;scale(zoom)
    }
    private func fail(_ text:String) {pdf.isHidden=true;problem.stringValue=text;problem.isHidden=false}
}
struct SourceView:View {
    let selection:SourceSelection
    var body:some View {
        if selection.document.parsed.pdf != nil {PDFSourceInspector(selection:selection)}
        else {XMLSourceView(selection:selection)}
    }
}
struct PDFSourceInspector:View {
    let selection:SourceSelection
    @Environment(\.dismiss) private var dismiss
    @State private var source:PDFTextSource?
    @State private var problem:String?
    var body:some View {
        VStack(alignment:.leading,spacing:14) {
            HStack {Text("Origen PDF").font(.title2).fontWeight(.semibold);HelpButton(topic:.pdf);Spacer();Button("Cerrar") {dismiss()}.keyboardShortcut(.cancelAction)}
            Text(selection.document.name).font(.headline)
            Text("SHA-256 "+selection.document.sha256).font(.system(.caption,design:.monospaced)).textSelection(.enabled)
            if let source {
                Text("Página \(source.pageIndex+1) · texto seleccionado en amarillo").font(.callout)
                PDFPagePreview(document:selection.document,source:source,expected:nil)
            } else if let problem {ContentUnavailableView("Fuente sin selección de página",systemImage:"doc.text",description:Text(problem))}
            else if selection.location.pdf != nil {ProgressView("Verificando texto de la página…")}
            else {ScrollView {PagedEvidenceText(value:selection.document.parsed.properties.filter {$0.source==selection.location}.map { $0.key+": "+($0.original ?? "—") }.joined(separator:"\n"))}}
            Text("Copia adquirida sin modificar. Enlaces, acciones y edición deshabilitados. El texto seleccionable puede seguir un orden distinto del diseño visual.").font(.caption)
        }.padding(24).frame(minWidth:650,idealWidth:850,minHeight:560,idealHeight:720)
            .task(id:selection.id) {
                source=nil;problem=nil
                guard selection.location.pdf != nil else {return}
                do {let value=try await PDFTextLocator.locate(selection.document,at:selection.location);try Task.checkCancellation();source=value}
                catch is CancellationError {} catch {problem=error.localizedDescription}
            }
    }
}
