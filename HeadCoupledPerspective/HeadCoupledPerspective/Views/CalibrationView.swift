import SwiftUI

/// Multi-step calibration wizard for setting screen dimensions and viewing distance.
struct CalibrationView: View {
    @ObservedObject var calibrationStore: CalibrationStore
    @Binding var isPresented: Bool
    @State private var step = 0

    private let accentColor = Color(red: 1.0, green: 0.55, blue: 0.0)

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()
                .onTapGesture { isPresented = false }

            VStack(spacing: 0) {
                // Header
                HStack {
                    Text(stepTitle)
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { isPresented = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                            .font(.title3)
                    }
                }
                .padding()

                // Step indicators
                HStack(spacing: 8) {
                    ForEach(0..<4) { i in
                        Circle()
                            .fill(i <= step ? accentColor : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.bottom, 16)

                // Content
                Group {
                    switch step {
                    case 0: introStep
                    case 1: screenSizeStep
                    case 2: viewingDistanceStep
                    case 3: testStep
                    default: EmptyView()
                    }
                }
                .padding(.horizontal)

                Spacer()

                // Navigation buttons
                HStack {
                    if step > 0 {
                        Button("Back") {
                            withAnimation { step -= 1 }
                        }
                        .foregroundColor(.gray)
                    }

                    Spacer()

                    if step < 3 {
                        Button("Next") {
                            withAnimation { step += 1 }
                        }
                        .fontWeight(.semibold)
                        .foregroundColor(accentColor)
                    } else {
                        Button("Done") {
                            calibrationStore.data.isCalibrated = true
                            isPresented = false
                        }
                        .fontWeight(.semibold)
                        .foregroundColor(accentColor)
                    }
                }
                .padding()
            }
            .frame(maxWidth: 360, maxHeight: 480)
            .background(Color(white: 0.12))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(24)
        }
    }

    private var stepTitle: String {
        switch step {
        case 0: return "Calibration"
        case 1: return "Screen Size"
        case 2: return "Viewing Distance"
        case 3: return "Test"
        default: return ""
        }
    }

    private var introStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("For the best head-coupled perspective effect, we need to know your screen's physical dimensions and your typical viewing distance.")
                .font(.subheadline)
                .foregroundColor(.gray)

            VStack(alignment: .leading, spacing: 8) {
                requirementRow(icon: "ruler", text: "Measure your screen width & height")
                requirementRow(icon: "arrow.left.and.right", text: "Know your typical viewing distance")
                requirementRow(icon: "face.smiling", text: "Face the front camera")
            }
        }
    }

    private var screenSizeStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Enter your device screen dimensions in centimeters.")
                .font(.subheadline)
                .foregroundColor(.gray)

            numberField(
                label: "Screen Width (cm)",
                value: $calibrationStore.data.screenWidthCm
            )

            numberField(
                label: "Screen Height (cm)",
                value: $calibrationStore.data.screenHeightCm
            )

            Text("Aspect Ratio: \(String(format: "%.2f", calibrationStore.data.screenAspectRatio))")
                .font(.caption)
                .foregroundColor(accentColor)
        }
    }

    private var viewingDistanceStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How far do you typically hold your device from your face?")
                .font(.subheadline)
                .foregroundColor(.gray)

            numberField(
                label: "Viewing Distance (cm)",
                value: $calibrationStore.data.viewingDistanceCm
            )

            Text("Typical: 30–50 cm for phones, 50–70 cm for tablets")
                .font(.caption)
                .foregroundColor(.gray)
        }
    }

    private var testStep: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Move your head side to side and observe the parallax effect. The 3D scene should feel like looking through a window.")
                .font(.subheadline)
                .foregroundColor(.gray)

            VStack(alignment: .leading, spacing: 8) {
                tipRow(text: "Keep your face well-lit")
                tipRow(text: "Move slowly for best tracking")
                tipRow(text: "Hold device steady at arm's length")
            }

            if calibrationStore.data.isCalibrated {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("Calibration saved!")
                        .foregroundColor(.green)
                        .font(.subheadline)
                }
            }
        }
    }

    private func requirementRow(icon: String, text: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundColor(accentColor)
                .frame(width: 20)
            Text(text)
                .font(.subheadline)
                .foregroundColor(.white)
        }
    }

    private func tipRow(text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "lightbulb.fill")
                .foregroundColor(.yellow)
                .font(.caption)
            Text(text)
                .font(.caption)
                .foregroundColor(.white)
        }
    }

    private func numberField(label: String, value: Binding<Float>) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
            TextField("", value: value, format: .number)
                .keyboardType(.decimalPad)
                .textFieldStyle(.roundedBorder)
                .font(.system(.body, design: .monospaced))
        }
    }
}
