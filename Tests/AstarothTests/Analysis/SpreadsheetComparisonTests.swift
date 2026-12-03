import Foundation
import Testing
import AstarothCore
import AstarothAnalysis
import AstarothStorage
import AstarothParsers

struct SpreadsheetComparisonTests {
    @Test func shiftedFormulasPreserveLogicPatternAndOriginalLocations() throws {
        let a=try spreadsheetSnapshot("base"),b=try spreadsheetSnapshot("shifted")
        let c=try ComparisonEngine.run(a,b),metrics=try #require(c.spreadsheet)
        #expect(c.raw.score == nil && c.adjusted == nil)
        #expect(metrics.formulas.shared==0 && metrics.shifted.shared==2)
        #expect(metrics.shifted.score==1 && metrics.values.score==1)
        let finding=try #require(c.findings.first { $0.dimension=="Referencias Excel" })
        #expect(finding.sources[0].locations[0].path.contains("Datos!"))
        #expect(finding.sources[0].occurrences?.first?.value != finding.sources[1].occurrences?.first?.value)
    }
    @Test func differentFormulasAndRenamedSheetsDoNotHideSources() throws {
        let base=try spreadsheetSnapshot("base"),different=try spreadsheetSnapshot("different"),renamed=try spreadsheetSnapshot("renamed")
        let differentMetrics=try #require(ComparisonEngine.run(base,different).spreadsheet)
        #expect(differentMetrics.formulas.shared==1 && differentMetrics.shifted.shared==1)
        let renamedResult=try ComparisonEngine.run(base,renamed)
        #expect(renamedResult.spreadsheet?.formulas.score==1)
        #expect(renamedResult.findings.contains { $0.sources.contains { $0.locations.contains { $0.path.contains("Renombrada!") } } })
    }
    @Test func referenceUsesExcelKeysAndDoesNotChangeRawResults() throws {
        let a=try spreadsheetSnapshot("base"),b=try spreadsheetSnapshot("copy"),ref=try spreadsheetSnapshot("reference",role:.reference)
        let raw=try #require(ComparisonEngine.run(a,b).spreadsheet),adjusted=try #require(ComparisonEngine.run(a,b,reference:ref).spreadsheet)
        #expect(raw.values==adjusted.values && raw.formulas==adjusted.formulas)
        #expect(adjusted.adjustedValues?.excludedLeft==3)
        #expect(adjusted.adjustedFormulas?.excludedLeft==0)
    }
    @Test func partialAndMixedCorpusAreNeverReportedAsZero() throws {
        let a=try spreadsheetSnapshot("base"),b=try spreadsheetSnapshot("edge"),word=try snapshot("a")
        #expect(try ComparisonEngine.run(a,b).spreadsheet?.partial == true)
        #expect(throws:(any Error).self) { try ComparisonEngine.run(a,word) }
        let corpus=try CorpusEngine.run([a,b,word])
        #expect(corpus.pairs.count==3 && corpus.pairs.filter { $0.issue != nil }.count==2)
        let pair=try #require(corpus.pairs.first { $0.spreadsheet != nil })
        #expect(pair.raw == nil && pair.spreadsheet?.values.score != nil)
        #expect(corpus.indexedDocumentIDs.count==3)
    }
    @Test func everyPatternOccurrenceKeepsItsActualFormulaAndCell() throws {
        let a=try spreadsheetSnapshot("repeat-base"),b=try spreadsheetSnapshot("repeat-shifted")
        let c=try ComparisonEngine.run(a,b)
        let finding=try #require(c.findings.first { $0.dimension=="Referencias Excel" && ($0.sources.first?.occurrences?.count ?? 0)>1 })
        for source in finding.sources {
            let document=source.side=="A" ? a:b
            let cells=try #require(document.parsed.workbook).sheets.flatMap(\.cells)
            for occurrence in try #require(source.occurrences) {
                let actual=try #require(cells.first { $0.source==occurrence.location })
                #expect(occurrence.value==actual.formula)
            }
        }
    }
    @Test func customPropertiesRequireTheSameDeclaredName() throws {
        let a=try spreadsheetSnapshot("custom-a"),b=try spreadsheetSnapshot("custom-b"),same=try spreadsheetSnapshot("custom-copy")
        #expect(try ComparisonEngine.run(a,b).findings.filter { $0.dimension=="Metadatos" && $0.description.contains("custom:") }.isEmpty)
        #expect(try ComparisonEngine.run(a,same).findings.contains { $0.description.contains("custom:Asignatura") })
    }
    @Test func compoundPropertyBoundariesCannotCreateFalseExactMatches() throws {
        let a=try spreadsheetSnapshot("vector-a"),b=try spreadsheetSnapshot("vector-b")
        #expect(a.parsed.issues.contains { $0.contains("compuestas") })
        #expect(try ComparisonEngine.run(a,b).findings.filter { $0.dimension=="Metadatos" && $0.description.contains("custom:") }.isEmpty)
        #expect(a.parsed.parts.contains("docProps/custom.xml") && b.parsed.parts.contains("docProps/custom.xml"))
    }
    @Test func expandedSSTBudgetIsChargedBeforeModelSerialization() throws {
        let document=try spreadsheetSnapshot("budget")
        #expect(document.parsed.workbook?.sheets[0].cells.count==30)
        #expect(throws:AstarothError.limit("modelo XLSX expandido antes de serializar")) { try XLSXParser.parse(document.bytes,modelByteLimit:65536) }
        #expect(Hashing.sha256(document.bytes)==document.sha256)
    }
    @Test func legacyDOCXRestoresWithItsHistoricalParser() throws {
        let a=try snapshot("legacy-lax"),b=try snapshot("b")
        #expect(throws:(any Error).self) { try DocumentParser.parse(a.bytes) }
        var project=Project();project.documents=[a,b]
        project.activePair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        #expect(try ProjectStore.decoded(ProjectStore.encoded(project))==project)
        project.schema=3;project.documents.append(try spreadsheetSnapshot("base"))
        #expect(try ProjectStore.decoded(ProjectStore.encoded(project))==project)
    }
    @Test func excelHonorsTheComparisonDeadline() throws {
        let a=try spreadsheetSnapshot("base"),b=try spreadsheetSnapshot("copy")
        var limits=Limits();limits.seconds=0
        #expect(throws:AstarothError.limit("tiempo de comparación Excel")) { try ComparisonEngine.run(a,b,limits:limits) }
    }
    @Test func imageInventoryAndHyperlinkHaveDimensionSpecificCoverage() throws {
        let a=try spreadsheetSnapshot("base"),external=try spreadsheetSnapshot("external"),missing=try spreadsheetSnapshot("missing-image")
        #expect(try ComparisonEngine.run(a,external).spreadsheet?.partial == false)
        let x=try VisualIndexBuilder.run(a),y=try VisualIndexBuilder.run(missing)
        #expect(x.images.count==1 && y.extractionIssues.contains(ExtractionIssue.missingResource))
        #expect(try VisualComparisonEngine.run(x,y).partial)
    }
    @Test func projectReconstructsSpreadsheetAndRejectsAlteredMetrics() throws {
        let a=try spreadsheetSnapshot("base"),b=try spreadsheetSnapshot("shifted")
        var p=Project();p.schema=3;p.documents=[a,b]
        p.activePair=PairAnalysis(leftID:a.id,rightID:b.id,comparison:try ComparisonEngine.run(a,b),passages:try PassageEngine.run(a,b))
        p.corpus=try CorpusEngine.run([a,b])
        #expect(try ProjectStore.decoded(ProjectStore.encoded(p))==p)
        p.activePair?.comparison.spreadsheet?.shifted.shared=999
        #expect(throws:AstarothError.integrity) { try ProjectStore.decoded(ProjectStore.encoded(p)) }
        p.activePair=nil;p.corpus=nil;p.schema=2
        #expect(throws:AstarothError.schema) { try ProjectStore.decoded(ProjectStore.encoded(p)) }
    }
    @Test(arguments:[
        ("A1+B1","A4+B4",true),
        ("$A$1+B1","$A$1+B4",true),
        ("A$1+$B1","A$1+$B4",true),
        ("A1*B1","A4+B4",false),
        ("LOG10(A1)","LOG10(A4)",true),
        ("1E10+A1","1E10+A4",true)
    ])
    func localSignaturesRespectOffsetsAndAnchors(_ left:String,_ right:String,_ equal:Bool) throws {
        let a=try #require(FormulaSignature.local(left,at:"C1")),b=try #require(FormulaSignature.local(right,at:"C4"))
        #expect((a==b)==equal)
    }
    @Test(arguments:["\"A1\"","Sheet1!A1","SUM(Table1[Data])","NamedRange+A1","A1 B1","$A$$1","A01","SUM(A1"])
    func unsupportedSyntaxDoesNotAcquireAnInventedSignature(_ formula:String) {
        #expect(FormulaSignature.local(formula,at:"C1") == nil)
    }
}
