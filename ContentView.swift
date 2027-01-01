import SwiftUI

struct ContentView: View {
    @StateObject private var editor = EditorViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                toolbar

                Workspace3DView(editor: editor)
                    .frame(maxWidth: .infinity)
                    .frame(height: 360)

                Divider()

                HStack(spacing: 0) {
                    ExplorerView(editor: editor)

                    Divider()

                    PropertiesView(editor: editor)
                }
                .frame(maxHeight: .infinity)
            }
            .background(Color(uiColor: .systemBackground))
            .navigationTitle("Studio")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var toolbar: some View {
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
            .disabled(editor.selectedObjectID == nil)

            Button {
                // Playtesting will be implemented later.
            } label: {
                Label("Play", systemImage: "play.fill")
            }
        }
        .padding()
    }
}
