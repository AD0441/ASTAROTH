import AppKit
import PDFKit
import Foundation
@testable import AstarothApp
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage

@main struct NativeAcceptance {
 @MainActor static func main() async throws {
  _ = NSApplication.shared
  let path=URL(fileURLWithPath:"/private/tmp/astaroth-v07-examples/Revision-07-Word-PDF.astaroth")
  let project=try await ProjectStore.open(path)
  let pair=project.activePair!,a=project.documents.first {$0.id==pair.leftID}!,b=project.documents.first {$0.id==pair.rightID}!
  let passage=pair.passages.passages.first!,source=passage.right.location.pdf!
  let host=PDFPageHost()
  let window=NSWindow(contentRect:NSRect(x:0,y:0,width:700,height:800),styleMask:[.titled],backing:.buffered,defer:false)
  window.isReleasedWhenClosed=false;window.contentView=host;window.layoutIfNeeded();host.layoutSubtreeIfNeeded()
  host.show(b,source:source,expected:passage.right.text,zoom:1)
  let pdf=host.subviews.compactMap {$0 as? PDFView}.first!
  precondition(!pdf.isHidden && pdf.document?.pageCount==1 && pdf.highlightedSelections?.count==1)
  precondition(pdf.highlightedSelections?.first?.string==passage.right.text)
  let delegate=pdf.delegate as! PassivePDFDelegate
  precondition(pdf.delegate !== pdf)
  precondition(delegate.responds(to:NSSelectorFromString("PDFViewWillClickOnLink:withURL:")))
  let page=pdf.document!.page(at:0)!
  let bounds=page.characterBounds(at:source.start).insetBy(dx:-3,dy:-3)
  let link=PDFAnnotation(bounds:bounds,forType:.link,withProperties:nil)
  link.url=URL(fileURLWithPath:"/private/tmp/astaroth-v07-inert-link.pdf")
  page.addAnnotation(link)
  let point=pdf.convert(CGPoint(x:bounds.midX,y:bounds.midY),from:page)
  precondition(pdf.areaOfInterest(for:point).contains(.linkArea))
  let passive=pdf as! PassivePDFView
  delegate.pdfViewWillClick(onLink:passive,with:link.url!)
  passive.perform(PDFActionURL(url:link.url!))
  page.removeAnnotation(link)
  let firstScale=pdf.scaleFactor
  host.show(b,source:source,expected:passage.right.text,zoom:2)
  precondition(pdf.scaleFactor>firstScale)
  host.show(b,source:source,expected:"Texto deliberadamente incorrecto",zoom:1)
  precondition(pdf.isHidden && host.subviews.compactMap {$0 as? NSTextField}.contains {!$0.isHidden && $0.stringValue.contains("resaltado")})
  host.clear();precondition(pdf.document==nil)
  let workspace=Workspace();workspace.project=project
  workspace.choosePair(left:a.id,right:b.id)
  let deadline=ContinuousClock.now.advanced(by:.seconds(30))
  while workspace.busy != nil {guard ContinuousClock.now<deadline else {throw AstarothError.limit("arnés Workspace")};try await Task.sleep(for:.milliseconds(10))}
  precondition(workspace.comparison != nil && workspace.leftDocument?.format=="DOCX" && workspace.rightDocument?.format=="PDF")
  precondition(workspace.passages?.partial==true && workspace.compatibleReviewReference)
  workspace.selectReviewMetric(.text);precondition(workspace.reviewFormat=="Texto")
  workspace.dirty=false;let canClose=await workspace.approveClosing();precondition(canClose)
  let imported=Workspace(),applicationDelegate=AstarothApplicationDelegate()
  applicationDelegate.workspace=imported
  let folder=URL(fileURLWithPath:"/Users/sebastian/Desktop/CODEX/Aplicaciones_mias/ASTAROTH/Tests/AstarothTests/Fixtures")
  applicationDelegate.application(NSApp,open:[folder.appendingPathComponent("pdf-base.pdf"),folder.appendingPathComponent("pdf-copy.pdf")])
  while imported.busy != nil {try await Task.sleep(for:.milliseconds(10))}
  precondition(imported.subjects.count==2 && imported.subjects.allSatisfy {$0.format=="PDF"})
  print("PASS: actual application delegate accepts a batch of two PDF files and publishes the acquired schema-4 project.")
  let wordURL=URL(fileURLWithPath:"/private/tmp/astaroth-v07-editors/Control-Word.docx")
  if FileManager.default.fileExists(atPath:wordURL.path) {
   let before=try Data(contentsOf:wordURL)
   let word=try await DocumentImporter.acquire(wordURL,role:.subject)
   precondition(word.parsed.segments.contains {$0.text.contains("Control sintético ASTAROTH 0.7")})
   let result=try ComparisonEngine.run(word,b)
   precondition(result.raw.shared>0)
   let after=try Data(contentsOf:wordURL);precondition(before==after)
   let record:[String:Any]=["editor":"Microsoft Word","version":"16.107","sha256":word.sha256,"rawSharedWithSyntheticPDF":result.raw.shared,"originalBytesUnchanged":true,"scope":"One newly authored synthetic DOCX; PDF generated programmatically, not claimed as Word export; Excel pending automation."]
   try JSONSerialization.data(withJSONObject:record,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:"/private/tmp/astaroth-v07-word-control.json"))
   print("PASS: newly authored Word DOCX acquired; synthetic marker, Word/PDF shared groups and source bytes unchanged.")
  }
  print("PASS: native PDF one-page rendering; exact highlight; zoom; mismatch error; disposal; actual Workspace DOCX/PDF selection, partial reference, shared filter and clean-close guard.")
 }
}
