import Foundation
import ARKit
import Combine

/// Manages ARKit face tracking and extracts smoothed head pose data.
final class FaceTrackingManager: NSObject, ObservableObject {
    @Published var headPose: HeadPose = .zero
    @Published var isTracking: Bool = false
    @Published var faceDetected: Bool = false

    let session = ARSession()

    private let smoothingFactor: Float = 0.3
    private var smoothedPose: HeadPose = .zero

    // Sensitivity multipliers matching the web app
    private let strengthX: Float = 4.0
    private let strengthY: Float = 3.0
    private let strengthZ: Float = 2.0
    private let baseZ: Float = 8.0

    static var isSupported: Bool {
        ARFaceTrackingConfiguration.isSupported
    }

    func startTracking() {
        guard Self.isSupported else { return }

        let configuration = ARFaceTrackingConfiguration()
        configuration.isLightEstimationEnabled = false
        session.delegate = self
        session.run(configuration, options: [.resetTracking, .removeExistingAnchors])
        isTracking = true
    }

    func stopTracking() {
        session.pause()
        isTracking = false
        faceDetected = false
    }

    private func updatePose(from faceAnchor: ARFaceAnchor) {
        let transform = faceAnchor.transform

        // Extract position from the 4x4 transform matrix
        // x: horizontal (negative = left from camera's perspective, so we negate)
        // y: vertical
        // z: depth (negative = towards camera)
        let rawX = transform.columns.3.x
        let rawY = transform.columns.3.y
        let rawZ = -transform.columns.3.z // Make positive (distance from camera)

        // Normalize: face is typically at ~0.3–0.6m from camera
        // Map to -1...1 range for x,y and 0.5...2.0 for z
        let normalizedX = clamp(rawX * strengthX, min: -1.0, max: 1.0)
        let normalizedY = clamp(rawY * strengthY, min: -1.0, max: 1.0)
        let normalizedZ = clamp(rawZ * strengthZ / baseZ, min: 0.5, max: 2.0)

        // Exponential moving average smoothing
        smoothedPose.x = smoothedPose.x + smoothingFactor * (normalizedX - smoothedPose.x)
        smoothedPose.y = smoothedPose.y + smoothingFactor * (normalizedY - smoothedPose.y)
        smoothedPose.z = smoothedPose.z + smoothingFactor * (normalizedZ - smoothedPose.z)

        DispatchQueue.main.async {
            self.headPose = self.smoothedPose
            self.faceDetected = true
        }
    }

    private func clamp(_ value: Float, min minVal: Float, max maxVal: Float) -> Float {
        Swift.min(Swift.max(value, minVal), maxVal)
    }
}

extension FaceTrackingManager: ARSessionDelegate {
    func session(_ session: ARSession, didUpdate anchors: [ARAnchor]) {
        guard let faceAnchor = anchors.compactMap({ $0 as? ARFaceAnchor }).first else { return }
        updatePose(from: faceAnchor)
    }

    func session(_ session: ARSession, didFailWithError error: Error) {
        DispatchQueue.main.async {
            self.isTracking = false
            self.faceDetected = false
        }
    }

    func sessionWasInterrupted(_ session: ARSession) {
        DispatchQueue.main.async {
            self.faceDetected = false
        }
    }
}
