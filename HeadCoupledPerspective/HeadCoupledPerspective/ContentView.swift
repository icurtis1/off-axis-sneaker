import SwiftUI
import Combine

/// Main view that orchestrates the 3D scene, face tracking, and UI overlays.
struct ContentView: View {
    @StateObject private var faceTracker = FaceTrackingManager()
    @StateObject private var sceneManager = SceneManager()
    @StateObject private var calibrationStore = CalibrationStore()

    @State private var showCalibration = false
    @State private var controlPanelExpanded = false
    @State private var showFacePreview = true

    private let accentColor = Color(red: 1.0, green: 0.55, blue: 0.0)

    var body: some View {
        ZStack {
            // Full-screen 3D scene
            SceneKitView(sceneManager: sceneManager)
                .ignoresSafeArea()

            // Overlay UI
            VStack {
                HStack(alignment: .top) {
                    // Control panel (top-left)
                    ControlPanelView(
                        sceneManager: sceneManager,
                        isExpanded: $controlPanelExpanded
                    )
                    .padding(.top, 50)

                    Spacer()
                }
                .padding(.leading, 12)

                Spacer()

                HStack(alignment: .bottom) {
                    // Control buttons (bottom-left)
                    VStack(spacing: 10) {
                        controlButton(icon: "gearshape.fill", isActive: false) {
                            showCalibration = true
                        }
                        controlButton(
                            icon: "eye.fill",
                            isActive: sceneManager.debugMode
                        ) {
                            sceneManager.toggleDebugMode()
                        }
                        controlButton(
                            icon: showFacePreview ? "video.fill" : "video.slash.fill",
                            isActive: showFacePreview
                        ) {
                            showFacePreview.toggle()
                        }
                    }
                    .padding(.leading, 12)
                    .padding(.bottom, 20)

                    Spacer()

                    // Face tracking preview (bottom-right)
                    if showFacePreview {
                        FaceTrackingPreview(
                            session: faceTracker.session,
                            faceDetected: faceTracker.faceDetected
                        )
                        .padding(.trailing, 12)
                        .padding(.bottom, 20)
                    }
                }
            }

            // Head pose debug info
            if sceneManager.debugMode {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        poseDebugLabel
                            .padding(.trailing, 12)
                            .padding(.bottom, showFacePreview ? 150 : 20)
                    }
                }
            }

            // Unsupported device warning
            if !FaceTrackingManager.isSupported {
                unsupportedOverlay
            }

            // Calibration wizard
            if showCalibration {
                CalibrationView(
                    calibrationStore: calibrationStore,
                    isPresented: $showCalibration
                )
                .transition(.opacity)
            }
        }
        .statusBarHidden(true)
        .onAppear {
            faceTracker.startTracking()

            if !calibrationStore.data.isCalibrated {
                showCalibration = true
            }
        }
        .onDisappear {
            faceTracker.stopTracking()
        }
        .onReceive(faceTracker.$headPose) { pose in
            sceneManager.updateCamera(
                headPose: pose,
                calibration: calibrationStore.data
            )
        }
    }

    // MARK: - Subviews

    private func controlButton(
        icon: String,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(isActive ? .black : .white)
                .frame(width: 36, height: 36)
                .background(isActive ? accentColor : Color.black.opacity(0.5))
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )
        }
    }

    private var poseDebugLabel: some View {
        let pose = faceTracker.headPose
        return VStack(alignment: .trailing, spacing: 2) {
            Text(String(format: "X: %.3f", pose.x))
            Text(String(format: "Y: %.3f", pose.y))
            Text(String(format: "Z: %.3f", pose.z))
        }
        .font(.system(size: 10, design: .monospaced))
        .foregroundColor(accentColor)
        .padding(6)
        .background(Color.black.opacity(0.6))
        .cornerRadius(6)
    }

    private var unsupportedOverlay: some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 40))
                .foregroundColor(.yellow)
            Text("Face Tracking Unavailable")
                .font(.headline)
                .foregroundColor(.white)
            Text("This device does not support ARKit face tracking.\nAn iPhone X or later with TrueDepth camera is required.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .padding(24)
        .background(Color.black.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(32)
    }
}
