
import SwiftUI
import SceneKit

struct StudioEditorScreen: View {
    @ObservedObject var editor: EditorViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab = "Explorer"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Toolbar
                HStack {
                    Button {
                        editor.addPart()
                    } label: {
                        Label("Part", systemImage: "cube")
                    }

                    Spacer()

                    Button {
                        editor.deleteSelected()
                    } label: {
                        Image(systemName: "trash")
                    }
                    .disabled(editor.selectedObject == nil)
                }
                .padding()
                .background(.ultraThinMaterial)

                // 3D Workspace
                Workspace3DView(editor: editor)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                // Bottom panel tabs
                Picker("Panel", selection: $selectedTab) {
                    Text("Explorer").tag("Explorer")
                    Text("Properties").tag("Properties")
                }
                .pickerStyle(.segmented)
                .padding()

                Group {
                    if selectedTab == "Explorer" {
                        ExplorerView(editor: editor)
                    } else {
                        PropertiesView(editor: editor)
                    }
                }
                .frame(height: 190)
                .frame(maxWidth: .infinity)
                .background(.ultraThinMaterial)
            }
            .navigationTitle("Roblox SiOS Studio")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
