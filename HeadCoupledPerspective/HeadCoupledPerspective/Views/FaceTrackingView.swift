import SwiftUI
import ARKit

/// Small preview overlay showing the front camera feed with face tracking status.
struct FaceTrackingView: UIViewRepresentable {
    let session: ARSession

    func makeUIView(context: Context) -> ARSCNView {
        let arView = ARSCNView()
        arView.session = session
        arView.automaticallyUpdatesLighting = false
        arView.rendersCameraGrain = false
        arView.scene = SCNScene()

        // Make background transparent except for camera feed
        arView.backgroundColor = .clear
        return arView
    }

    func updateUIView(_ uiView: ARSCNView, context: Context) {
        // Session updates are managed by FaceTrackingManager
    }
}

/// SwiftUI wrapper that sizes and styles the face tracking preview.
struct FaceTrackingPreview: View {
    let session: ARSession
    let faceDetected: Bool

    var body: some View {
        ZStack(alignment: .topLeading) {
            FaceTrackingView(session: session)
                .frame(width: 160, height: 120)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(faceDetected ? Color.green : Color.red, lineWidth: 2)
                )

            // Status indicator
            HStack(spacing: 4) {
                Circle()
                    .fill(faceDetected ? Color.green : Color.red)
                    .frame(width: 8, height: 8)
                Text(faceDetected ? "Tracking" : "No Face")
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(Color.black.opacity(0.6))
            .cornerRadius(6)
            .padding(6)
        }
    }
}
