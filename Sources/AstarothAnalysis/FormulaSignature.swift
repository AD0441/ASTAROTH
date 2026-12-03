import Foundation
import AstarothCore

/// A bounded lexical signature of local A1 references; never evaluates a formula.
public enum FormulaSignature {
    public static func local(_ formula:String,at address:String)->String? {
        guard formula.utf8.count<=4096,let origin=CellAddress(address),formula.unicodeScalars.allSatisfy({$0.value<128}) else { return nil }
        var text=formula
        if text.first=="=" { text.removeFirst() }
        let input=Array(text.utf8),length=input.count
        var index=0,tokens:[String]=[],balance=0,previousAtom=false
        func letter(_ byte:UInt8)->Bool { (65...90).contains(byte) || (97...122).contains(byte) }
        func digit(_ byte:UInt8)->Bool { (48...57).contains(byte) }
        while index<length {
            let ch=input[index]
            if [9,10,13,32].contains(ch) { index += 1;continue }
            if [43,45,42,47,94,38,58,44,59,61,60,62,37].contains(ch) {
                tokens.append(String(UnicodeScalar(ch)));index += 1;previousAtom=false;continue
            }
            if ch==40 { balance += 1;tokens.append("(");index += 1;previousAtom=false;continue }
            if ch==41 { guard balance>0 else { return nil };balance -= 1;tokens.append(")");index += 1;previousAtom=true;continue }
            if digit(ch) || ch==46 {
                guard !previousAtom else { return nil }
                let start=index
                while index<length,digit(input[index]) { index += 1 }
                if index<length,input[index]==46 { index += 1;while index<length,digit(input[index]) { index += 1 } }
                if index<length,[69,101].contains(input[index]) {
                    index += 1;if index<length,[43,45].contains(input[index]) { index += 1 }
                    let digits=index;while index<length,digit(input[index]) { index += 1 };guard index>digits else { return nil }
                }
                let number=String(decoding:input[start..<index],as:UTF8.self)
                guard Double(number)?.isFinite == true else { return nil };tokens.append("N:"+number);previousAtom=true;continue
            }
            guard letter(ch) || ch==36 || ch==95 else { return nil }
            guard !previousAtom else { return nil }
            let start=index
            while index<length,(letter(input[index]) || digit(input[index]) || [36,95,46].contains(input[index])) { index += 1 }
            let word=String(decoding:input[start..<index],as:UTF8.self).uppercased()
            var look=index;while look<length,[9,10,13,32].contains(input[look]) { look += 1 }
            if look<length,input[look]==40,!word.contains("$") {
                tokens.append("F:"+word);previousAtom=false;continue
            }
            let clean=word.replacingOccurrences(of:"$",with:"")
            guard let cell=CellAddress(clean) else { return nil }
            // Dollars must occur only before the column and/or row.
            let pieces=word.split(whereSeparator:{$0.isNumber})
            let columnAbsolute=word.hasPrefix("$")
            let firstDigit=word.firstIndex(where:{$0.isNumber})!
            let prefix=String(word[..<firstDigit])
            let rowAbsolute=prefix.hasSuffix("$")
            let expected=(columnAbsolute ? "$":"")+prefix.replacingOccurrences(of:"$",with:"")+(rowAbsolute ? "$":"")+String(word[firstDigit...])
            guard expected==word,!pieces.isEmpty else { return nil }
            let row=rowAbsolute ? "R\(cell.row)":"R[\(cell.row-origin.row)]"
            let column=columnAbsolute ? "C\(cell.column)":"C[\(cell.column-origin.column)]"
            tokens.append(row+column);previousAtom=true
        }
        guard balance==0,!tokens.isEmpty else { return nil }
        return tokens.joined(separator:" ")
    }
}
