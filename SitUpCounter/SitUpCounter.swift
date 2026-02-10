import Vision

final class SitUpCounter {

    private(set) var count: Int = 0

    // MARK: - State
    private var lastDistance: CGFloat?
    private var smoothedDistance: CGFloat = 0

    private var wentDown = false

    // Easy thresholds (VERY forgiving)
    private let downThreshold: CGFloat = -0.015
    private let upThreshold: CGFloat = 0.015
    private let minAmplitude: CGFloat = 0.04

    private var minDistance: CGFloat = .greatestFiniteMagnitude
    private var maxDistance: CGFloat = 0

    // MARK: - Main Processing
    func process(observation: VNHumanBodyPoseObservation) {

        guard
            let nose = try? observation.recognizedPoint(.nose),
            let midHip = try? observation.recognizedPoint(.root),
            nose.confidence > 0.3,
            midHip.confidence > 0.3
        else { return }

        let distance = abs(nose.location.y - midHip.location.y)

        // Smooth noise (IMPORTANT)
        smoothedDistance = smoothedDistance * 0.7 + distance * 0.3

        if let last = lastDistance {
            let delta = smoothedDistance - last

            // Track range
            minDistance = min(minDistance, smoothedDistance)
            maxDistance = max(maxDistance, smoothedDistance)

            print("Vertical distance:", smoothedDistance)

            // DOWN detected
            if delta < downThreshold {
                wentDown = true
            }

            // UP detected → count
            if wentDown && delta > upThreshold {

                let amplitude = maxDistance - minDistance

                if amplitude > minAmplitude {
                    count += 1
                    print("✅ REP COUNTED:", count)
                }

                // Reset
                wentDown = false
                minDistance = smoothedDistance
                maxDistance = smoothedDistance
            }
        }

        lastDistance = smoothedDistance
    }

    func reset() {
        count = 0
        lastDistance = nil
        smoothedDistance = 0
        wentDown = false
        minDistance = .greatestFiniteMagnitude
        maxDistance = 0
    }
}

