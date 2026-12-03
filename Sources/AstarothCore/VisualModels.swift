import Foundation

public struct ImageRegion: Codable, Equatable, Sendable {
    public var x: Double, y: Double, width: Double, height: Double
    public static let full = ImageRegion(x:0,y:0,width:1,height:1)
    public init(x:Double,y:Double,width:Double,height:Double) { self.x=x;self.y=y;self.width=width;self.height=height }
    public var label:String { "x=\(x), y=\(y), ancho=\(width), alto=\(height)" }
}
public struct VisualSample: Codable, Equatable, Sendable {
    public var region:ImageRegion
    public var bits:UInt64
    public init(region:ImageRegion,bits:UInt64) { self.region=region;self.bits=bits }
    private enum CodingKeys:String,CodingKey { case region,bitsHex }
    public init(from decoder:any Decoder) throws {
        let values=try decoder.container(keyedBy:CodingKeys.self)
        region=try values.decode(ImageRegion.self,forKey:.region)
        let hex=try values.decode(String.self,forKey:.bitsHex)
        guard hex.count==16,let bits=UInt64(hex,radix:16),bits>>63 == 0 else { throw AstarothError.integrity }
        self.bits=bits
    }
    public func encode(to encoder:any Encoder) throws {
        var values=encoder.container(keyedBy:CodingKeys.self)
        try values.encode(region,forKey:.region);try values.encode(String(format:"%016llx",bits),forKey:.bitsHex)
    }
}
public struct VisualImageRecord: Codable, Equatable, Sendable {
    public var resource:Resource
    public var width:Int?, height:Int?
    public var samples:[VisualSample]
    public var issue:String?
    public init(resource:Resource,width:Int?=nil,height:Int?=nil,samples:[VisualSample]=[],issue:String?=nil) {
        self.resource=resource;self.width=width;self.height=height;self.samples=samples;self.issue=issue
    }
}
public struct VisualIndex: Codable, Equatable, Sendable {
    public var documentID:UUID
    public var documentHash:String
    public var images:[VisualImageRecord]
    public var extractionIssues:[String]
    public var totalResources:Int
    public var omitted:Int { max(0,totalResources-images.count) }
    public init(document:DocumentSnapshot,images:[VisualImageRecord]) {
        documentID=document.id;documentHash=document.sha256;self.images=images;extractionIssues=document.parsed.issues.filter { $0 == ExtractionIssue.missingResource };totalResources=document.parsed.resources.count
    }
}
public struct VisualMatch: Codable, Equatable, Identifiable, Sendable {
    public var left:Resource, right:Resource
    public var exactBytes:Bool
    public var distance:Int?
    public var regionSide:String
    public var region:ImageRegion
    public var id:String { Hashing.sha256(Data(("visual-dct-1|"+left.part+left.sha256+right.part+right.sha256).utf8)) }
    public init(left:Resource,right:Resource,exactBytes:Bool,distance:Int?,regionSide:String,region:ImageRegion) {
        self.left=left;self.right=right;self.exactBytes=exactBytes;self.distance=distance;self.regionSide=regionSide;self.region=region
    }
}
public struct VisualReport: Codable, Equatable, Sendable {
    public var method="visual-dct-1"
    public var left:VisualIndex, right:VisualIndex
    public var matches:[VisualMatch]
    public var omittedMatches:Int
    public var threshold=10
    public var partial:Bool { !left.extractionIssues.isEmpty || !right.extractionIssues.isEmpty || left.omitted>0 || right.omitted>0 || omittedMatches>0 || (left.images+right.images).contains { $0.issue != nil } }
    public static let limits="Hasta 32 recursos por lado y 256 candidatos. Primer fotograma raster, orientación normalizada, transparencia sobre blanco y miniatura de 256 píxeles. Firma DCT de 63 bits; candidato si distancia <= 10. Se contrasta imagen completa contra imagen completa y regiones fijas del otro lado. No cubre cualquier recorte, rotación o cambio de color. No es probabilidad ni atribución de autoría; confirma con los originales."
    public init(left:VisualIndex,right:VisualIndex,matches:[VisualMatch],omittedMatches:Int) { self.left=left;self.right=right;self.matches=matches;self.omittedMatches=omittedMatches }
}
