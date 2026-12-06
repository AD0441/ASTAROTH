import Foundation
import AstarothCore

struct OPCPackage {
    struct Relation { let id:String;let kind:String;let target:String;let external:Bool }
    let parts:[String:Data]
    let limits:Limits
    let deadline:ContinuousClock.Instant
    init(_ data:Data,limits:Limits) throws {
        self.limits=limits;deadline=ContinuousClock.now.advanced(by:.seconds(limits.seconds))
        parts=try SafeZIP.read(data,limits:limits,deadline:deadline)
        guard !parts.keys.contains(where:{$0.lowercased().contains("vbaproject")}) else { throw AstarothError.invalid("contenido de macros no admitido") }
    }
    func xml(_ part:String) throws -> XMLNode {
        guard let bytes=parts[part] else { throw AstarothError.invalid("falta la parte "+part) }
        return try SafeXML.parse(bytes,limits:limits,deadline:deadline)
    }
    func relations(_ part:String) throws -> [Relation] {
        let directory=(part as NSString).deletingLastPathComponent
        let path=part.isEmpty ? "_rels/.rels":(directory.isEmpty ? "":directory+"/")+"_rels/"+(part as NSString).lastPathComponent+".rels"
        guard parts[path] != nil else { return [] }
        let root=try xml(path),ns="http://schemas.openxmlformats.org/package/2006/relationships"
        guard root.uri==ns,root.name=="Relationships" else { throw AstarothError.invalid("relaciones OPC") }
        var seen=Set<String>()
        return try root.children.filter { $0.uri==ns && $0.name=="Relationship" }.map { node in
            guard let id=node.attr("Id"),!id.isEmpty,seen.insert(id).inserted,let type=node.attr("Type"),let target=node.attr("Target") else { throw AstarothError.invalid("relación OPC incompleta o duplicada") }
            let prefixes=["http://schemas.openxmlformats.org/officeDocument/2006/relationships/","http://purl.oclc.org/ooxml/officeDocument/relationships/","http://schemas.openxmlformats.org/package/2006/relationships/metadata/"]
            let kind=prefixes.first(where:type.hasPrefix).map { String(type.dropFirst($0.count)) } ?? "unsupported"
            return Relation(id:id,kind:kind,target:target,external:node.attr("TargetMode")=="External")
        }
    }
    func resolve(_ target:String,from part:String) throws -> String {
        guard let decoded=target.removingPercentEncoding,!decoded.contains("\\"),!decoded.contains(":"),!decoded.contains("#"),!decoded.contains("?") else { throw AstarothError.invalid("relación insegura") }
        var bits=decoded.hasPrefix("/") ? []:part.split(separator:"/").dropLast().map(String.init)
        for bit in decoded.split(separator:"/") {
            if bit=="." { continue }
            if bit==".." { guard !bits.isEmpty else { throw AstarothError.invalid("relación fuera del contenedor") };bits.removeLast() }
            else { bits.append(String(bit)) }
        }
        let path=bits.joined(separator:"/")
        guard SafeZIP.safePath(path) else { throw AstarothError.invalid("destino OPC inseguro") };return path
    }
    func main() throws -> (String,String) {
        let mains=try relations("").filter { $0.kind=="officeDocument" && !$0.external }
        guard mains.count==1,let relation=mains.first else { throw AstarothError.invalid("documento principal ambiguo o ausente") }
        let path=try resolve(relation.target,from:""),types=try xml("[Content_Types].xml")
        let ns="http://schemas.openxmlformats.org/package/2006/content-types"
        guard types.uri==ns,types.name=="Types" else { throw AstarothError.unsupported }
        let overrides=types.children.filter { $0.uri==ns && $0.name=="Override" && $0.attr("PartName")=="/"+path }
        guard overrides.count==1,let type=overrides.first?.attr("ContentType") else { throw AstarothError.unsupported }
        return (path,type)
    }
}
public enum DocumentParser {
    public static func parse(_ data:Data,limits:Limits=Limits()) throws -> ParsedDocument {
        if data.starts(with:Data("%PDF-".utf8)) {return try PDFParser.parse(data,limits:limits)}
        let package=try OPCPackage(data,limits:limits)
        let (path,type)=try package.main()
        switch type {
        case "application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml":return try DOCXParser.parse(data,limits:limits)
        case "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml":return try XLSXParser.parse(package,main:path)
        default:throw AstarothError.unsupported
        }
    }
}
