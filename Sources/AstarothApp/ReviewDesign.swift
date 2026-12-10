import SwiftUI
import AstarothCore

/// Shared desktop surfaces; semantic colors follow the user's appearance and contrast settings.
enum ReviewStyle {
    static let canvas = Color(nsColor: .windowBackgroundColor)
    static let paper = Color(nsColor: .textBackgroundColor)
    static let line = Color(nsColor: .separatorColor).opacity(0.55)
}
struct ReviewPanel: ViewModifier {
    func body(content: Content) -> some View {
        content.background(ReviewStyle.paper, in: RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(ReviewStyle.line, lineWidth: 0.7))
    }
}
extension View {
    func reviewPanel() -> some View { modifier(ReviewPanel()) }
}
struct ReviewPageHeader<Actions: View>: View {
    let title: String
    let subtitle: String
    let topic: HelpTopic
    @ViewBuilder var actions: Actions
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(title).font(.system(size: 23, weight: .semibold))
                HelpButton(topic: topic)
                Spacer(minLength: 12)
                actions
            }
            Text(subtitle).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
    }
}
struct ReviewSectionTitle: View {
    let title: String
    let detail: String
    var body: some View {
        HStack {
            Text(title).font(.headline)
            Spacer()
            Text(detail).font(.caption).monospacedDigit().foregroundStyle(.secondary)
        }
    }
}
struct DocumentFormatIcon: View {
    let format: String
    var body: some View {
        Image(systemName: format == "XLSX" ? "tablecells" : format == "PDF" ? "doc.richtext" : "doc.text")
            .font(.system(size: 22, weight: .regular)).foregroundStyle(.tint)
            .frame(width: 30).accessibilityHidden(true)
    }
}
struct ReviewNotice: View {
    let text: String
    var body: some View {
        Label(text, systemImage: "info.circle").font(.caption).foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}
