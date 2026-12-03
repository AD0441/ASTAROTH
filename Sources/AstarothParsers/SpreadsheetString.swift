import Foundation
import AstarothCore
enum SpreadsheetString {
    static func decoded(_ value:String) throws -> String {
        let units=Array(value.utf16)
        var output:[UInt16]=[];output.reserveCapacity(units.count)
        var index=0
        while index<units.count {
            if index+6<units.count,units[index]==95,units[index+1]==120,units[index+6]==95 {
                let hex=String(decoding:units[(index+2)..<(index+6)],as:UTF16.self)
                if let code=UInt16(hex,radix:16) { output.append(code);index += 7;continue }
            }
            output.append(units[index]);index += 1
        }
        var position=0
        while position<output.count {
            let unit=output[position]
            if (0xD800...0xDBFF).contains(unit) {
                guard position+1<output.count,(0xDC00...0xDFFF).contains(output[position+1]) else { throw AstarothError.invalid("escape Unicode XLSX sin pareja") }
                position += 2
            } else {
                guard !(0xDC00...0xDFFF).contains(unit) else { throw AstarothError.invalid("escape Unicode XLSX sin pareja") }
                position += 1
            }
        }
        return String(decoding:output,as:UTF16.self)
    }
}
