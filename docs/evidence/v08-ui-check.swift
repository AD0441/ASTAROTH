import AppKit
import ApplicationServices
let bid="cl.sebastianpasten.astaroth.qa.v08"
guard let running=NSWorkspace.shared.runningApplications.first(where:{$0.bundleIdentifier==bid && $0.bundleURL?.path=="/private/tmp/astaroth-qa-v08/Astaroth.app"}) else {print("NO_QA");exit(2)}
let pid=running.processIdentifier,app=AXUIElementCreateApplication(running.processIdentifier)
func attr(_ e:AXUIElement,_ name:String)->CFTypeRef? {var v:CFTypeRef?;AXUIElementCopyAttributeValue(e,name as CFString,&v);return v}
func string(_ e:AXUIElement,_ name:String)->String {attr(e,name) as? String ?? ""}
func settle(_ seconds:Double=0.5) {RunLoop.current.run(until:Date().addingTimeInterval(seconds))}
let locked=(CGSessionCopyCurrentDictionary() as? [String:Any])?["CGSSessionScreenIsLocked"] as? Bool ?? false
guard !locked else {print("SESSION_LOCKED");exit(8)}
running.unhide();running.activate(options:[.activateAllWindows,.activateIgnoringOtherApps]);AXUIElementSetAttributeValue(app,kAXFrontmostAttribute as CFString,kCFBooleanTrue);settle()
func ownWindow() -> AXUIElement? {
 ((attr(app,kAXWindowsAttribute) as? [AXUIElement]) ?? []).first { let title=string($0,kAXTitleAttribute);return title.contains("sintétic") || title.contains("ASTAROTH") || title=="Proyecto sin título" }
}
for _ in 0..<8 { if ownWindow() != nil { break };settle(0.3) }
guard let window=ownWindow() else {print("NO_SYNTHETIC_WINDOW");exit(3)}
var visited:[AXUIElement]=[]
func walk(_ e:AXUIElement,_ depth:Int=0)->[AXUIElement] {guard depth<42,visited.count<8000,!visited.contains(where:{CFEqual($0,e)}) else{return []};visited.append(e);return [e]+((attr(e,kAXChildrenAttribute) as? [AXUIElement]) ?? []).flatMap {walk($0,depth+1)}}
let elements=walk(app),args=Array(CommandLine.arguments.dropFirst()),mode=args.first ?? "dump"
if mode=="place",args.count>=3 {
 var point=CGPoint(x:30,y:40),size=CGSize(width:Double(args[1])!,height:Double(args[2])!)
 print("PLACE",AXUIElementSetAttributeValue(window,kAXPositionAttribute as CFString,AXValueCreate(.cgPoint,&point)!).rawValue,AXUIElementSetAttributeValue(window,kAXSizeAttribute as CFString,AXValueCreate(.cgSize,&size)!).rawValue)
 AXUIElementPerformAction(window,kAXRaiseAction as CFString);settle(0.8)
} else if mode=="press",args.count>=2 {
 let roles=[kAXButtonRole,kAXRadioButtonRole,kAXCheckBoxRole,kAXMenuItemRole,kAXMenuBarItemRole,kAXPopUpButtonRole,"AXMenuButton","AXLink","AXDisclosureTriangle"]
 guard let e=elements.first(where:{roles.contains(string($0,kAXRoleAttribute)) && [string($0,kAXTitleAttribute),string($0,kAXDescriptionAttribute)].contains(args[1])}) else {print("MISSING",args[1]);exit(4)}
 print("PRESS",args[1],AXUIElementPerformAction(e,kAXPressAction as CFString).rawValue);settle(0.6)
} else if mode=="row",args.count>=2 {
 guard var e=elements.first(where:{[string($0,kAXTitleAttribute),string($0,kAXValueAttribute),string($0,kAXDescriptionAttribute)].contains(args[1])}) else {print("MISSING_ROW",args[1]);exit(4)}
 for _ in 0..<10 {
  if string(e,kAXRoleAttribute)==kAXRowRole {print("ROW",args[1],AXUIElementSetAttributeValue(e,kAXSelectedAttribute as CFString,kCFBooleanTrue).rawValue);break}
  guard let p=attr(e,kAXParentAttribute),CFGetTypeID(p)==AXUIElementGetTypeID() else {break};e=unsafeBitCast(p,to:AXUIElement.self)
 };settle(0.8)
} else if mode=="input",args.count>=3 {
 guard let e=elements.first(where:{[kAXTextFieldRole,kAXTextAreaRole].contains(string($0,kAXRoleAttribute)) && [string($0,kAXDescriptionAttribute),string($0,kAXTitleAttribute),string($0,kAXPlaceholderValueAttribute)].contains(args[1])}) else {print("MISSING_FIELD",args[1]);exit(4)}
 print("INPUT",AXUIElementSetAttributeValue(e,kAXValueAttribute as CFString,args[2] as CFString).rawValue);settle()
} else if mode=="bounds", args.count>=2 {
 func rect(_ e: AXUIElement) -> CGRect? {
  guard let p=attr(e,kAXPositionAttribute),let z=attr(e,kAXSizeAttribute),CFGetTypeID(p)==AXValueGetTypeID(),CFGetTypeID(z)==AXValueGetTypeID() else{return nil}
  var point=CGPoint.zero,size=CGSize.zero
  AXValueGetValue(unsafeBitCast(p,to:AXValue.self),.cgPoint,&point);AXValueGetValue(unsafeBitCast(z,to:AXValue.self),.cgSize,&size)
  return CGRect(origin:point,size:size)
 }
 guard let frame=rect(window) else {exit(6)}
 var failed=false
 for name in ["ASTAROTH","Proyecto","Matriz","Exportar informe",args[1]] {
  let e=elements.first { [kAXStaticTextRole,kAXButtonRole].contains(string($0,kAXRoleAttribute)) && [string($0,kAXTitleAttribute),string($0,kAXValueAttribute),string($0,kAXDescriptionAttribute)].contains(name) }
  guard let e,let box=rect(e) else {print("MISSING_BOUND",name);failed=true;continue}
  let inside=box.minY>=frame.minY+28 && box.maxY<=frame.maxY+1 && box.minX>=frame.minX && box.maxX<=frame.maxX+1
  print(inside ? "PASS_BOUND":"FAIL_BOUND",name,box,frame);if !inside {failed=true}
 }
 if failed {exit(6)}
} else {
 for e in elements {let role=string(e,kAXRoleAttribute);if [kAXStaticTextRole,kAXButtonRole,kAXRadioButtonRole,kAXCheckBoxRole,kAXTextFieldRole,kAXTextAreaRole,kAXMenuItemRole,kAXPopUpButtonRole,"AXMenuButton","AXLink","AXDisclosureTriangle"].contains(role){print(role,"|",string(e,kAXTitleAttribute),"|",string(e,kAXDescriptionAttribute),"|",String(string(e,kAXValueAttribute).prefix(130)),"|",string(e,kAXPlaceholderValueAttribute))}}
}
if let output=args.first(where:{$0.hasSuffix(".png")}) {
 settle(0.6)
 let owned=(CGWindowListCopyWindowInfo([.optionAll,.excludeDesktopElements],kCGNullWindowID) as? [[String:Any]] ?? []).filter {($0[kCGWindowOwnerPID as String] as? Int)==Int(pid) && ($0[kCGWindowLayer as String] as? Int)==0}
 let popup=output.contains("help") ? owned.first(where:{let b=$0[kCGWindowBounds as String] as? [String:Any];return ($0[kCGWindowIsOnscreen as String] as? Bool)==true && (b?["Width"] as? Double ?? 0)>200 && (b?["Width"] as? Double ?? 1000)<600 && (b?["Height"] as? Double ?? 0)>100}):nil
 let main=owned.first(where:{let b=$0[kCGWindowBounds as String] as? [String:Any];return (b?["Width"] as? Double ?? 0)>700 && (b?["Height"] as? Double ?? 0)>500})
 guard let target=popup ?? main,let id=target[kCGWindowNumber as String] as? Int else {print("NO_CAPTURE");exit(5)}
 let task=Process();task.executableURL=URL(fileURLWithPath:"/usr/sbin/screencapture");task.arguments=["-x"] + (output.contains("hero-repro") ? ["-o"] : []) + ["-l",String(id),output];try task.run();task.waitUntilExit();print("CAPTURE",id,task.terminationStatus,target[kCGWindowBounds as String] ?? "")
}
