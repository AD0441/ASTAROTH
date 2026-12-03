import SwiftUI
import AppKit
import AstarothCore
import AstarothParsers

struct ResourcePreview: View {
    let document:DocumentSnapshot
    let resource:Resource
    var region:ImageRegion = .full
    @State private var image:NSImage?
    @State private var dimensions=""
    @State private var failure:String?
    var body: some View {
        VStack(alignment:.leading,spacing:5) {
            if let image { Image(nsImage:image).resizable().aspectRatio(image.size,contentMode:.fit)
                    .overlay { GeometryReader { geometry in
                        if region != .full {
                            Rectangle().stroke(.primary,style:StrokeStyle(lineWidth:2,dash:[5,3]))
                                .background(Color.accentColor.opacity(0.12))
                                .frame(width:geometry.size.width*region.width,height:geometry.size.height*region.height)
                                .offset(x:geometry.size.width*region.x,y:geometry.size.height*region.y)
                        }
                    } }.frame(maxWidth:300,maxHeight:200).accessibilityLabel("Miniatura del recurso " + resource.part); Text(dimensions).font(.caption).foregroundStyle(.primary) }
            else if failure != nil { Label("Miniatura no disponible",systemImage:"photo").font(.caption).foregroundStyle(.primary).help(failure ?? "") }
            else { ProgressView().controlSize(.small).accessibilityLabel("Preparando miniatura") }
        }.task(id:document.sha256+resource.part) {
            image=nil;dimensions="";failure=nil
            do {
                let preview=try await ThumbnailService.shared.load(document,resource:resource)
                try Task.checkCancellation(); image=NSImage(data:preview.png); dimensions="\(preview.width) × \(preview.height) píxeles · primer fotograma"
            } catch is CancellationError {} catch { image=nil;dimensions="";failure=error.localizedDescription }
        }
    }
}
