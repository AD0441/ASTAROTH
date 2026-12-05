import SwiftUI
import AstarothAnalysis
import AstarothCore

@main struct AstarothApp: App {
    @State private var workspace = Workspace()
    @NSApplicationDelegateAdaptor(AstarothApplicationDelegate.self) private var appDelegate
    @Environment(\.openWindow) private var openWindow
    @AppStorage("appearance") private var appearance = "system"
    init() { NSApplication.shared.setActivationPolicy(.regular) }
    var body: some Scene {
        Window("ASTAROTH", id: "workspace") {
            WorkspaceView(workspace: workspace)
                .preferredColorScheme(appearance == "dark" ? .dark : appearance == "light" ? .light : nil)
                .frame(minWidth: 940, minHeight: 640)
                .background(WindowClosingGuard(workspace: workspace).frame(width: 0, height: 0))
                .onAppear {
                    let action = openWindow
                    appDelegate.presentWorkspace = { action(id: "workspace") }
                    appDelegate.workspace = workspace
                    NSApp.activate(ignoringOtherApps: true)
                }
        }
        .defaultSize(width: 1240, height: 820)
        .windowResizability(.contentMinSize)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Nuevo proyecto") { openWindow(id: "workspace"); workspace.newProject() }.keyboardShortcut("n").disabled(workspace.busy != nil)
                Button("Abrir proyecto…", action: workspace.open).keyboardShortcut("o").disabled(workspace.busy != nil)
            }
            CommandGroup(replacing: .saveItem) {
                Button("Guardar proyecto…", action: workspace.save).keyboardShortcut("s").disabled(workspace.busy != nil)
            }
            CommandGroup(after: .sidebar) {
                Divider()
                ForEach(WorkspaceSection.allCases) { section in
                    Button(LocalizedStringKey(section.rawValue)) { workspace.section = section }
                }
            }
            CommandMenu("Análisis") {
                Button("Incorporar documentos…") { workspace.chooseDocuments(role: .subject) }.keyboardShortcut("i").disabled(workspace.busy != nil || workspace.subjects.count >= CorpusBudget.subjects)
                Button("Incorporar referencia…") { workspace.chooseDocuments(role: .reference) }.disabled(workspace.busy != nil || workspace.reference != nil)
                Button("Calcular matriz", action: workspace.analyzeCorpus).disabled(workspace.subjects.count < 2 || workspace.busy != nil)
                Button("Comparar", action: workspace.compare).keyboardShortcut("r").disabled(workspace.canCompare == false)
                Divider()
                Button("Informe PDF…") { workspace.export("pdf") }.disabled(!workspace.hasExport || workspace.busy != nil)
                Button("Exportar JSON…") { workspace.export("json") }.disabled(!workspace.hasExport || workspace.busy != nil)
                Button("Exportar CSV…") { workspace.export("csv") }.disabled(!workspace.hasExport || workspace.busy != nil)
                Divider()
                ForEach(ReviewProjection.dimensions(for:workspace.leftDocument?.parsed)) { dimension in
                    Button("Ver " + dimension.title) { workspace.review(dimension) }.disabled(workspace.comparison == nil)
                }
                Button("Cancelar operación", action: workspace.cancel).keyboardShortcut(".").disabled(workspace.busy == nil)
            }
        }
        Settings { PreferencesView().frame(width: 440, height: 280) }
    }
}
struct PreferencesView: View {
    @AppStorage("appearance") private var appearance = "system"
    @AppStorage("reviewerName") private var reviewerName = "Revisor local"
    var body: some View {
        Form {
            TextField("Nombre del revisor", text: $reviewerName)
            Picker("Apariencia", selection: $appearance) {
                Text("Sistema").tag("system"); Text("Claro").tag("light"); Text("Oscuro").tag("dark")
            }
            Text("Los documentos se procesan exclusivamente en este Mac. No se utilizan servicios externos ni IA en el análisis.")
                .font(.callout).foregroundStyle(.secondary)
            Text("ASTAROTH 0.7.0 · build 8").font(.caption).foregroundStyle(.secondary)
        }.padding(24)
    }
}
