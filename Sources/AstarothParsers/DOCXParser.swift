import Foundation
import AstarothCore

public enum DOCXParser {
    @concurrent public static func inspectPart(_ bytes: Data, part: String) async throws -> String {
        let limits = Limits(), deadline = ContinuousClock.now.advanced(by: .seconds(60))
        let parts = try SafeZIP.read(bytes, limits: limits, deadline: deadline)
        guard let data = parts[part] else { return "Ubicación derivada o parte no disponible. Revisa el valor original y la cobertura del hallazgo." }
        if part.hasSuffix(".xml") || part.hasSuffix(".rels") {
            let value = String(data: data, encoding: .utf8) ?? String(data: data, encoding: .utf16) ?? "Codificación no soportada en esta vista."
            return String(value.prefix(100000))
        }
        return "Recurso binario: \(data.count) bytes\nSHA-256 \(Hashing.sha256(data))\nNo se abre ni ejecuta."
    }
    static let word = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    static let strictWord = "http://purl.oclc.org/ooxml/wordprocessingml/main"
    static let relationships = "http://schemas.openxmlformats.org/package/2006/relationships"
    struct Relation { var type: String; var target: String; var external: Bool }
    static func isWord(_ n: XMLNode) -> Bool { n.uri == word || n.uri == strictWord }
    public static func parse(_ data: Data, limits: Limits = Limits()) throws -> ParsedDocument {
        let deadline = ContinuousClock.now.advanced(by: .seconds(limits.seconds))
        let parts = try SafeZIP.read(data, limits: limits, deadline: deadline)
        guard parts.keys.contains(where: { $0.lowercased().contains("vbaproject") }) == false else { throw AstarothError.invalid("contenido de macros no admitido") }
        func xml(_ path: String) throws -> XMLNode {
            guard let bytes = parts[path] else { throw AstarothError.invalid("falta una parte requerida") }
            return try SafeXML.parse(bytes, limits: limits, deadline: deadline)
        }
        func rels(_ path: String) throws -> [Relation] {
            guard parts[path] != nil else { return [] }
            let root = try xml(path)
            guard root.name == "Relationships", root.uri == relationships else { throw AstarothError.invalid("relaciones OPC no válidas") }
            return root.children.filter { $0.uri == relationships && $0.name == "Relationship" }.compactMap {
                guard let type = $0.attr("Type"), let target = $0.attr("Target") else { return nil }
                return Relation(type: type, target: target, external: $0.attr("TargetMode") == "External")
            }
        }
        func relationshipKind(_ type: String) -> String? {
            let prefixes = ["http://schemas.openxmlformats.org/officeDocument/2006/relationships/", "http://purl.oclc.org/ooxml/officeDocument/relationships/", "http://schemas.openxmlformats.org/package/2006/relationships/metadata/"]
            guard let prefix = prefixes.first(where: { type.hasPrefix($0) }) else { return nil }
            return String(type.dropFirst(prefix.count))
        }
        func resolve(_ target: String, from part: String) throws -> String {
            guard target.contains("\\") == false, target.contains(":") == false, target.contains("#") == false,
                  target.contains("?") == false, let decoded = target.removingPercentEncoding else { throw AstarothError.invalid("relación interna insegura") }
            var components = target.hasPrefix("/") ? [] : part.split(separator: "/").dropLast().map(String.init)
            for bit in decoded.split(separator: "/", omittingEmptySubsequences: true) {
                if bit == "." { continue }
                if bit == ".." { guard components.isEmpty == false else { throw AstarothError.invalid("relación fuera del contenedor") }; components.removeLast() }
                else { components.append(String(bit)) }
            }
            let path = components.joined(separator: "/")
            guard SafeZIP.safePath(path) else { throw AstarothError.invalid("destino OPC inseguro") }
            return path
        }
        var issues: [String] = [], properties: [Property] = [], coverage: [Property] = [], identifiers: [Identifier] = [], segments: [Segment] = [], structure: [StructureBlock] = []
        let rootRels = try rels("_rels/.rels")
        let mainRels = rootRels.filter { relationshipKind($0.type) == "officeDocument" && $0.external == false }
        guard mainRels.count == 1, let mainRel = mainRels.first else { throw AstarothError.invalid("relación al documento principal ausente o ambigua") }
        let main = try resolve(mainRel.target, from: "")
        let types = try xml("[Content_Types].xml")
        guard types.name == "Types", types.uri == "http://schemas.openxmlformats.org/package/2006/content-types",
              types.children.contains(where: { $0.name == "Override" && $0.attr("PartName") == "/" + main && $0.attr("ContentType") == "application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml" }) else { throw AstarothError.unsupported }
        let body = try xml(main)
        guard body.name == "document", isWord(body) else { throw AstarothError.invalid("documento WordprocessingML no válido") }
        var linked: [(kind: String, path: String)] = [("main", main)]
        for relationship in rootRels where relationship.external == false {
            if let kind = relationshipKind(relationship.type), ["core-properties", "extended-properties", "custom-properties"].contains(kind) {
                linked.append((kind, try resolve(relationship.target, from: "")))
            }
        }
        let mainURL = main as NSString
        let relationPart = (mainURL.deletingLastPathComponent.isEmpty ? "" : mainURL.deletingLastPathComponent + "/") + "_rels/" + mainURL.lastPathComponent + ".rels"
        let documentRels = try rels(relationPart)
        for relationship in documentRels where relationship.external == false {
            if let kind = relationshipKind(relationship.type), ["settings", "styles", "numbering", "comments", "header", "footer", "image"].contains(kind) {
                linked.append((kind, try resolve(relationship.target, from: main)))
            }
        }
        let externalCount = rootRels.filter(\.external).count + documentRels.filter(\.external).count
        if externalCount > 0 { issues.append("\(externalCount) relaciones externas registradas; no se abrieron.") }
        func location(_ n: XMLNode, _ part: String) -> Location { Location(part, n.path) }
        func inspectWord(_ root: XMLNode, _ part: String, _ kind: String) throws {
            try root.walk { node in
                try Task.checkCancellation()
                guard ContinuousClock.now < deadline else { throw AstarothError.limit("tiempo de extracción") }
                for (key, value) in node.attributes.sorted(by: { $0.key < $1.key }) {
                    let local = key.split(separator: "|").last.map(String.init) ?? key
                    let namespace = key.split(separator: "|", omittingEmptySubsequences: false).dropLast().joined(separator: "|")
                    if (namespace == word || namespace == strictWord) && local.hasPrefix("rsid") ||
                        namespace == "http://schemas.microsoft.com/office/word/2010/wordml" && ["paraId", "textId"].contains(local) {
                        identifiers.append(Identifier(local, value, Location(part, node.path + "/@" + key)))
                    }
                }
                if isWord(node), node.name == "rsid", let value = node.attr("val", uri: node.uri) {
                    identifiers.append(Identifier("rsid", value, location(node, part)))
                }
                if isWord(node), ["ins", "del", "comment"].contains(node.name) {
                    for field in ["author", "date", "id"] {
                        if let value = node.attr(field, uri: node.uri) { properties.append(Property(node.name + "." + field, value, .available, location(node, part))) }
                    }
                }
                if kind == "main", isWord(node), ["tbl", "tr", "tc"].contains(node.name) {
                    structure.append(StructureBlock(node.name, source: location(node, part)))
                }
                guard isWord(node), node.name == "p" else { return }
                let style = node.children.first(where: { isWord($0) && $0.name == "pPr" })?.children.first(where: { isWord($0) && $0.name == "pStyle" }).flatMap { $0.attr("val", uri: $0.uri) }
                if kind == "main" { structure.append(StructureBlock("p", style: style, source: location(node, part))) }
                let base: TextKind = switch kind { case "header": .header; case "footer": .footer; case "comments": .comment; default: .current }
                var current = ""
                func read(_ n: XMLNode, deleted: Bool, inserted: Bool, hidden: Bool) {
                    guard n === node || (isWord(n) && n.name == "p") == false else { return } // nested paragraphs handled separately
                    let del = deleted || (isWord(n) && ["del", "moveFrom"].contains(n.name))
                    let ins = inserted || (isWord(n) && ["ins", "moveTo"].contains(n.name))
                    let hide = hidden || (isWord(n) && n.name == "r" && n.children.contains { child in
                        isWord(child) && child.name == "rPr" && child.children.contains { prop in
                            isWord(prop) && ["vanish", "webHidden"].contains(prop.name) && ["0", "false", "off"].contains(prop.attr("val", uri: prop.uri) ?? "true") == false
                        }
                    })
                    if isWord(n), ["t", "delText", "tab", "br", "cr"].contains(n.name) {
                        let text = ["tab", "br", "cr"].contains(n.name) ? " " : n.content
                        let textKind: TextKind = del ? .deleted : hide ? .hidden : ins ? .inserted : base
                        if del || hide { segments.append(Segment(text, textKind, location(n, part), style: style)) }
                        else {
                            current += text
                            if ins { segments.append(Segment(text, .inserted, location(n, part), style: style)) }
                        }
                    }
                    for child in n.children { read(child, deleted: del, inserted: ins, hidden: hide) }
                }
                read(node, deleted: false, inserted: false, hidden: false)
                segments.append(Segment(current, base, location(node, part), style: style))
            }
        }
        var seenParts = Set<String>()
        linked = linked.filter { seenParts.insert($0.kind + "|" + $0.path).inserted }
        for item in linked.sorted(by: { ($0.kind, $0.path) < ($1.kind, $1.path) }) where item.kind != "image" {
            guard parts[item.path] != nil else {
                coverage.append(Property(item.kind, nil, .unreadable, Location(item.path, "/"))); issues.append("Una parte relacionada no está presente: \(item.kind)."); continue
            }
            let root: XMLNode
            do { root = item.path == main ? body : try xml(item.path) }
            catch let error as AstarothError {
                if case .limit = error { throw error }
                if case .invalid(let reason) = error, reason.contains("entidad") || reason.contains("DTD") { throw error }
                coverage.append(Property(item.kind, nil, .error, Location(item.path, "/"))); issues.append("XML opcional no legible: \(item.kind)."); continue
            }
            let scope = ["styles", "numbering"].contains(item.kind) ? "Parcial: atributos de style/abstractNum/num; sin resolución de estilos o listas" : "Texto y atributos expresamente soportados; véase metodología"
            coverage.append(Property(item.kind, scope, .available, Location(item.path, root.path)))
            if ["main", "header", "footer", "comments", "settings"].contains(item.kind) { try inspectWord(root, item.path, item.kind) }
            if item.kind.hasSuffix("properties") {
                root.walk { node in
                    if node.children.isEmpty {
                        properties.append(Property("{" + node.uri + "}" + node.name, node.content, .available, location(node, item.path)))
                    }
                    if node.name == "property", let name = node.attr("name") {
                        properties.append(Property("custom:" + name, node.content, .available, location(node, item.path)))
                    }
                }
            }
            if item.kind == "styles" || item.kind == "numbering" {
                root.walk { node in
                    if isWord(node), ["style", "abstractNum", "num"].contains(node.name) {
                        for (key, value) in node.attributes.sorted(by: { $0.key < $1.key }) { properties.append(Property(item.kind + ":" + key, value, .available, location(node, item.path))) }
                    }
                }
            }
        }
        for kind in ["core-properties", "extended-properties", "custom-properties", "settings", "styles", "numbering", "comments", "header", "footer"] where linked.contains(where: { $0.kind == kind }) == false {
            coverage.append(Property(kind, nil, .absent, Location("_rels/.rels + " + relationPart, "Relationship[@Type='\(kind)']")))
        }
        for field in ["creator", "lastModifiedBy", "created", "modified", "revision", "title"] {
            let ns = ["creator", "title"].contains(field) ? "http://purl.org/dc/elements/1.1/" : ["created", "modified"].contains(field) ? "http://purl.org/dc/terms/" : "http://schemas.openxmlformats.org/package/2006/metadata/core-properties"
            let key = "{" + ns + "}" + field
            if properties.contains(where: { $0.key == key }) == false {
                let item = linked.first { $0.kind == "core-properties" }
                let state: FieldState = coverage.first(where: { $0.key == "core-properties" })?.state ?? .absent
                properties.append(Property(key, nil, state == .available || state == .absent ? .absent : state, Location(item?.path ?? "(core-properties)", "/" + key)))
            }
        }
        let mediaPaths = Set(linked.filter { $0.kind == "image" }.map(\.path) + parts.keys.filter { $0.hasPrefix("word/media/") })
        let media = mediaPaths.sorted().compactMap { path -> Resource? in
            guard let bytes = parts[path] else { issues.append("Un recurso relacionado no está presente."); return nil }
            return Resource(path, bytes.count, Hashing.sha256(bytes))
        }
        for name in ["visibilidad heredada", "campos calculados", "historial completo", "notas al pie/final", "XML no relacionado", "XLSX", "PDF"] { coverage.append(Property(name, nil, .unsupported, Location("", "/"))) }
        return ParsedDocument(mainPart: main, properties: properties.sorted { $0.id < $1.id }, segments: segments, identifiers: identifiers.sorted { ($0.kind, $0.value, $0.source.label) < ($1.kind, $1.value, $1.source.label) }, resources: media, structure: structure, parts: parts.keys.sorted(), coverage: coverage.sorted { $0.id < $1.id }, issues: issues)
    }
}
