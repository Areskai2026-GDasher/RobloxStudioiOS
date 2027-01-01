import SwiftUI

struct ExplorerView: View {
    @ObservedObject var editor: EditorViewModel

    var body: some View {
        VStack(alignment: .leading) {
            Text("EXPLORER")
                .font(.caption.bold())
                .padding(.bottom, 6)

            ScrollView {
                VStack(alignment: .leading) {
                    Label("Workspace", systemImage: "folder")

                    ForEach(editor.objects) { object in
                        Button {
                            editor.selectedObjectID = object.id
                        } label: {
                            HStack {
                                Image(systemName: "cube")
                                Text(object.name)

                                Spacer()

                                if editor.selectedObjectID == object.id {
                                    Image(systemName: "checkmark")
                                }
                            }
                            .font(.caption)
                            .foregroundStyle(
                                editor.selectedObjectID == object.id
                                ? Color.cyan
                                : Color.primary
                            )
                            .padding(.leading, 12)
                        }
                    }
                }
            }

            Spacer()
        }
        .padding(8)
        .frame(maxWidth: .infinity)
    }
}
