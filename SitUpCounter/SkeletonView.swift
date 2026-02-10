import UIKit
import Vision

final class SkeletonView: UIView {

    private var points: [VNHumanBodyPoseObservation.JointName: CGPoint] = [:]

    // ✅ Explicit joint list (required)
    private let joints: [VNHumanBodyPoseObservation.JointName] = [
        .nose,
        .leftEye, .rightEye,
        .leftShoulder, .rightShoulder,
        .leftElbow, .rightElbow,
        .leftWrist, .rightWrist,
        .leftHip, .rightHip,
        .leftKnee, .rightKnee,
        .leftAnkle, .rightAnkle
    ]

    func update(observation: VNHumanBodyPoseObservation) {
        points.removeAll()

        for joint in joints {
            guard let p = try? observation.recognizedPoint(joint),
                  p.confidence > 0.3 else { continue }

            // Vision coords → UIKit coords
            points[joint] = CGPoint(
                x: p.location.x,
                y: 1 - p.location.y
            )
        }

        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }

        ctx.setFillColor(UIColor.green.cgColor)

        for point in points.values {
            let x = point.x * rect.width
            let y = point.y * rect.height
            ctx.fillEllipse(
                in: CGRect(x: x - 4, y: y - 4, width: 8, height: 8)
            )
        }
    }
}

