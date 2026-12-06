import SwiftUI

// macOS 14 SwiftUI scenes do not expose an async veto for close/quit.
// SwiftUI owns the window; this proxy intercepts close and forwards its other delegate messages.
final class AstarothApplicationDelegate: NSObject, NSApplicationDelegate {
    weak var workspace: Workspace? { didSet { deliverPendingFiles() } }
    var presentWorkspace: (() -> Void)?
    private var pendingFiles: [URL] = []
    func application(_ application: NSApplication, open urls: [URL]) {
        pendingFiles.append(contentsOf: urls)
        deliverPendingFiles()
    }
    private func deliverPendingFiles() {
        guard let workspace, pendingFiles.isEmpty == false else { return }
        let urls = pendingFiles; pendingFiles.removeAll()
        presentWorkspace?()
        if urls.allSatisfy({ ["docx","pdf","xlsx"].contains($0.pathExtension.lowercased()) }) {
            workspace.importDocuments(urls, role: .subject)
        } else if urls.count == 1, let url = urls.first { workspace.openURL(url) }
        else { workspace.errorMessage = "Abre un proyecto a la vez, o selecciona hasta 40 DOCX, PDF o XLSX." }
    }
    private var termination: Task<Void, Never>?
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard let workspace else { return .terminateNow }
        guard termination == nil else { return .terminateCancel }
        termination = Task { [weak self] in
            let allowed = await workspace.approveClosing()
            self?.termination = nil
            sender.reply(toApplicationShouldTerminate: allowed)
        }
        return .terminateLater
    }
}
struct WindowClosingGuard: NSViewRepresentable {
    let workspace: Workspace
    func makeCoordinator() -> Coordinator { Coordinator(workspace: workspace) }
    func makeNSView(context: Context) -> Anchor {
        let view = Anchor(); view.coordinator = context.coordinator; return view
    }
    func updateNSView(_ view: Anchor, context: Context) { context.coordinator.install(on: view.window) }
    static func dismantleNSView(_ view: Anchor, coordinator: Coordinator) { coordinator.restore() }
    final class Anchor: NSView {
        var coordinator: Coordinator?
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            Task { @MainActor [weak self] in guard let self else { return }; coordinator?.install(on: window) }
        }
    }
    nonisolated final class Coordinator: NSObject, NSWindowDelegate {
        let workspace: Workspace
        weak var original: (any NSWindowDelegate)?
        weak var window: NSWindow?
        private var approval: Task<Void, Never>?
        private var approved = false
        @MainActor init(workspace: Workspace) { self.workspace = workspace }
        @MainActor func install(on window: NSWindow?) {
            guard let window, window.delegate !== self else { return }
            self.window = window; original = window.delegate; window.delegate = self
        }
        @MainActor func restore() { if window?.delegate === self { window?.delegate = original } }
        @MainActor func windowShouldClose(_ sender: NSWindow) -> Bool {
            if approved { return original?.windowShouldClose?(sender) ?? true }
            guard approval == nil else { return false }
            approval = Task { [weak self, weak sender] in
                guard let self, let sender else { return }
                let allowed = await workspace.approveClosing()
                approval = nil
                if allowed { approved = true; sender.performClose(nil); approved = false }
            }
            return false
        }
        @MainActor func windowWillClose(_ notification: Notification) {
            original?.windowWillClose?(notification)
            if approved { workspace.clearClosedProject() }
        }
        // Non-Sendable Objective-C proxy remains owned by its main-actor NSView.
        // AppKit window delegate queries must occur on the main actor; assert this at the ObjC boundary.
        nonisolated override func responds(to selector: Selector!) -> Bool {
            if super.responds(to: selector) { return true }
            MainActor.preconditionIsolated()
            return original?.responds(to: selector) ?? false
        }
        nonisolated override func forwardingTarget(for selector: Selector!) -> Any? {
            MainActor.preconditionIsolated()
            return original
        }
    }
}
