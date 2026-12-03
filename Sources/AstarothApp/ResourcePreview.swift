import SwiftUI
import AppKit
import AstarothCore
import AstarothParsers

struct ResourcePreview: View {
    let document:DocumentSnapshot
    let resource:Resource
    @State private var image:NSImage?
    @State private var dimensions=""
    @State private var failure:String?
    var body: some View {
        VStack(alignment:.leading,spacing:5) {
            if let image { Image(nsImage:image).resizable().scaledToFit().frame(maxWidth:200,maxHeight:120).accessibilityLabel("Miniatura del recurso " + resource.part); Text(dimensions).font(.caption).foregroundStyle(.secondary) }
            else if failure != nil { Label("Miniatura no disponible",systemImage:"photo").font(.caption).foregroundStyle(.secondary).help(failure ?? "") }
            else { ProgressView().controlSize(.small).accessibilityLabel("Preparando miniatura") }
        }.task(id:document.sha256+resource.part) {
            do {
                let preview=try await ThumbnailService.shared.load(document,resource:resource)
                try Task.checkCancellation(); image=NSImage(data:preview.png); dimensions="\(preview.width) × \(preview.height) píxeles · primer fotograma"
            } catch is CancellationError {} catch { failure=error.localizedDescription }
        }
    }
}
