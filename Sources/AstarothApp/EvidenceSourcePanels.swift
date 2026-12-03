import SwiftUI
import AstarothCore

struct EvidenceSourcePanels:View {
    let sources:[SourceEvidence]
    let workspace:Workspace
    private var pair:[SourceEvidence] {sources.filter {$0.side=="A" || $0.side=="B"}}
    var body:some View {
        VStack(alignment:.leading,spacing:12) {
            ViewThatFits(in:.horizontal) {
                HStack(alignment:.top,spacing:20) {ForEach(pair,id:\.side) {source in EvidenceSourcePanel(source:source,workspace:workspace).frame(minWidth:250,idealWidth:300,maxWidth:.infinity,alignment:.leading)}}
                VStack(alignment:.leading,spacing:16) {ForEach(pair,id:\.side) {source in EvidenceSourcePanel(source:source,workspace:workspace)}}
            }
            ForEach(sources.filter {$0.side != "A" && $0.side != "B"},id:\.side) {source in
                DisclosureGroup("Referencia común") {EvidenceSourcePanel(source:source,workspace:workspace)}
            }
        }
    }
}
struct EvidenceSourcePanel:View {
    let source:SourceEvidence
    let workspace:Workspace
    private var document:DocumentSnapshot? {
        let value=source.side=="A" ? workspace.leftDocument:source.side=="B" ? workspace.rightDocument:workspace.reference
        return value?.sha256==source.sha256 ? value:nil
    }
    private func caption(_ location:Location)->String {
        if location.path.contains("!"),let delimiter=location.path.range(of:" · /{",options:.backwards) {return String(location.path[..<delimiter.lowerBound])}
        return location.part+(location.tokenStart.map {" · palabra \($0+1)"} ?? "")
    }
    var body:some View {
        VStack(alignment:.leading,spacing:8) {
            Text(source.side+" · "+(document?.name ?? "Fuente adquirida")).font(.headline).textSelection(.enabled)
            if let occurrences=source.occurrences {
                ForEach(occurrences) {occurrence in
                    VStack(alignment:.leading,spacing:4) {
                        Text(caption(occurrence.location)).font(.caption).fontWeight(.medium)
                        PagedEvidenceText(value:occurrence.value)
                        Button("Abrir esta celda") {workspace.showSource(source,at:occurrence.location)}.buttonStyle(.link)
                    }
                }
            } else {PagedEvidenceText(value:source.value)}
            if source.occurrences==nil {
                ForEach(source.locations,id:\.self) {location in Button("Origen · "+caption(location)) {workspace.showSource(source,at:location)}.buttonStyle(.link).help(location.label)}
            }
            DisclosureGroup("Procedencia técnica") {
                VStack(alignment:.leading,spacing:6) {
                    Text("SHA-256 "+source.sha256).font(.system(.caption,design:.monospaced)).textSelection(.enabled)
                    if source.occurrences != nil {PagedEvidenceText(value:source.value)}
                    ForEach(source.locations,id:\.self) {location in Button {workspace.showSource(source,at:location)} label:{Text(location.label).font(.caption)}.buttonStyle(.link)}
                }.padding(.vertical,6)
            }
        }.frame(maxWidth:.infinity,alignment:.leading).foregroundStyle(.primary)
    }
}
