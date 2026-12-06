import Foundation
import PDFKit
import AstarothCore

public enum PDFParser {
    public static let maxPages=300, pageCharacters=1_000_000, totalCharacters=4_000_000
    static func validateTextBudget(page:Int,total:Int) throws {
        guard page>=0,page<=pageCharacters,total>=0,total<=totalCharacters else {throw AstarothError.limit("texto extraído del PDF")}
    }
    public static func parse(_ data: Data, limits: Limits = Limits(), didReadPage:(Int)throws->Void = {_ in}) throws -> ParsedDocument {
        try autoreleasepool {
            try Task.checkCancellation()
            guard limits.seconds > 0 else {throw AstarothError.limit("tiempo de PDF")}
            let deadline=ContinuousClock.now.advanced(by:.seconds(limits.seconds))
            guard data.count <= limits.archiveBytes else {throw AstarothError.limit("tamaño del PDF")}
            guard data.starts(with:Data("%PDF-".utf8)),let document=PDFDocument(data:data) else {throw AstarothError.invalid("PDF no legible")}
            guard !document.isEncrypted,!document.isLocked else {throw AstarothError.invalid("PDF cifrado; incorpora una copia sin cifrar")}
            guard document.pageCount>0,document.pageCount<=maxPages else {throw AstarothError.limit("PDF de 1 a 300 páginas")}
            var segments:[Segment]=[],pages:[PDFPageRecord]=[],issues:[String]=[],characters=0
            for index in 0..<document.pageCount {
                try Task.checkCancellation()
                guard ContinuousClock.now<deadline else {throw AstarothError.limit("tiempo de PDF")}
                guard let page=document.page(at:index) else {throw AstarothError.invalid("página PDF inaccesible")}
                let bounds=page.bounds(for:.mediaBox)
                guard bounds.width.isFinite,bounds.height.isFinite,bounds.width>0,bounds.height>0,bounds.width<=20_000,bounds.height<=20_000 else {throw AstarothError.limit("dimensiones de página PDF")}
                try validateTextBudget(page:page.numberOfCharacters,total:characters)
                let text=page.string ?? "",count=text.utf16.count
                characters += count
                try validateTextBudget(page:count,total:characters)
                let hasText=text.unicodeScalars.contains {CharacterSet.alphanumerics.contains($0)}
                pages.append(PDFPageRecord(characters:count,state:hasText ? .available:.unreadable))
                if !hasText {issues.append("Página \(index+1): sin texto extraíble comparable; OCR no incluido.")}
                var location=Location("PDF/página/\(index+1)","texto extraído")
                location.pdf=PDFTextSource(pageIndex:index,start:0,count:count)
                segments.append(Segment(text,.current,location))
                try didReadPage(index)
            }
            var properties:[Property]=[]
            for key in [PDFDocumentAttribute.titleAttribute, .authorAttribute, .subjectAttribute, .creatorAttribute, .producerAttribute] {
                if let value=document.documentAttributes?[key] as? String {
                    guard value.utf8.count<=16_384 else {throw AstarothError.limit("propiedad PDF")}
                    properties.append(Property("pdf."+key.rawValue,value,.available,Location("PDF/Info",key.rawValue)))
                }
            }
            let source=Location("PDF","cobertura")
            let coverage=[Property("Texto", "\(pages.filter {$0.state == .available}.count)/\(pages.count) páginas con texto extraíble",issues.isEmpty ? .available:.unreadable,source),Property("Método PDF","pdf-text-1 · orden de lectura de PDFKit; grupos dentro de páginas",.available,source),Property("OCR, recursos y estructura Word",nil,.unsupported,source)]
            try Task.checkCancellation()
            guard ContinuousClock.now<deadline else {throw AstarothError.limit("tiempo de PDF")}
            var parsed=ParsedDocument(mainPart:"PDF",properties:properties,segments:segments,identifiers:[],resources:[],structure:[],parts:segments.map { $0.source.part },coverage:coverage,issues:issues)
            parsed.parserVersion="pdf-text-1";parsed.pdf=PDFExtraction(pages:pages)
            return parsed
        }
    }
}
