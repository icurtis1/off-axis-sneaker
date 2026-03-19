import SceneKit
import Foundation

/// Manages the SceneKit 3D scene: camera, lighting, wireframe room, and loaded model.
final class SceneManager: ObservableObject {
    let scene = SCNScene()
    let cameraNode = SCNNode()

    @Published var modelPosition = SCNVector3(0, -0.09, -0.03)
    @Published var modelScale: Float = 0.071
    @Published var modelRotationY: Float = -0.628 // radians

    @Published var debugMode: Bool = false

    private var modelNode: SCNNode?
    private var roomNode: SCNNode?
    private var debugHelpers: SCNNode?

    // Scene constants matching the web app
    private let backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.1, alpha: 1.0)
    private let gridColor = UIColor(red: 1.0, green: 0.55, blue: 0.0, alpha: 1.0) // #ff8c00
    private let screenFrameColor = UIColor.red
    private let roomDepth: Float = 0.35

    init() {
        setupScene()
        setupCamera()
        setupLighting()
        setupRoom()
        loadModel()
    }

    // MARK: - Setup

    private func setupScene() {
        scene.background.contents = backgroundColor
    }

    private func setupCamera() {
        let camera = SCNCamera()
        camera.zNear = 0.01
        camera.zFar = 100.0
        camera.usesOrthographicProjection = false
        cameraNode.camera = camera
        cameraNode.position = SCNVector3(0, 0, 0.4) // default viewing distance
        scene.rootNode.addChildNode(cameraNode)
    }

    private func setupLighting() {
        // Ambient light
        let ambientLight = SCNLight()
        ambientLight.type = .ambient
        ambientLight.color = UIColor(white: 0.4, alpha: 1.0)
        let ambientNode = SCNNode()
        ambientNode.light = ambientLight
        scene.rootNode.addChildNode(ambientNode)

        // Directional light 1 (main)
        let directional1 = SCNLight()
        directional1.type = .directional
        directional1.color = UIColor(white: 0.8, alpha: 1.0)
        let dir1Node = SCNNode()
        dir1Node.light = directional1
        dir1Node.position = SCNVector3(1, 2, 3)
        dir1Node.look(at: SCNVector3.zero)
        scene.rootNode.addChildNode(dir1Node)

        // Directional light 2 (fill)
        let directional2 = SCNLight()
        directional2.type = .directional
        directional2.color = UIColor(white: 0.5, alpha: 1.0)
        let dir2Node = SCNNode()
        dir2Node.light = directional2
        dir2Node.position = SCNVector3(-2, 1, -1)
        dir2Node.look(at: SCNVector3.zero)
        scene.rootNode.addChildNode(dir2Node)
    }

    private func setupRoom() {
        let room = SCNNode()

        // Back wall grid
        let gridSize: Float = 0.35
        let divisions = 8
        let step = gridSize / Float(divisions)
        let halfGrid = gridSize / 2.0

        for i in 0...divisions {
            let offset = -halfGrid + Float(i) * step

            // Vertical lines
            let vLine = createLine(
                from: SCNVector3(offset, -halfGrid, -roomDepth),
                to: SCNVector3(offset, halfGrid, -roomDepth),
                color: gridColor
            )
            room.addChildNode(vLine)

            // Horizontal lines
            let hLine = createLine(
                from: SCNVector3(-halfGrid, offset, -roomDepth),
                to: SCNVector3(halfGrid, offset, -roomDepth),
                color: gridColor
            )
            room.addChildNode(hLine)
        }

        // Side walls (connecting lines from screen frame to back wall)
        let corners: [(Float, Float)] = [
            (-halfGrid, -halfGrid),
            (halfGrid, -halfGrid),
            (halfGrid, halfGrid),
            (-halfGrid, halfGrid)
        ]
        for (cx, cy) in corners {
            let sideLine = createLine(
                from: SCNVector3(cx, cy, 0),
                to: SCNVector3(cx, cy, -roomDepth),
                color: gridColor.withAlphaComponent(0.5)
            )
            room.addChildNode(sideLine)
        }

        // Screen frame (red rectangle at z=0)
        let frameLines: [(SCNVector3, SCNVector3)] = [
            (SCNVector3(-halfGrid, -halfGrid, 0), SCNVector3(halfGrid, -halfGrid, 0)),
            (SCNVector3(halfGrid, -halfGrid, 0), SCNVector3(halfGrid, halfGrid, 0)),
            (SCNVector3(halfGrid, halfGrid, 0), SCNVector3(-halfGrid, halfGrid, 0)),
            (SCNVector3(-halfGrid, halfGrid, 0), SCNVector3(-halfGrid, -halfGrid, 0))
        ]
        for (from, to) in frameLines {
            let frameLine = createLine(from: from, to: to, color: screenFrameColor)
            room.addChildNode(frameLine)
        }

        scene.rootNode.addChildNode(room)
        roomNode = room
    }

    private func loadModel() {
        // Try loading from bundle — use a USDZ or SCN file
        // For now, create a placeholder shoe-like geometry
        // In production, include a .usdz model in Resources/
        if let modelURL = Bundle.main.url(forResource: "shoe", withExtension: "usdz") {
            do {
                let modelScene = try SCNScene(url: modelURL)
                let node = SCNNode()
                for child in modelScene.rootNode.childNodes {
                    node.addChildNode(child)
                }
                configureModelNode(node)
            } catch {
                createPlaceholderModel()
            }
        } else {
            createPlaceholderModel()
        }
    }

    private func createPlaceholderModel() {
        // Create a visually interesting placeholder: a shoe-like composite shape
        let node = SCNNode()

        // Main body (box)
        let body = SCNBox(width: 0.12, height: 0.05, length: 0.2, chamferRadius: 0.015)
        let bodyMaterial = SCNMaterial()
        bodyMaterial.diffuse.contents = UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1.0)
        bodyMaterial.specular.contents = UIColor.white
        body.materials = [bodyMaterial]
        let bodyNode = SCNNode(geometry: body)
        node.addChildNode(bodyNode)

        // Sole (flatter box underneath)
        let sole = SCNBox(width: 0.13, height: 0.02, length: 0.22, chamferRadius: 0.01)
        let soleMaterial = SCNMaterial()
        soleMaterial.diffuse.contents = UIColor(white: 0.2, alpha: 1.0)
        sole.materials = [soleMaterial]
        let soleNode = SCNNode(geometry: sole)
        soleNode.position = SCNVector3(0, -0.035, 0)
        node.addChildNode(soleNode)

        // Toe cap (sphere)
        let toe = SCNSphere(radius: 0.035)
        let toeMaterial = SCNMaterial()
        toeMaterial.diffuse.contents = UIColor(red: 0.15, green: 0.35, blue: 0.75, alpha: 1.0)
        toe.materials = [toeMaterial]
        let toeNode = SCNNode(geometry: toe)
        toeNode.position = SCNVector3(0, -0.01, 0.09)
        node.addChildNode(toeNode)

        configureModelNode(node)
    }

    private func configureModelNode(_ node: SCNNode) {
        node.position = modelPosition
        node.scale = SCNVector3(modelScale, modelScale, modelScale)
        node.eulerAngles.y = modelRotationY
        scene.rootNode.addChildNode(node)
        modelNode = node
    }

    // MARK: - Updates

    func updateCamera(headPose: HeadPose, calibration: CalibrationData) {
        guard let camera = cameraNode.camera else { return }

        // Update camera position
        let pos = OffAxisProjection.cameraPosition(headPose: headPose, calibration: calibration)
        cameraNode.position = pos

        // Update off-axis projection matrix
        camera.projectionTransform = OffAxisProjection.projectionMatrix(
            headPose: headPose,
            calibration: calibration,
            nearPlane: Float(camera.zNear),
            farPlane: Float(camera.zFar)
        )
    }

    func updateModel(position: SCNVector3, scale: Float, rotationY: Float) {
        modelNode?.position = position
        modelNode?.scale = SCNVector3(scale, scale, scale)
        modelNode?.eulerAngles.y = rotationY
    }

    func toggleDebugMode() {
        debugMode.toggle()

        if debugMode {
            let helpers = SCNNode()

            // Origin axes
            let xAxis = createLine(from: .zero, to: SCNVector3(0.1, 0, 0), color: .red)
            let yAxis = createLine(from: .zero, to: SCNVector3(0, 0.1, 0), color: .green)
            let zAxis = createLine(from: .zero, to: SCNVector3(0, 0, 0.1), color: .blue)
            helpers.addChildNode(xAxis)
            helpers.addChildNode(yAxis)
            helpers.addChildNode(zAxis)

            // Camera position marker
            let marker = SCNSphere(radius: 0.005)
            let markerMat = SCNMaterial()
            markerMat.diffuse.contents = UIColor.yellow
            marker.materials = [markerMat]
            let markerNode = SCNNode(geometry: marker)
            markerNode.position = cameraNode.position
            markerNode.name = "cameraMarker"
            helpers.addChildNode(markerNode)

            scene.rootNode.addChildNode(helpers)
            debugHelpers = helpers
        } else {
            debugHelpers?.removeFromParentNode()
            debugHelpers = nil
        }
    }

    // MARK: - Helpers

    private func createLine(from: SCNVector3, to: SCNVector3, color: UIColor) -> SCNNode {
        let vertices: [SCNVector3] = [from, to]
        let source = SCNGeometrySource(vertices: vertices)
        let indices: [Int32] = [0, 1]
        let element = SCNGeometryElement(
            indices: indices,
            primitiveType: .line
        )
        let geometry = SCNGeometry(sources: [source], elements: [element])
        let material = SCNMaterial()
        material.diffuse.contents = color
        material.isDoubleSided = true
        geometry.materials = [material]
        return SCNNode(geometry: geometry)
    }
}
