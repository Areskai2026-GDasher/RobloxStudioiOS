import Foundation
import SceneKit

struct StudioObject: Identifiable {
    let id: UUID
    var name: String
    var type: String
    var position: SCNVector3
    var size: SCNVector3
    var colorHex: String

    init(
        name: String,
        type: String = "Part",
        position: SCNVector3 = SCNVector3Zero,
        size: SCNVector3 = SCNVector3(4, 1, 4),
        colorHex: String = "#A855F7"
    ) {
        self.id = UUID()
        self.name = name
        self.type = type
        self.position = position
        self.size = size
        self.colorHex = colorHex
    }
}
