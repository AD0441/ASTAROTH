import Foundation
import AstarothCore

struct RangeSourceKey:Hashable,Sendable {
    let leftID:UUID,rightID:UUID
    let leftHash:String,rightHash:String
    let left:SpreadsheetSelection,right:SpreadsheetSelection
}
struct LoadedRangeSources:Sendable {
    let key:RangeSourceKey
    let left:[String:SpreadsheetCell],right:[String:SpreadsheetCell]
}
enum RangeSourceLoadState {
    case idle,loading(RangeSourceKey),loaded(LoadedRangeSources),failed(RangeSourceKey,String)
    func sources(for key:RangeSourceKey?)->LoadedRangeSources? {
        guard case .loaded(let data)=self,data.key==key else {return nil}
        return data
    }
    func error(for key:RangeSourceKey?)->String? {
        guard case .failed(let failedKey,let message)=self,failedKey==key else {return nil}
        return message
    }
}
struct RangeLoadRequest:Hashable {
    let key:RangeSourceKey?
    let retry:UUID
}
