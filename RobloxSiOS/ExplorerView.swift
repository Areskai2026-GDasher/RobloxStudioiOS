import SwiftUI

struct ExplorerView: View {
    @ObservedObject var editor: EditorViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("EXPLORER")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            Label("Workspace", systemImage: "folder.fill")
                .font(.caption.bold())

            ForEach(editor.objects) { object in
                Button {
                    editor.selectedObjectID = object.id
                } label: {
                    HStack {
                        Image(systemName: "cube")
                        Text(object.name)

                        Spacer()

                        if object.id == editor.selectedObjectID {
                            Image(systemName: "checkmark")
                        }
                    }
                    .font(.caption)
                    .foregroundStyle(
                        object.id == editor.selectedObjectID
                        ? .cyan
                        : .primary
                    )
                    .padding(6)
                }
                .buttonStyle(.plain)
            }

            Spacer()
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
