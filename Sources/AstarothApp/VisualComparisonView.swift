import SwiftUI
import AstarothCore

struct ResourceComparison: View {
    @Bindable var workspace:Workspace
    let left:DocumentSnapshot
    let right:DocumentSnapshot
    var body:some View {
        VStack(alignment:.leading,spacing:12) {
            HStack {
                Picker("Revisión de recursos",selection:$workspace.visualMode) {
                    Text("Mismos bytes").tag(false)
                    Text("Parecido visual").tag(true)
                }.pickerStyle(.segmented).frame(maxWidth:340)
                HelpButton(topic:workspace.visualMode ? .visual:.resources)
                Spacer()
                if workspace.visualMode {
                    Button(workspace.visualReport == nil ? "Buscar versiones de imágenes":"Repetir búsqueda",action:workspace.analyzeVisual).disabled(!workspace.canCompare)
                }
            }.padding(.horizontal,20).padding(.top,16)
            if workspace.visualMode { VisualComparisonView(workspace:workspace,left:left,right:right) }
            else { ExactResourceComparison(workspace:workspace,left:left,right:right) }
        }
    }
}
struct VisualComparisonView: View {
    @Bindable var workspace:Workspace
    let left:DocumentSnapshot
    let right:DocumentSnapshot
    private var report:VisualReport? { workspace.visualReport }
    private var selected:VisualMatch? {
        if let id=workspace.selectedVisualID { return report?.matches.first { $0.id == id } }
        return report?.matches.first
    }
    private var selection:Binding<String?> { Binding(get:{ workspace.selectedVisualID ?? selected?.id },set:{ value in
        if workspace.commitReviewDraft() { workspace.selectedVisualID=value;workspace.reviewDraft=nil }
    }) }
    var body:some View {
        if let report {
            VStack(alignment:.leading,spacing:12) {
                VStack(alignment:.leading,spacing:6) {
                    Text("\(report.matches.count) \(report.matches.count == 1 ? "candidato":"candidatos") · A \(report.left.images.count)/\(report.left.totalResources) recursos · B \(report.right.images.count)/\(report.right.totalResources) recursos").font(.headline)
                    Text(report.partial ? "Cobertura parcial. Revisa los recursos no disponibles y los límites de la búsqueda.":"Búsqueda terminada dentro del presupuesto declarado. Confirma los candidatos con los originales.").font(.callout)
                    DisclosureGroup("Cobertura y límites") {
                        Text(VisualReport.limits).font(.callout).textSelection(.enabled)
                        if report.omittedMatches>0 { Text("\(report.omittedMatches) candidatos omitidos por el límite de 256.") }
                        ForEach([report.left,report.right],id:\.documentID) { index in
                            ForEach(index.extractionIssues,id:\.self) { Text("Incidencia de extracción \(index.documentID == left.id ? "A":"B"): "+$0).font(.caption) }
                            if index.omitted>0 { Text("\(index.documentID == left.id ? "A":"B"): \(index.omitted) recursos fuera del presupuesto de 32.") }
                            ForEach(index.images.filter { $0.issue != nil },id:\.resource.part) { image in
                                Text("\(index.documentID == left.id ? "A":"B") · \(image.resource.part): \(image.issue ?? "")").font(.caption)
                            }
                        }
                    }
                }.padding(.horizontal,20)
                if report.matches.isEmpty {
                    ContentUnavailableView("Sin candidatos visuales",systemImage:"photo.on.rectangle",description:Text("No se encontraron candidatos dentro de la cobertura declarada. Esto no descarta una relación entre las imágenes."))
                } else {
                    HSplitView {
                        List(report.matches,selection:selection) { match in
                            VStack(alignment:.leading,spacing:5) {
                                Text(match.exactBytes ? "Mismos bytes":"Distancia \(match.distance ?? 0) de 63 bits").fontWeight(.medium)
                                Text("A · "+URL(fileURLWithPath:match.left.part).lastPathComponent)
                                Text("B · "+URL(fileURLWithPath:match.right.part).lastPathComponent)
                            }.font(.callout).padding(.vertical,6).tag(match.id)
                        }.frame(minWidth:170,idealWidth:210,maxWidth:260).accessibilityLabel("Candidatos visuales")
                        if let selected { detail(selected).frame(minWidth:360) }
                        else { ContentUnavailableView("Candidato histórico no disponible",systemImage:"photo",description:Text("La búsqueda actual no conserva este candidato. Selecciona otro para revisarlo; la anotación anterior permanece en el cuaderno.")).frame(minWidth:360) }
                    }
                }
            }.foregroundStyle(.primary)
        } else {
            ContentUnavailableView {
                Label("Busca posibles versiones de una imagen",systemImage:"photo.on.rectangle.angled")
            } description: {
                Text("Contrasta imágenes incorporadas con cambios de tamaño, compresión o algunos recortes. La búsqueda es local y conserva los originales.")
            } actions: {
                Button("Buscar versiones de imágenes",action:workspace.analyzeVisual).disabled(!workspace.canCompare)
            }
        }
    }
    private func detail(_ match:VisualMatch)->some View {
        ScrollView {
            VStack(alignment:.leading,spacing:16) {
                Text(match.exactBytes ? "Identidad exacta del recurso":"Candidato para revisión visual").font(.title2).fontWeight(.semibold)
                Text(match.exactBytes ? "Ambos recursos tienen el mismo SHA-256. Esto no identifica a su autor.":"Distancia \(match.distance ?? 0) de 63 bits. Un valor menor indica mayor parecido según este método; no es un porcentaje de copia.")
                HStack(alignment:.top,spacing:20) {
                    source("A",document:left,resource:match.left,region:match.regionSide == "A" ? match.region:.full)
                    source("B",document:right,resource:match.right,region:match.regionSide == "B" ? match.region:.full)
                }
                if match.region != .full { Text("El marco indica una región fija que se probó en \(match.regionSide), no el borde exacto de un recorte detectado. Coordenadas normalizadas: "+match.region.label).font(.caption).textSelection(.enabled) }
                Divider()
                if let context=workspace.makeReviewContext("visual:"+match.id,title:"Imágenes · "+URL(fileURLWithPath:match.left.part).lastPathComponent+" / "+URL(fileURLWithPath:match.right.part).lastPathComponent) {
                    AnnotationEditor(workspace:workspace,context:context)
                }
            }.padding(20).textSelection(.enabled)
        }
    }
    private func source(_ side:String,document:DocumentSnapshot,resource:Resource,region:ImageRegion)->some View {
        VStack(alignment:.leading,spacing:9) {
            Text(side+" · "+document.name).font(.headline).lineLimit(3)
            ResourcePreview(document:document,resource:resource,region:region).id(document.sha256+resource.part+resource.sha256)
            Button("Abrir origen "+side) { workspace.sourceSelection=SourceSelection(document:document,location:Location(resource.part,"/(bytes)")) }
            Text(resource.part).font(.caption)
            Text("SHA-256: "+resource.sha256).font(.system(.caption,design:.monospaced)).fixedSize(horizontal:false,vertical:true)
        }.frame(maxWidth:.infinity,alignment:.topLeading)
    }
}
