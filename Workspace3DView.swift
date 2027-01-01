import SwiftUI
import SceneKit

struct Workspace3DView: UIViewRepresentable {
    @ObservedObject var editor: EditorViewModel

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()

        let scene = SCNScene()
        view.scene = scene

        view.backgroundColor = UIColor(
            red: 0.10,
            green: 0.11,
            blue: 0.15,
            alpha: 1
        )

        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = true

        let camera = SCNCamera()
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(10, 10, 15)

        scene.rootNode.addChildNode(cameraNode)

        let target = SCNNode()
        target.position = SCNVector3Zero

        let constraint = SCNLookAtConstraint(target: target)
        cameraNode.constraints = [constraint]

        let floor = SCNFloor()
        floor.reflectivity = 0

        let floorNode = SCNNode(geometry: floor)
        floorNode.geometry?.firstMaterial?.diffuse.contents =
            UIColor.darkGray

        scene.rootNode.addChildNode(floorNode)

        context.coordinator.scene = scene

        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        guard let scene = context.coordinator.scene else {
            return
        }

        let existing = scene.rootNode.childNodes.filter {
            $0.name?.hasPrefix("studio-object-") == true
        }

        existing.forEach { $0.removeFromParentNode() }

        for object in editor.objects {
            let box = SCNBox(
                width: CGFloat(object.size.x),
                height: CGFloat(object.size.y),
                length: CGFloat(object.size.z),
                chamferRadius: 0
            )

            box.firstMaterial?.diffuse.contents =
                UIColor(hex: object.colorHex)

            let node = SCNNode(geometry: box)
            node.name = "studio-object-\(object.id)"
            node.position = object.position

            if object.id == editor.selectedObjectID {
                node.geometry?.firstMaterial?.emission.contents =
                    UIColor.systemCyan
            }

            scene.rootNode.addChildNode(node)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        var scene: SCNScene?
    }
}

extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(
            in: CharacterSet.alphanumerics.inverted
        )

        let value = UInt64(hex, radix: 16) ?? 0xA855F7

        self.init(
            red: CGFloat((value >> 16) & 0xFF) / 255,
            green: CGFloat((value >> 8) & 0xFF) / 255,
            blue: CGFloat(value & 0xFF) / 255,
            alpha: 1
        )
    }
}
