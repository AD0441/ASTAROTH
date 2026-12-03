import Foundation
import PDFKit
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothParsers
import AstarothReports
import AstarothStorage

struct ReviewPDFTests {
    private func project() throws -> Project {
        var p=Project(name:"Revisión sintética · español")
        p.documents=try [snapshot("visual-base"),snapshot("visual-cropped")]
        let a=p.documents[0],b=p.documents[1]
        var pair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        pair.visual=try VisualComparisonEngine.run(VisualIndexBuilder.run(a),VisualIndexBuilder.run(b));p.activePair=pair
        return p
    }
    @Test func retainsCompleteMultipagePassagesHashesAndLatestManualNote() throws {
        var p=try project();let a=p.documents[0],b=p.documents[1]
        let text=(0..<1800).map { "palabra\($0)" }.joined(separator:" ")+" ÚLTIMO_FRAGMENTO_ÁÉÑ"
        let side=PassageSide(location:Location("word/document.xml","/p[1]"),runs:[PassageTextRun(text,inReference:false)])
        p.activePair?.passages=PassageReport(passages:[MatchedPassage(left:side,right:side,words:1801,referenceGrams:0,referenceLocations:[],leftHash:a.sha256,rightHash:b.sha256,referenceHash:nil)],partial:true,candidatePairs:1)
        let c=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:nil,targetID:"control",title:"Nota sintética")
        let first=ReviewEvent(context:c,previousID:nil,status:.pending,note:"NOTA_ANTERIOR",bookmarked:false,author:"Revisor")
        p.reviewEvents=[first,ReviewEvent(context:c,previousID:first.id,status:.contrast,note:"NOTA_ACTUAL ñ á é",bookmarked:true,author:"Revisor")]
        let pdf=try #require(PDFDocument(data:ReviewPDF.data(p,generatedAt:Date(timeIntervalSince1970:0))))
        #expect(pdf.pageCount>3)
        let extracted=try #require(pdf.string).split(whereSeparator:{$0.isWhitespace}).joined(separator:" ")
        for token in ["palabra0","palabra700","palabra1799","ÚLTIMO_FRAGMENTO_ÁÉÑ"] {
            #expect(extracted.components(separatedBy:token).count == 3)
        }
        #expect(extracted.contains("NOTA_ACTUAL ñ á é") && !extracted.contains("NOTA_ANTERIOR"))
        #expect(extracted.contains(a.sha256) && extracted.contains(b.sha256))
        #expect(extracted.contains("parcial") && extracted.contains("visual-dct-1"))
        #expect(extracted.contains("word/document.xml"))
    }
    @Test func refusesPageAndTextBudgetsInsteadOfReturningPartialPDF() throws {
        var p=try project()
        #expect(throws:(any Error).self) { try ReviewPDF.data(p,pageLimit:1) }
        #expect(throws:(any Error).self) { try ReviewPDF.data(p,pageLimit:0) }
        p.name=String(repeating:"a",count:16*1024*1024+1)
        #expect(throws:(any Error).self) { try ReviewPDF.data(p) }
    }
    @Test func annotatingRetiredDocumentsStillExportsHistoricalContext() throws {
        var p=try project();let a=p.documents[0],b=p.documents[1]
        let c=ReviewContext(leftID:a.id,rightID:b.id,leftHash:a.sha256,rightHash:b.sha256,referenceHash:nil,targetID:"old",title:"Registro conservado")
        p.reviewEvents=[ReviewEvent(context:c,previousID:nil,status:.reviewed,note:"NOTA_HISTÓRICA",bookmarked:false,author:"Revisor")]
        p.documents=[];p.activePair=nil
        let pdf=try #require(PDFDocument(data:ReviewPDF.data(p)))
        #expect(pdf.string?.contains("Contexto histórico") == true)
        #expect(pdf.string?.contains("NOTA_HISTÓRICA") == true)
        #expect(pdf.string?.contains(a.sha256) == true)
    }
    @Test func legacyVersionOneExportsReconstructedPassages() throws {
        let url=try #require(Bundle.module.url(forResource:"legacy-project-v1",withExtension:"json",subdirectory:"Fixtures"))
        let p=try ProjectStore.decoded(Data(contentsOf:url))
        let fragments=try PassageEngine.run(p.documents[0],p.documents[1],reference:p.documents.first { $0.role == .reference })
        #expect(!fragments.passages.isEmpty)
        let pdf=try #require(PDFDocument(data:ReviewPDF.data(p)))
        let text=try #require(pdf.string)
        #expect(text.contains("Pasajes consecutivos A/B"))
        for passage in fragments.passages { #expect(text.contains(passage.id)) }
        #expect(text.contains("Revisión visual pendiente"))
    }
    @Test func duplicateFilenamesRemainDistinguishableInMatrixPDF() throws {
        var p=try project();p.activePair=nil
        var third=try snapshot("visual-different");third.name="Trabajo.docx"
        p.documents[0].name="Trabajo.docx";p.documents[1].name="Trabajo.docx";p.documents.append(third)
        p.corpus=try CorpusEngine.run(p.documents)
        let pdf=try #require(PDFDocument(data:ReviewPDF.data(p)))
        let text=try #require(pdf.string)
        for (index,document) in p.documents.enumerated() {
            #expect(text.components(separatedBy:"[D\(index+1)]").count>=4)
            #expect(text.contains(document.id.uuidString))
        }
    }
    @Test func failedOrCancelledExportPreservesDestination() async throws {
        let url=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString+".pdf")
        let original=Data("previous complete report".utf8);try original.write(to:url)
        defer { try? FileManager.default.removeItem(at:url) }
        do { try await ReportExporter.write(Project(),to:url,format:"pdf");Issue.record("Debe rechazar proyecto vacío") } catch {}
        #expect(try Data(contentsOf:url)==original)
        let p=try project()
        let task=Task { withUnsafeCurrentTask { $0?.cancel() };try await ReportExporter.write(p,to:url,format:"pdf") }
        do { try await task.value;Issue.record("Debe cancelar") } catch is CancellationError {}
        #expect(try Data(contentsOf:url)==original)
    }
}
