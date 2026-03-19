import SwiftUI
import SceneKit

/// Wraps SCNView for SwiftUI, displaying the 3D scene with off-axis perspective.
struct SceneKitView: UIViewRepresentable {
    let sceneManager: SceneManager

    func makeUIView(context: Context) -> SCNView {
        let scnView = SCNView()
        scnView.scene = sceneManager.scene
        scnView.pointOfView = sceneManager.cameraNode
        scnView.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 1.0)
        scnView.antialiasingMode = .multisampling4X
        scnView.isPlaying = true
        scnView.autoenablesDefaultLighting = false
        return scnView
    }

    func updateUIView(_ uiView: SCNView, context: Context) {
        // Scene updates happen through SceneManager directly
    }
}
