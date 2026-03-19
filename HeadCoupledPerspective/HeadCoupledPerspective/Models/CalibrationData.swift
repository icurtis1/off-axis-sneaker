import Foundation
import UIKit

struct CalibrationData: Codable {
    var screenWidthCm: Float
    var screenHeightCm: Float
    var viewingDistanceCm: Float
    var isCalibrated: Bool

    static let `default`: CalibrationData = {
        // Use actual device screen size in points converted to approximate cm
        let screen = UIScreen.main.bounds
        let scale = UIScreen.main.scale
        // iPhone screens are roughly 326 PPI (points are 163 PPI at 1x)
        let ppi: Float = 163.0
        let widthInches = Float(screen.width) / ppi
        let heightInches = Float(screen.height) / ppi
        return CalibrationData(
            screenWidthCm: widthInches * 2.54,
            screenHeightCm: heightInches * 2.54,
            viewingDistanceCm: 40.0, // typical phone viewing distance
            isCalibrated: false
        )
    }()

    var screenAspectRatio: Float {
        screenWidthCm / screenHeightCm
    }
}

final class CalibrationStore: ObservableObject {
    private static let storageKey = "parallax_calibration_v1"

    @Published var data: CalibrationData {
        didSet { save() }
    }

    init() {
        if let saved = UserDefaults.standard.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(CalibrationData.self, from: saved) {
            self.data = decoded
        } else {
            self.data = .default
        }
    }

    private func save() {
        if let encoded = try? JSONEncoder().encode(data) {
            UserDefaults.standard.set(encoded, forKey: Self.storageKey)
        }
    }

    func reset() {
        data = .default
    }
}
