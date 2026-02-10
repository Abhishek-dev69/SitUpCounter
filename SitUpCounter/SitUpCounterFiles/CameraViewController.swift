import UIKit
import AVFoundation
import Vision

final class CameraViewController: UIViewController {

    // MARK: Camera
    private let session = AVCaptureSession()
    private let videoOutput = AVCaptureVideoDataOutput()
    private let sessionQueue = DispatchQueue(label: "camera.session.queue")

    // MARK: Logic
    private let counter = SitUpCounter()
    private var isSessionRunning = false

    // MARK: UI
    private let skeletonView = SkeletonView()
    private let countLabel = UILabel()
    private let stopButton = UIButton(type: .system)

    // MARK: Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        setupUI()
        setupCamera()

        // ✅ START CAMERA ON BACKGROUND THREAD
        sessionQueue.async { [weak self] in
            self?.session.startRunning()
            self?.isSessionRunning = true
        }
    }

    // MARK: Camera Setup
    private func setupCamera() {
        sessionQueue.async { [weak self] in
            guard let self else { return }

            self.session.beginConfiguration()
            self.session.sessionPreset = .high

            guard let device = AVCaptureDevice.default(
                .builtInWideAngleCamera,
                for: .video,
                position: .front
            ),
            let input = try? AVCaptureDeviceInput(device: device),
            self.session.canAddInput(input)
            else { return }

            self.session.addInput(input)

            self.videoOutput.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String:
                kCVPixelFormatType_32BGRA
            ]
            self.videoOutput.setSampleBufferDelegate(
                self,
                queue: DispatchQueue(label: "video.frame.queue")
            )

            if self.session.canAddOutput(self.videoOutput) {
                self.session.addOutput(self.videoOutput)
            }

            self.session.commitConfiguration()

            // Preview must be on main thread
            DispatchQueue.main.async {
                let preview = AVCaptureVideoPreviewLayer(session: self.session)
                preview.videoGravity = .resizeAspectFill
                preview.frame = self.view.bounds
                self.view.layer.insertSublayer(preview, at: 0)
            }
        }
    }

    // MARK: UI Setup
    private func setupUI() {
        skeletonView.frame = view.bounds
        skeletonView.backgroundColor = .clear
        view.addSubview(skeletonView)

        countLabel.frame = CGRect(x: 20, y: 60, width: 200, height: 60)
        countLabel.textColor = .white
        countLabel.font = .boldSystemFont(ofSize: 36)
        countLabel.text = "0"
        view.addSubview(countLabel)

        stopButton.setTitle("STOP", for: .normal)
        stopButton.frame = CGRect(
            x: view.bounds.midX - 70,
            y: view.bounds.height - 100,
            width: 140,
            height: 55
        )
        stopButton.backgroundColor = .systemRed
        stopButton.setTitleColor(.white, for: .normal)
        stopButton.layer.cornerRadius = 12
        stopButton.titleLabel?.font = .boldSystemFont(ofSize: 20)
        stopButton.addTarget(self, action: #selector(stopSession), for: .touchUpInside)
        view.addSubview(stopButton)
    }

    // MARK: Stop Button
    @objc private func stopSession() {
        guard isSessionRunning else { return }
        isSessionRunning = false

        // ✅ STOP CAMERA ON BACKGROUND THREAD
        sessionQueue.async { [weak self] in
            self?.session.stopRunning()
        }

        DispatchQueue.main.async {
            let alert = UIAlertController(
                title: "Session Finished",
                message: "You completed \(self.counter.count) sit-ups 💪",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            self.present(alert, animated: true)
        }
    }
}

// MARK: - Frame Processing
extension CameraViewController: AVCaptureVideoDataOutputSampleBufferDelegate {

    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {

        guard isSessionRunning,
              let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer)
        else { return }

        let request = VNDetectHumanBodyPoseRequest { [weak self] request, _ in
            guard let self,
                  let observation = request.results?.first as? VNHumanBodyPoseObservation
            else { return }

            DispatchQueue.main.async {
                self.counter.process(observation: observation)
                self.countLabel.text = "\(self.counter.count)"
                self.skeletonView.update(observation: observation)
            }
        }

        let handler = VNImageRequestHandler(
            cvPixelBuffer: pixelBuffer,
            orientation: .leftMirrored
        )

        try? handler.perform([request])
    }
}

