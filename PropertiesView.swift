import SwiftUI

struct PropertiesView: View {
    @ObservedObject var editor: EditorViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("PROPERTIES")
                .font(.caption.bold())

            if let object = editor.selectedObject {
                Text(object.name)
                    .font(.headline)

                Text("Class: \(object.type)")
                    .font(.caption)

                Text("Position")
                    .font(.caption.bold())

                Text("X: \(object.position.x, specifier: "%.1f")")
                Text("Y: \(object.position.y, specifier: "%.1f")")
                Text("Z: \(object.position.z, specifier: "%.1f")")

                Text("Size")
                    .font(.caption.bold())

                Text("\(object.size.x, specifier: "%.1f") × \(object.size.y, specifier: "%.1f") × \(object.size.z, specifier: "%.1f")")
            } else {
                Text("Select an object")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(8)
        .frame(maxWidth: .infinity)
    }
}
