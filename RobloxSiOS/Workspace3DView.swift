import SwiftUI
import SceneKit

struct Workspace3DView: UIViewRepresentable {
    @ObservedObject var editor: EditorViewModel

    func makeUIView(context: Context) -> SCNView {
        let view = SCNView()
        let scene = SCNScene()

        view.scene = scene
        view.backgroundColor = UIColor(
            red: 0.08,
            green: 0.09,
            blue: 0.13,
            alpha: 1
        )

        view.allowsCameraControl = true
        view.autoenablesDefaultLighting = true

        let camera = SCNCamera()
        let cameraNode = SCNNode()
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(10, 10, 15)

        let target = SCNNode()
        target.position = SCNVector3Zero

        cameraNode.constraints = [
            SCNLookAtConstraint(target: target)
        ]

        scene.rootNode.addChildNode(cameraNode)

        let floor = SCNFloor()
        floor.reflectivity = 0
        floor.firstMaterial?.diffuse.contents = UIColor(
            Color.gray
        )

        scene.rootNode.addChildNode(
            SCNNode(geometry: floor)
        )

        let tap = UITapGestureRecognizer(
            target: context.coordinator,
            action: #selector(Coordinator.handleTap(_:))
        )

        view.addGestureRecognizer(tap)
        context.coordinator.editor = editor

        return view
    }

    func updateUIView(_ view: SCNView, context: Context) {
        context.coordinator.editor = editor

        guard let scene = view.scene else { return }

        let oldNodes = scene.rootNode.childNodes.filter {
            $0.name?.hasPrefix("studio-object-") == true
        }

        oldNodes.forEach {
            $0.removeFromParentNode()
        }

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

    final class Coordinator: NSObject {
        weak var editor: EditorViewModel?

        @MainActor
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let view = gesture.view as? SCNView else {
                return
            }

            let point = gesture.location(in: view)

            guard let node = view.hitTest(point, options: nil)
                .first?.node,
                let name = node.name,
                name.hasPrefix("studio-object-"),
                let editor else {
                return
            }

            let idString = String(
                name.dropFirst("studio-object-".count)
            )

            if let id = UUID(uuidString: idString) {
                editor.selectedObjectID = id
            }
        }
    }
}

extension UIColor {
    convenience init(hex: String) {
        let value = UInt64(
            hex.trimmingCharacters(
                in: CharacterSet.alphanumerics.inverted
            ),
            radix: 16
        ) ?? 0xA855F7

        self.init(
            red: CGFloat((value >> 16) & 255) / 255,
            green: CGFloat((value >> 8) & 255) / 255,
            blue: CGFloat(value & 255) / 255,
            alpha: 1
        )
    }
}
