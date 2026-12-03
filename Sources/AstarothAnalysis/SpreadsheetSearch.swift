import Foundation
import AstarothCore
public enum SpreadsheetSearch {
    @concurrent public static func cells(_ cells:[SpreadsheetCell],query:String) async throws -> (shown:[SpreadsheetCell],total:Int) {
        let query=String(query.prefix(120));var shown:[SpreadsheetCell]=[],total=0
        for cell in cells {
            try Task.checkCancellation()
            if query.isEmpty || cell.address.localizedCaseInsensitiveContains(query) || (cell.value?.localizedCaseInsensitiveContains(query) == true) || (cell.formula?.localizedCaseInsensitiveContains(query) == true) {
                total += 1;if shown.count<1000 { shown.append(cell) }
            }
        }
        return (shown,total)
    }
}
