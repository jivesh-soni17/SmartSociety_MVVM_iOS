import UIKit
import AVFoundation
import Vision

public enum FaceLivenessPrompt: String {
    case lookingStraight = "Look directly into the camera"
    case blinkEyes = "Please blink your eyes"
    case turnHeadLeft = "Turn your head slightly left"
    case turnHeadRight = "Turn your head slightly right"
    case smile = "Please smile"
    case faceTooFar = "Move your face closer to the circle"
    case faceTooClose = "Move your face slightly back"
    case multipleFaces = "Only one person should be in the frame"
    case noFaceDetected = "No face detected in the frame"
    case verified = "Face Verified Successfully!"
}

public struct FaceQualityResult {
    public let isQualityAcceptable: Bool
    public let faceBounds: CGRect
    public let faceConfidence: Float
    public let rollAngle: Double? // Head tilt
    public let yawAngle: Double?  // Head turn
    public let croppedFaceImage: UIImage?
    public let prompt: FaceLivenessPrompt
}

public protocol FaceRecognitionDelegate: AnyObject {
    func didUpdateFaceQuality(result: FaceQualityResult)
    func didCompleteFaceVerification(croppedImage: UIImage, fullImage: UIImage)
}

public final class FaceRecognitionManager: NSObject {
    
    public static let shared = FaceRecognitionManager()
    
    public weak var delegate: FaceRecognitionDelegate?
    
    private let captureSession = AVCaptureSession()
    private var videoOutput = AVCaptureVideoDataOutput()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private let sequenceHandler = VNSequenceRequestHandler()
    
    private var isProcessingFrame = false
    private var isVerificationCompleted = false
    
    public override init() {
        super.init()
    }
    
    // MARK: - Camera Setup
    public func setupCamera(in previewContainer: UIView, cameraPosition: AVCaptureDevice.Position = .front) -> Bool {
        captureSession.beginConfiguration()
        captureSession.sessionPreset = .high
        
        // Remove existing inputs
        captureSession.inputs.forEach { captureSession.removeInput($0) }
        captureSession.outputs.forEach { captureSession.removeOutput($0) }
        
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: cameraPosition),
              let input = try? AVCaptureDeviceInput(device: camera) else {
            captureSession.commitConfiguration()
            return false
        }
        
