import SceneKit
import simd

/// Computes an off-axis perspective projection matrix based on the viewer's head position.
/// This creates the "looking through a window" effect — the virtual camera shifts its frustum
/// so objects appear fixed in space as the viewer moves.
enum OffAxisProjection {

    /// Calculates the off-axis projection matrix.
    /// - Parameters:
    ///   - headPose: Normalized head position from face tracking
    ///   - calibration: Physical screen and viewing distance calibration
    ///   - nearPlane: Camera near clipping plane
    ///   - farPlane: Camera far clipping plane
    /// - Returns: A 4x4 projection matrix for SCNCamera
    static func projectionMatrix(
        headPose: HeadPose,
        calibration: CalibrationData,
        nearPlane: Float = 0.01,
        farPlane: Float = 100.0
    ) -> SCNMatrix4 {
        // Convert calibration to meters
        let screenW = calibration.screenWidthCm / 100.0
        let screenH = calibration.screenHeightCm / 100.0
        let viewDist = calibration.viewingDistanceCm / 100.0

        // Head position in world space (meters)
        // headPose.x: -1 (left) to 1 (right)
        // headPose.y: -1 (down) to 1 (up)
        // headPose.z: 0.5 to 2.0 (depth multiplier)
        let eyeX = headPose.x * screenW * 0.5
        let eyeY = headPose.y * screenH * 0.5
        let eyeZ = viewDist * headPose.z

        // Screen bounds relative to eye position
        let halfW = screenW * 0.5
        let halfH = screenH * 0.5

        // Off-axis frustum boundaries at the near plane
        let ratio = nearPlane / eyeZ
        let left   = (-halfW - eyeX) * ratio
        let right  = ( halfW - eyeX) * ratio
        let bottom = (-halfH - eyeY) * ratio
        let top    = ( halfH - eyeY) * ratio

        return frustumMatrix(
            left: left, right: right,
            bottom: bottom, top: top,
            near: nearPlane, far: farPlane
        )
    }

    /// Computes the camera position in scene coordinates for the given head pose.
    static func cameraPosition(
        headPose: HeadPose,
        calibration: CalibrationData
    ) -> SCNVector3 {
        let screenW = calibration.screenWidthCm / 100.0
        let screenH = calibration.screenHeightCm / 100.0
        let viewDist = calibration.viewingDistanceCm / 100.0

        return SCNVector3(
            headPose.x * screenW * 0.5,
            headPose.y * screenH * 0.5,
            viewDist * headPose.z
        )
    }

    /// Builds a column-major off-axis frustum projection matrix (OpenGL convention).
    private static func frustumMatrix(
        left: Float, right: Float,
        bottom: Float, top: Float,
        near: Float, far: Float
    ) -> SCNMatrix4 {
        let rl = right - left
        let tb = top - bottom
        let fn = far - near

        // Standard OpenGL frustum matrix
        var m = SCNMatrix4Identity
        m.m11 = (2.0 * near) / rl
        m.m12 = 0
        m.m13 = 0
        m.m14 = 0

        m.m21 = 0
        m.m22 = (2.0 * near) / tb
        m.m23 = 0
        m.m24 = 0

        m.m31 = (right + left) / rl
        m.m32 = (top + bottom) / tb
        m.m33 = -(far + near) / fn
        m.m34 = -1.0

        m.m41 = 0
        m.m42 = 0
        m.m43 = -(2.0 * far * near) / fn
        m.m44 = 0

        return m
    }
}
