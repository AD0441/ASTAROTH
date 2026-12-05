import Foundation
import CoreGraphics
import CoreText
// Own synthetic content and fonts. No external document or personal metadata.
let folder=URL(fileURLWithPath:CommandLine.arguments.count>1 ? CommandLine.arguments[1]:"Tests/AstarothTests/Fixtures")
try FileManager.default.createDirectory(at:folder,withIntermediateDirectories:true)
let shared="El análisis local conserva los datos originales del documento."
let samples:[String:[String]]=["pdf-base":["Control sintético ASTAROTH 0.7\n"+shared,"Un segundo bloque explica el alcance de la revisión documental."],"pdf-copy":["Portada sintética de control","Control sintético ASTAROTH 0.7\n"+shared,"Un segundo bloque explica el alcance de la revisión documental."],"pdf-mixed":[shared,""],"pdf-empty":[""]]
for (name,pages) in samples {
 let output=NSMutableData();let consumer=CGDataConsumer(data:output)!;var box=CGRect(x:0,y:0,width:595,height:842)
 let context=CGContext(consumer:consumer,mediaBox:&box,[kCGPDFContextCreator:"ASTAROTH synthetic fixture"] as CFDictionary)!
 let font=CTFontCreateWithName("Helvetica" as CFString,13,nil)
 for text in pages {context.beginPDFPage(nil);for (index,line) in text.components(separatedBy:"\n").enumerated() {context.textPosition=CGPoint(x:45,y:780-index*24);let a=NSAttributedString(string:line,attributes:[NSAttributedString.Key(kCTFontAttributeName as String):font]);CTLineDraw(CTLineCreateWithAttributedString(a),context)};context.endPDFPage()}
 context.closePDF();try (output as Data).write(to:folder.appendingPathComponent(name+".pdf"))
}
print("Created four own synthetic PDF controls at",folder.path)