        if captureSession.canAddInput(input) {
            captureSession.addInput(input)
        }
        
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "com.smartsociety.face.processingQueue"))
        videoOutput.alwaysDiscardsLateVideoFrames = true
        
        if captureSession.canAddOutput(videoOutput) {
            captureSession.addOutput(videoOutput)
        }
        
        captureSession.commitConfiguration()
        
        // Setup Preview Layer
        let layer = AVCaptureVideoPreviewLayer(session: captureSession)
        layer.videoGravity = .resizeAspectFill
        layer.frame = previewContainer.bounds
        previewContainer.layer.insertSublayer(layer, at: 0)
        self.previewLayer = layer
        
        return true
    }
    
    public func updatePreviewFrame(_ bounds: CGRect) {
        previewLayer?.frame = bounds
    }
    
    public func startSession() {
        isVerificationCompleted = false
        if !captureSession.isRunning {
            DispatchQueue.global(qos: .userInitiated).async { [weak self] in
                self?.captureSession.startRunning()
            }
        }
    }
    
    public func stopSession() {
        if captureSession.isRunning {
            captureSession.stopRunning()
        }
    }
    
    // MARK: - Vision Analysis
    private func processVisionFaceDetection(pixelBuffer: CVPixelBuffer) {
        let faceDetectionRequest = VNDetectFaceLandmarksRequest { [weak self] request, error in
            guard let self = self else { return }
            self.isProcessingFrame = false
            
            if let error = error {
                print("Face detection error: \(error.localizedDescription)")
                return
            }
            
            guard let results = request.results as? [VNFaceObservation], !results.isEmpty else {
                DispatchQueue.main.async {
                    self.delegate?.didUpdateFaceQuality(result: FaceQualityResult(
                        isQualityAcceptable: false,
                        faceBounds: .zero,
                        faceConfidence: 0.0,
                        rollAngle: nil,
                        yawAngle: nil,
                        croppedFaceImage: nil,
                        prompt: .noFaceDetected
                    ))
                }
                return
            }
            
            if results.count > 1 {
                DispatchQueue.main.async {
                    self.delegate?.didUpdateFaceQuality(result: FaceQualityResult(
                        isQualityAcceptable: false,
                        faceBounds: .zero,
                        faceConfidence: 0.0,
                        rollAngle: nil,
                        yawAngle: nil,
                        croppedFaceImage: nil,
                        prompt: .multipleFaces
                    ))
                }
                return
            }
            
            let face = results[0]
            self.evaluateFaceLivenessAndQuality(face: face, pixelBuffer: pixelBuffer)
        }
        
        let orientation: CGImagePropertyOrientation = .leftMirrored
        try? sequenceHandler.perform([faceDetectionRequest], on: pixelBuffer, orientation: orientation)
    }
    
    private func evaluateFaceLivenessAndQuality(face: VNFaceObservation, pixelBuffer: CVPixelBuffer) {
        let confidence = face.confidence
        let yaw = face.yaw?.doubleValue ?? 0.0
        let roll = face.roll?.doubleValue ?? 0.0
        let box = face.boundingBox
        
        var prompt: FaceLivenessPrompt = .lookingStraight
        var isAcceptable = false
        
        // 1. Check face size in frame (ratio)
        if box.width < 0.25 || box.height < 0.25 {
            prompt = .faceTooFar
        } else if box.width > 0.85 || box.height > 0.85 {
            prompt = .faceTooClose
        } else if abs(yaw) > 0.35 {
            prompt = yaw < 0 ? .turnHeadRight : .turnHeadLeft
        } else if confidence < 0.75 {
            prompt = .lookingStraight
        } else {
            // Quality is good!
            isAcceptable = true
            prompt = .verified
        }
        
        let fullImage = imageFromPixelBuffer(pixelBuffer: pixelBuffer)
        let croppedFace = fullImage != nil ? cropFace(from: fullImage!, boundingBox: box) : nil
        
        let qualityResult = FaceQualityResult(
            isQualityAcceptable: isAcceptable,
            faceBounds: box,
            faceConfidence: confidence,
            rollAngle: roll,
            yawAngle: yaw,
            croppedFaceImage: croppedFace,
            prompt: prompt
        )
        
        DispatchQueue.main.async {
            self.delegate?.didUpdateFaceQuality(result: qualityResult)
            
            if isAcceptable && !self.isVerificationCompleted, let full = fullImage, let crop = croppedFace {
                self.isVerificationCompleted = true
                self.stopSession()
                self.delegate?.didCompleteFaceVerification(croppedImage: crop, fullImage: full)
            }
        }
    }
    
    private func imageFromPixelBuffer(pixelBuffer: CVPixelBuffer) -> UIImage? {
        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        let context = CIContext()
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return nil }
        return UIImage(cgImage: cgImage, scale: 1.0, orientation: .right)
    }
    
    private func cropFace(from image: UIImage, boundingBox: CGRect) -> UIImage? {
        guard let cgImage = image.cgImage else { return nil }
        
        let width = CGFloat(cgImage.width)
        let height = CGFloat(cgImage.height)
        
        // Vision coordinates are normalized (0..1) with origin at bottom-left
        let x = boundingBox.origin.x * width
        let y = (1.0 - boundingBox.origin.y - boundingBox.height) * height
        let w = boundingBox.width * width
        let h = boundingBox.height * height
        
        // Add 20% margin around face
        let marginX = w * 0.15
        let marginY = h * 0.15
        
        let cropRect = CGRect(
            x: max(0, x - marginX),
            y: max(0, y - marginY),
            width: min(width, w + (marginX * 2)),
            height: min(height, h + (marginY * 2))
        )
        
        guard let cropped = cgImage.cropping(to: cropRect) else { return nil }
        return UIImage(cgImage: cropped, scale: image.scale, orientation: image.imageOrientation)
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate
extension FaceRecognitionManager: AVCaptureVideoDataOutputSampleBufferDelegate {
    public func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard !isProcessingFrame, !isVerificationCompleted else { return }
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        
        isProcessingFrame = true
        processVisionFaceDetection(pixelBuffer: pixelBuffer)
    }
}
