import SwiftUI

struct PropertiesView: View {
    @ObservedObject var editor: EditorViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("PROPERTIES")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            if let object = editor.selectedObject {
                Text(object.name)
                    .font(.headline)

                LabeledContent("Class", value: object.type)

                Divider()

                Text("Position")
                    .font(.caption.bold())

                property("X", object.position.x)
                property("Y", object.position.y)
                property("Z", object.position.z)

                Divider()

                Text("Size")
                    .font(.caption.bold())

                Text(
                    "\(object.size.x, specifier: "%.1f") × \(object.size.y, specifier: "%.1f") × \(object.size.z, specifier: "%.1f")"
                )
                .font(.caption)
            } else {
                Text("Select an object")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func property(_ name: String, _ value: Float) -> some View {
        HStack {
            Text(name)
                .foregroundStyle(.secondary)

            Spacer()

            Text(value, format: .number.precision(.fractionLength(1)))
                .monospacedDigit()
        }
        .font(.caption)
    }
}
