import Vision
import AVFoundation

final class PoseDetector {

    private let request = VNDetectHumanBodyPoseRequest()

    func detectPose(from buffer: CMSampleBuffer,
                    completion: @escaping (VNHumanBodyPoseObservation?) -> Void) {

        guard let pixelBuffer = CMSampleBufferGetImageBuffer(buffer) else {
            completion(nil)
            return
        }

        let handler = VNImageRequestHandler(
            cvPixelBuffer: pixelBuffer,
            orientation: .leftMirrored
        )

        try? handler.perform([request])
        completion(request.results?.first)
    }
}

