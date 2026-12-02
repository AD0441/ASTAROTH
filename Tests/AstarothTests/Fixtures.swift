import Foundation
import AstarothCore
import AstarothParsers

func fixtureURL(_ name: String) throws -> URL {
    guard let url = Bundle.module.url(forResource: name, withExtension: "docx", subdirectory: "Fixtures") else { throw AstarothError.invalid("fixture ausente: \(name)") }
    return url
}
func fixture(_ name: String) throws -> Data { try Data(contentsOf: fixtureURL(name)) }
func snapshot(_ name: String, role: DocumentRole = .subject) throws -> DocumentSnapshot {
    let data = try fixture(name)
    return DocumentSnapshot(name: name + ".docx", role: role, bytes: data, acquiredAt: Date(timeIntervalSince1970: 0), fileModifiedAt: nil, parsed: try DOCXParser.parse(data))
}
