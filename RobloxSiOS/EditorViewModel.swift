import SwiftUI
import SceneKit

struct StudioProject: Identifiable, Codable {
    var id: UUID
    var name: String
    var createdAt: Date
}

@MainActor
final class EditorViewModel: ObservableObject {
    @Published var projects: [StudioProject] = []
    @Published var objects: [StudioObject] = []
    @Published var selectedObjectID: UUID?
    @Published var isEditing = false
    @Published var currentProjectName = ""

    private let storageKey = "sios.projects"

    init() {
        loadProjects()
    }

    var selectedObject: StudioObject? {
        objects.first { $0.id == selectedObjectID }
    }

    func createProject(name: String) {
        let project = StudioProject(
            id: UUID(),
            name: name,
            createdAt: Date()
        )

        projects.insert(project, at: 0)
        saveProjects()
        openProject(project)
    }

    func openProject(_ project: StudioProject) {
        currentProjectName = project.name
        objects = []
        selectedObjectID = nil
        isEditing = true
    }

    func addPart() {
        let part = StudioObject(
            name: "Part \(objects.count + 1)"
        )

        objects.append(part)
        selectedObjectID = part.id
    }

    func deleteSelected() {
        guard let selectedObjectID else { return }

        objects.removeAll {
            $0.id == selectedObjectID
        }

        self.selectedObjectID = nil
    }

    func updatePosition(_ position: SCNVector3, for id: UUID) {
        guard let index = objects.firstIndex(where: {
            $0.id == id
        }) else { return }

        objects[index].position = position
    }

    func saveProjects() {
        guard let data = try? JSONEncoder().encode(projects) else {
            return
        }

        UserDefaults.standard.set(data, forKey: storageKey)
    }

    private func loadProjects() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let saved = try? JSONDecoder().decode(
                [StudioProject].self,
                from: data
              ) else {
            return
        }

        projects = saved
    }
}
