import AstarothCore

/// Missing PDF text is missing coverage, never evidence of independent writing.
enum PDFTextAvailability {
    static func reason(_ document:DocumentSnapshot?,hasGroups:Bool)->String? {
        document?.parsed.pdf != nil && !hasGroups ? "PDF sin grupos de tres palabras extraíbles; coincidencia textual no disponible, sin OCR." : nil
    }
    static func notes(_ documents:[DocumentSnapshot?])->[String] {
        documents.compactMap {$0}.compactMap {document in
            guard let pdf=document.parsed.pdf else {return nil}
            let missing=pdf.pages.filter {$0.state != .available}.count
            return "\(document.name): PDF \(pdf.pages.count) páginas, \(missing) sin texto comparable. Orden PDFKit, sin OCR ni recomposición de columnas o guiones."
        }
    }
}
