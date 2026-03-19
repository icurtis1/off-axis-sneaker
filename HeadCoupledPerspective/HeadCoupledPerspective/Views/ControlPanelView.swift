import SwiftUI
import SceneKit

/// Collapsible control panel for adjusting the 3D model's position, scale, and rotation.
struct ControlPanelView: View {
    @ObservedObject var sceneManager: SceneManager
    @Binding var isExpanded: Bool

    private let accentColor = Color(red: 1.0, green: 0.55, blue: 0.0) // #ff8c00

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            Button(action: { withAnimation(.easeInOut(duration: 0.2)) { isExpanded.toggle() } }) {
                HStack {
                    Image(systemName: "cube.fill")
                        .foregroundColor(accentColor)
                    Text("Model Controls")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                    Spacer()
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .foregroundColor(.gray)
                        .font(.system(size: 12))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
            }

            if isExpanded {
                VStack(spacing: 12) {
                    sliderRow(label: "X", value: Binding(
                        get: { sceneManager.modelPosition.x },
                        set: { sceneManager.modelPosition.x = $0; updateModel() }
                    ), range: -1...1)

                    sliderRow(label: "Y", value: Binding(
                        get: { sceneManager.modelPosition.y },
                        set: { sceneManager.modelPosition.y = $0; updateModel() }
                    ), range: -1...1)

                    sliderRow(label: "Z", value: Binding(
                        get: { sceneManager.modelPosition.z },
                        set: { sceneManager.modelPosition.z = $0; updateModel() }
                    ), range: -2...1)

                    sliderRow(label: "Scale", value: $sceneManager.modelScale, range: 0.01...0.3) {
                        updateModel()
                    }

                    sliderRow(label: "Rotate", value: $sceneManager.modelRotationY, range: -.pi...(.pi)) {
                        updateModel()
                    }
                }
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
            }
        }
        .background(Color.black.opacity(0.7))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.white.opacity(0.1), lineWidth: 1)
        )
        .frame(width: 220)
    }

    private func sliderRow(
        label: String,
        value: Binding<Float>,
        range: ClosedRange<Float>,
        onChange: (() -> Void)? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack {
                Text(label)
                    .font(.system(size: 11, weight: .medium, design: .monospaced))
                    .foregroundColor(.gray)
                Spacer()
                Text(String(format: "%.3f", value.wrappedValue))
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(accentColor)
            }
            Slider(value: value, in: range)
                .accentColor(accentColor)
                .onChange(of: value.wrappedValue) { _ in
                    onChange?()
                }
        }
    }

    private func updateModel() {
        sceneManager.updateModel(
            position: sceneManager.modelPosition,
            scale: sceneManager.modelScale,
            rotationY: sceneManager.modelRotationY
        )
    }
}
