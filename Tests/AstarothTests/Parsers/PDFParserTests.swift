import Foundation
import CoreGraphics
import CoreText
import PDFKit
import Testing
import AstarothCore
import AstarothParsers
import AstarothAnalysis
import AstarothStorage
import AstarothReports

func syntheticPDF(_ pages:[String], encrypted:Bool=false) throws -> Data {
    let output=NSMutableData()
    let consumer=try #require(CGDataConsumer(data:output))
    var box=CGRect(x:0,y:0,width:595,height:842)
    let info:[CFString:Any]=encrypted ? [kCGPDFContextUserPassword:"control",kCGPDFContextOwnerPassword:"owner"]:[:]
    let context=try #require(CGContext(consumer:consumer,mediaBox:&box,info as CFDictionary))
    let font=CTFontCreateWithName("Helvetica" as CFString,13,nil)
    for text in pages {
        context.beginPDFPage(nil)
        for (index,line) in text.components(separatedBy:"\n").enumerated() {
            context.textPosition=CGPoint(x:45,y:780-index*22)
            let attributed=NSAttributedString(string:line,attributes:[NSAttributedString.Key(kCTFontAttributeName as String):font])
            CTLineDraw(CTLineCreateWithAttributedString(attributed),context)
        }
        context.endPDFPage()
    }
    context.closePDF();return output as Data
}
func pdfSnapshot(_ text:[String], role:DocumentRole = .subject) throws -> DocumentSnapshot {
    let bytes=try syntheticPDF(text)
    return DocumentSnapshot(name:"Control sintético.pdf",role:role,bytes:bytes,acquiredAt:Date(timeIntervalSince1970:0),fileModifiedAt:nil,parsed:try DocumentParser.parse(bytes))
}
@Suite struct PDFParserTests {
    @Test func pageSourcesAndUnicode() throws {
        let value=try pdfSnapshot(["Árbol corazón análisis\nsegunda línea de prueba","otra página verificable",""])
        #expect(value.format=="PDF")
        #expect(value.parsed.pdf?.pages.count==3)
        #expect(value.parsed.pdf?.pages[2].state == .unreadable)
        #expect(value.parsed.issues.count==1)
        #expect(value.parsed.segments[0].text.contains("Árbol corazón análisis"))
        #expect(value.parsed.segments[1].source.pdf?.pageIndex==1)
        #expect(value.parsed.segments[0].source.pdf?.count==value.parsed.segments[0].text.utf16.count)
        #expect(value.parsed.resources.isEmpty && value.parsed.structure.isEmpty)
    }
    @Test func encryptedCorruptAndBudgets() throws {
        let bytes=try syntheticPDF(["Control artificial"])
        #expect(throws:AstarothError.self) {try PDFParser.parse(Data("%PDF-invalid".utf8))}
        #expect(throws:AstarothError.self) {try PDFParser.parse(syntheticPDF(["Confidencial sintético"],encrypted:true))}
        var limits=Limits();limits.archiveBytes=1
        #expect(throws:AstarothError.self) {try PDFParser.parse(bytes,limits:limits)}
        limits=Limits();limits.seconds=0
        #expect(throws:AstarothError.self) {try PDFParser.parse(bytes,limits:limits)}
        #expect(throws:AstarothError.self) {try PDFParser.parse(syntheticPDF(Array(repeating:"x",count:301)))}
    }
    @Test func cancellation() async throws {
        let data=try syntheticPDF(["Control artificial"])
        let task=Task {try Task.checkCancellation();return try PDFParser.parse(data)}
        task.cancel()
        await #expect(throws:CancellationError.self) {try await task.value}
    }
    @Test func crossFormatRangesAndReference() throws {
        var word=try snapshot("control-base")
        word.parsed.segments=[Segment("antes árbol corazón análisis después",.current,Location("word/document.xml","p1"))]
        let pdf=try pdfSnapshot(["otro texto independiente","árbol corazón análisis y árbol corazón análisis"])
        #expect(word.canCompare(to:pdf))
        let comparison=try ComparisonEngine.run(word,pdf)
        #expect(comparison.raw.shared>0)
        #expect(!comparison.findings.contains {$0.dimension=="Estructura"})
        let report=try PassageEngine.run(word,pdf)
        #expect(!report.passages.isEmpty)
        let page=try #require(pdf.parsed.segments.last?.text) as NSString
        let starts=try report.passages.map {passage in
            let range=try #require(passage.right.location.pdf)
            #expect(range.pageIndex==1)
            #expect(page.substring(with:NSRange(location:range.start,length:range.count))==passage.right.text)
            return range.start
        }
        #expect(Set(starts).count==2)
        let ref=try pdfSnapshot(["árbol corazón análisis"],role:.reference)
        let adjusted=try ComparisonEngine.run(word,pdf,reference:ref)
        #expect(adjusted.adjusted?.shared==0)
        #expect(try TextCoverageEngine.run(word,pdf,reference:ref)?.right.referenceWords==6)
        #expect(try CorpusEngine.run([word,pdf],reference:ref).pairs.first?.raw==adjusted.raw)
    }
    @Test func pageBoundaryAndPartial() throws {
        let a=try pdfSnapshot(["uno dos","tres cuatro",""]),b=try pdfSnapshot(["uno dos tres cuatro"])
        #expect(try ComparisonEngine.run(a,b).raw.shared==0)
        #expect(try PassageEngine.run(a,b).partial)
        #expect(try TextCoverageEngine.run(a,b)?.left.score==nil)
    }
    @Test func persistenceExportsAndTamper() throws {
        let a=try pdfSnapshot(["control artificial con palabras compartidas"]),b=try pdfSnapshot(["control artificial con palabras compartidas y diferentes"])
        var project=Project(name:"PDF sintético");project.documents=[a,b];project.schema=project.storageSchema
        #expect(project.schema==4)
        project.activePair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        project.activePair?.textCoverage=try TextCoverageEngine.run(a,b)
        project.corpus=try CorpusEngine.run([a,b])
        let data=try ProjectStore.encoded(project)
        #expect(try ProjectStore.decoded(data)==project)
        #expect(GlobalReview.build(project).pdf==2)
        var json=try #require(JSONSerialization.jsonObject(with:data) as? [String:Any])
        var pair=try #require(json["activePair"] as? [String:Any]);var passages=try #require(pair["passages"] as? [String:Any]);var values=try #require(passages["passages"] as? [[String:Any]])
        var side=try #require(values[0]["left"] as? [String:Any]);var location=try #require(side["location"] as? [String:Any]);var range=try #require(location["pdf"] as? [String:Any]);range["start"]=999
        location["pdf"]=range;side["location"]=location;values[0]["left"]=side;passages["passages"]=values;pair["passages"]=passages;json["activePair"]=pair
        #expect(throws:AstarothError.integrity) {try ProjectStore.decoded(JSONSerialization.data(withJSONObject:json))}
        project.schema=3
        #expect(throws:AstarothError.schema) {try ProjectStore.encoded(project)}
    }
}
