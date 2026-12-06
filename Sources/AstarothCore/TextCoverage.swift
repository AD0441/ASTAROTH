import Foundation

public struct WordCoverage: Codable, Equatable, Sendable {
    public var unavailableReason:String?
    public var adjustedUnavailableReason:String?
    public var words:Int
    public var wordsInGroups:Int
    public var sharedWords:Int
    public var referenceWords:Int?
    public var sharedOutsideReference:Int?
    public var score:Double? { wordsInGroups==0 || unavailableReason != nil ? nil:Double(sharedWords)/Double(words) }
    public var adjustedDenominator:Int? { referenceWords.map { words-$0 } }
    public var adjustedScore:Double? {
        guard unavailableReason == nil,adjustedUnavailableReason == nil,wordsInGroups>0,let sharedOutsideReference,let adjustedDenominator,adjustedDenominator>0 else {return nil}
        return Double(sharedOutsideReference)/Double(adjustedDenominator)
    }
    public init(words:Int,wordsInGroups:Int,sharedWords:Int,referenceWords:Int?,sharedOutsideReference:Int?) {
        self.words=words;self.wordsInGroups=wordsInGroups;self.sharedWords=sharedWords;self.referenceWords=referenceWords;self.sharedOutsideReference=sharedOutsideReference
    }
}
public struct TextCoverageReport: Codable, Equatable, Sendable {
    public var method="word-coverage-1"
    public var leftHash:String,rightHash:String
    public var referenceHash:String?
    public var left:WordCoverage,right:WordCoverage
    public init(leftHash:String,rightHash:String,referenceHash:String?,left:WordCoverage,right:WordCoverage) {
        self.leftHash=leftHash;self.rightHash=rightHash;self.referenceHash=referenceHash;self.left=left;self.right=right
    }
}
