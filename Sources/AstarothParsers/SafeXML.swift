import Foundation
import AstarothCore

// Local parser tree never crosses an isolation boundary; output models are value types.
final class XMLNode {
    let name: String
    let uri: String
    let attributes: [String: String]
    let path: String
    var children: [XMLNode] = []
    var text = ""
    init(name: String, uri: String, attributes: [String: String], path: String) {
        self.name = name; self.uri = uri; self.attributes = attributes; self.path = path
    }
    var content: String { text + children.map(\.content).joined() }
    func attr(_ local: String, uri: String? = nil) -> String? {
        if let uri { return attributes[uri + "|" + local] }
        return attributes["|" + local]
    }
    func walk(_ body: (XMLNode) throws -> Void) rethrows {
        try body(self); for child in children { try child.walk(body) }
    }
}
final class SafeXML: NSObject, XMLParserDelegate {
    var root: XMLNode?
    private var stack: [XMLNode] = []
    private var counters: [[String: Int]] = [[:]]
    private var namespaces: [String: [String]] = [:]
    private var count = 0
    private var pathBytes = 0
    private var failure: AstarothError?
    private let limits: Limits
    private let deadline: ContinuousClock.Instant
    init(limits: Limits, deadline: ContinuousClock.Instant) { self.limits = limits; self.deadline = deadline }
    static func parse(_ data: Data, limits: Limits, deadline: ContinuousClock.Instant) throws -> XMLNode {
        guard data.count <= limits.xmlBytes else { throw AstarothError.limit("XML") }
        let source: String?
        if data.starts(with: [0xff, 0xfe]) { source = String(data: data, encoding: .utf16LittleEndian) }
        else if data.starts(with: [0xfe, 0xff]) { source = String(data: data, encoding: .utf16BigEndian) }
        else { source = String(data: data, encoding: .utf8) }
        guard let source, source.contains("\0") == false else { throw AstarothError.invalid("codificación XML no soportada") }
        guard source.range(of: "<!DOCTYPE", options: .caseInsensitive) == nil,
              source.range(of: "<!ENTITY", options: .caseInsensitive) == nil else { throw AstarothError.invalid("DTD o entidades prohibidas") }
        let reader = SafeXML(limits: limits, deadline: deadline)
        let parser = XMLParser(data: data)
        parser.shouldProcessNamespaces = true; parser.shouldReportNamespacePrefixes = true
        parser.shouldResolveExternalEntities = false; parser.delegate = reader
        let ok = parser.parse()
        try Task.checkCancellation()
        if let failure = reader.failure { throw failure }
        guard ok, let root = reader.root else { throw AstarothError.invalid("XML malformado") }
        return root
    }
    func parser(_ parser: XMLParser, didStartMappingPrefix prefix: String, toURI namespaceURI: String) {
        namespaces[prefix, default: []].append(namespaceURI)
    }
    func parser(_ parser: XMLParser, didEndMappingPrefix prefix: String) { _ = namespaces[prefix]?.popLast() }
    func parser(_ parser: XMLParser, didStartElement elementName: String, namespaceURI: String?, qualifiedName: String?, attributes attributeDict: [String: String]) {
        count += 1
        if count > limits.nodes || stack.count >= limits.depth || ContinuousClock.now > deadline || Task.isCancelled {
            failure = .limit("profundidad, nodos o tiempo XML"); parser.abortParsing(); return
        }
        let uri = namespaceURI ?? ""
        guard uri.utf8.count <= 1024, elementName.utf8.count <= 1024 else { failure = .limit("nombre XML"); parser.abortParsing(); return }
        let key = "{" + uri + "}" + elementName
        let index = counters[counters.count - 1][key, default: 0] + 1
        counters[counters.count - 1][key] = index
        let path = (stack.last?.path ?? "") + "/" + key + "[\(index)]"
        pathBytes += path.utf8.count
        guard path.utf8.count <= 16384, pathBytes <= 32 * 1024 * 1024 else { failure = .limit("rutas de procedencia XML"); parser.abortParsing(); return }
        var attributes: [String: String] = [:]
        for (key, value) in attributeDict {
            let split = key.split(separator: ":", maxSplits: 1).map(String.init)
            let expanded = split.count == 2 ? (namespaces[split[0]]?.last ?? split[0]) + "|" + split[1] : "|" + key
            attributes[expanded] = value
        }
        let node = XMLNode(name: elementName, uri: uri, attributes: attributes, path: path)
        if let parent = stack.last { parent.children.append(node) } else { root = node }
        stack.append(node); counters.append([:])
    }
    func parser(_ parser: XMLParser, foundCharacters string: String) { stack.last?.text.append(string) }
    func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
        if let text = String(data: CDATABlock, encoding: .utf8) { stack.last?.text.append(text) }
    }
    func parser(_ parser: XMLParser, didEndElement: String, namespaceURI: String?, qualifiedName: String?) {
        if stack.isEmpty == false { stack.removeLast(); counters.removeLast() }
    }
    func parser(_ parser: XMLParser, resolveExternalEntityName: String, systemID: String?) -> Data? {
        failure = .invalid("entidad externa prohibida"); parser.abortParsing(); return nil
    }
}
