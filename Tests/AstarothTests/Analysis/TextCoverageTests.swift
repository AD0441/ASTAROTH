import Foundation
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothStorage

struct TextCoverageTests {
    private func document(_ paragraphs:[String]) throws -> DocumentSnapshot {
        var value=try snapshot("a")
        value.parsed.segments=paragraphs.enumerated().map {Segment($0.element,.current,Location("word/document.xml","/p[\($0.offset+1)]"))}
        return value
    }
    @Test func countsPositionsOnceAndKeepsEachSideDenominator() throws {
        let a=try document(["uno dos tres cuatro","distinto final"]),b=try document(["uno dos tres cuatro","otra línea sin grupos comunes"])
        let result=try #require(try TextCoverageEngine.run(a,b))
        #expect(result.left.sharedWords==4 && result.left.words==6 && result.left.wordsInGroups==4)
        #expect(result.right.sharedWords==4 && result.right.words==9)
        #expect(result.left.score==4.0/6.0 && result.right.score==4.0/9.0)
        let repeatDoc=try document(["uno dos tres cuatro uno dos tres"])
        let repeated=try #require(try TextCoverageEngine.run(repeatDoc,b))
        #expect(repeated.left.sharedWords==7 && repeated.right.sharedWords==4)
    }
    @Test func referenceExcludesPositionsFromBothNumeratorAndDenominator() throws {
        let a=try document(["uno dos tres cuatro cinco"]),ref=try document(["uno dos tres"])
        let result=try #require(try TextCoverageEngine.run(a,a,reference:ref))
        #expect(result.left.sharedWords==5 && result.left.referenceWords==3)
        #expect(result.left.sharedOutsideReference==2 && result.left.adjustedDenominator==2)
        #expect(result.left.adjustedScore==1)
        let all=try #require(try TextCoverageEngine.run(a,a,reference:a))
        #expect(all.left.adjustedDenominator==0 && all.left.adjustedScore==nil)
    }
    @Test func templateWordsNeedNotBeSharedWithTheOtherDocument() throws {
        let a=try document(["plantilla comun base extra","uno dos tres"]),b=try document(["uno dos tres"]),ref=try document(["plantilla comun base"])
        let result=try #require(try TextCoverageEngine.run(a,b,reference:ref))
        #expect(result.left.words==7 && result.left.referenceWords==3 && result.left.sharedOutsideReference==3)
        #expect(result.left.adjustedScore==0.75 && result.right.adjustedScore==1)
    }
    @Test func shortParagraphsAndNonCurrentTextStayExplicit() throws {
        var a=try document(["solo dos"]);a.parsed.segments.append(Segment("uno dos tres",.deleted,Location("word/document.xml","/deleted")))
        let report=try #require(try TextCoverageEngine.run(a,a))
        #expect(report.left.words==2 && report.left.wordsInGroups==0 && report.left.score==nil)
        let empty=try #require(try TextCoverageEngine.run(try document([]),a))
        #expect(empty.left.words==0 && empty.left.score==nil)
    }
    @Test func normalizesLikeTextOneAndIgnoresAnExcelReference() throws {
        let a=try document(["árbol único café"]),b=try document(["ÁRBOL único café"]),ref=try spreadsheetSnapshot("reference",role:.reference)
        let result=try #require(try TextCoverageEngine.run(a,b,reference:ref))
        #expect(result.left.sharedWords==3 && result.right.sharedWords==3 && result.referenceHash==nil)
        #expect(result.left.adjustedScore==nil)
        #expect(try TextCoverageEngine.run(a,spreadsheetSnapshot("base"))==nil)
    }
    @Test func coverageDoesNotDependOnTheFiveHundredPassageCap() throws {
        let a=try document((0..<600).map {"control\($0) muestra\($0) valor\($0)"})
        let passages=try PassageEngine.run(a,a),coverage=try #require(try TextCoverageEngine.run(a,a))
        #expect(passages.partial && passages.passages.count==500)
        #expect(coverage.left.words==1800 && coverage.left.sharedWords==1800 && coverage.left.score==1)
    }
    @Test func savedCoverageIsOptionalForOldProjectsAndVerifiedWhenPresent() throws {
        let a=try snapshot("a"),b=try snapshot("b")
        var project=Project();project.documents=[a,b]
        project.activePair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        #expect(try ProjectStore.decoded(ProjectStore.encoded(project))==project)
        project.activePair?.textCoverage=try TextCoverageEngine.run(a,b)
        #expect(try ProjectStore.decoded(ProjectStore.encoded(project))==project)
        project.activePair?.textCoverage?.left.sharedWords += 1
        #expect(throws:AstarothError.integrity) {try ProjectStore.decoded(ProjectStore.encoded(project))}
    }
    @Test func refusesExpiredDeadlinesAndTokenBudgets() throws {
        let a=try document(["uno dos tres"]);var limits=Limits();limits.seconds=0
        #expect(throws:AstarothError.self) {try TextCoverageEngine.run(a,a,limits:limits)}
        limits=Limits();limits.tokens=2
        #expect(throws:AstarothError.self) {try TextCoverageEngine.run(a,a,limits:limits)}
    }
    @Test func cancelledCoverageNeverReturnsAResult() async throws {
        let a=try document(["uno dos tres"])
        let task=Task {withUnsafeCurrentTask {$0?.cancel()};return try TextCoverageEngine.run(a,a)}
        await #expect(throws:CancellationError.self) {try await task.value}
    }
}
