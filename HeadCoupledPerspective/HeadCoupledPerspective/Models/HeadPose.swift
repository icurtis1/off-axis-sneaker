import Foundation

/// Represents the tracked head position in normalized coordinates.
struct HeadPose {
    /// Horizontal position (-1 = left, 0 = center, 1 = right)
    var x: Float
    /// Vertical position (-1 = down, 0 = center, 1 = up)
    var y: Float
    /// Depth proxy (distance from screen, typically 0.5–2.0)
    var z: Float

    static let zero = HeadPose(x: 0, y: 0, z: 1.0)
}
