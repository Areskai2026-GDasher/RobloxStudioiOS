import SwiftUI
import SceneKit

@MainActor
final class EditorViewModel: ObservableObject {
    @Published var objects: [StudioObject] = []
    @Published var selectedObjectID: UUID?

    var selectedObject: StudioObject? {
        objects.first { $0.id == selectedObjectID }
    }

    func addPart() {
        let object = StudioObject(
            name: "Part \(objects.count + 1)"
        )

        objects.append(object)
        selectedObjectID = object.id
    }

    func deleteSelected() {
        guard let selectedObjectID else { return }

        objects.removeAll { $0.id == selectedObjectID }
        self.selectedObjectID = nil
    }

    func updatePosition(
        _ position: SCNVector3,
        for id: UUID
    ) {
        guard let index = objects.firstIndex(
            where: { $0.id == id }
        ) else { return }

        objects[index].position = position
    }
}
