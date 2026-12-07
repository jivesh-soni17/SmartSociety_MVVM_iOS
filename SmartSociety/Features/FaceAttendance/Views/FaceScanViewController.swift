import UIKit
import CoreLocation

final class FaceScanViewController: BaseViewController {
    
    private let viewModel = FaceAttendanceViewModel()
    private let faceManager = FaceRecognitionManager.shared
    
    private let networkStatusBanner: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.9)
        view.layer.cornerRadius = 14
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let networkStatusLabel: UILabel = {
        let label = UILabel()
        label.text = "🟢 Online Mode"
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let pendingSyncPillButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("💾 0 Offline Records", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 12, weight: .bold)
        btn.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.9)
        btn.layer.cornerRadius = 14
        btn.contentEdgeInsets = UIEdgeInsets(top: 4, left: 12, bottom: 4, right: 12)
        btn.isHidden = true
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let cameraContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .black
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let circleOverlayView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let instructionCardView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        view.layer.cornerRadius = 16
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let promptLabel: UILabel = {
        let label = UILabel()
        label.text = "Look directly into the camera"
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.textColor = .white
        label.textAlignment = .center
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let circularRingLayer = CAShapeLayer()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Face Biometric Attendance"
        faceManager.delegate = self
        pendingSyncPillButton.addTarget(self, action: #selector(didTapSyncNow), for: .touchUpInside)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        faceManager.updatePreviewFrame(cameraContainerView.bounds)
        drawCircularScanRing()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        _ = faceManager.setupCamera(in: cameraContainerView, cameraPosition: .front)
        faceManager.startSession()
        viewModel.refreshPendingCount()
        updateNetworkStatusUI(isOnline: viewModel.isOnline())
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        faceManager.stopSession()
    }
    
    override func setupUI() {
        view.addSubview(cameraContainerView)
        view.addSubview(networkStatusBanner)
        networkStatusBanner.addSubview(networkStatusLabel)
        view.addSubview(pendingSyncPillButton)
        view.addSubview(circleOverlayView)
        view.addSubview(instructionCardView)
        instructionCardView.addSubview(promptLabel)
        
        NSLayoutConstraint.activate([
            cameraContainerView.topAnchor.constraint(equalTo: view.topAnchor),
            cameraContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            cameraContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            cameraContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            networkStatusBanner.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            networkStatusBanner.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            networkStatusBanner.heightAnchor.constraint(equalToConstant: 28),
            
            networkStatusLabel.leadingAnchor.constraint(equalTo: networkStatusBanner.leadingAnchor, constant: 12),
            networkStatusLabel.trailingAnchor.constraint(equalTo: networkStatusBanner.trailingAnchor, constant: -12),
            networkStatusLabel.centerYAnchor.constraint(equalTo: networkStatusBanner.centerYAnchor),
            
            pendingSyncPillButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            pendingSyncPillButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            pendingSyncPillButton.heightAnchor.constraint(equalToConstant: 28),
            
            circleOverlayView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            circleOverlayView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -30),
            circleOverlayView.widthAnchor.constraint(equalToConstant: 280),
            circleOverlayView.heightAnchor.constraint(equalToConstant: 280),
            
            instructionCardView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -30),
            instructionCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            instructionCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            instructionCardView.heightAnchor.constraint(greaterThanOrEqualToConstant: 60),
            
            promptLabel.topAnchor.constraint(equalTo: instructionCardView.topAnchor, constant: 14),
            promptLabel.bottomAnchor.constraint(equalTo: instructionCardView.bottomAnchor, constant: -14),
            promptLabel.leadingAnchor.constraint(equalTo: instructionCardView.leadingAnchor, constant: 16),
            promptLabel.trailingAnchor.constraint(equalTo: instructionCardView.trailingAnchor, constant: -16)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onNetworkStatusChanged = { [weak self] isOnline in
            self?.updateNetworkStatusUI(isOnline: isOnline)
        }
        
        viewModel.onPendingCountChanged = { [weak self] count in
            guard let self = self else { return }
            if count > 0 {
                self.pendingSyncPillButton.isHidden = false
                self.pendingSyncPillButton.setTitle("💾 \(count) Offline (Sync)", for: .normal)
            } else {
                self.pendingSyncPillButton.isHidden = true
            }
        }
        
        viewModel.onAttendanceMarked = { [weak self] message, isOffline in
            guard let self = self else { return }
            let title = isOffline ? "Offline Recorded" : "Success"
            let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                self.navigationController?.popViewController(animated: true)
            })
            self.present(alert, animated: true)
        }
    }
    
    private func updateNetworkStatusUI(isOnline: Bool) {
        if isOnline {
            networkStatusBanner.backgroundColor = UIColor.systemGreen.withAlphaComponent(0.9)
            networkStatusLabel.text = "🟢 Online Mode"
        } else {
            networkStatusBanner.backgroundColor = UIColor.systemOrange.withAlphaComponent(0.9)
            networkStatusLabel.text = "🟠 Offline Mode (Local Storage)"
        }
    }
    
    @objc private func didTapSyncNow() {
        viewModel.manualForceSync()
    }
    
    private func drawCircularScanRing() {
        circularRingLayer.removeFromSuperlayer()
        
        let path = UIBezierPath(ovalIn: circleOverlayView.bounds)
        circularRingLayer.path = path.cgPath
        circularRingLayer.fillColor = UIColor.clear.cgColor
        circularRingLayer.strokeColor = UIColor.white.withAlphaComponent(0.8).cgColor
        circularRingLayer.lineWidth = 4.0
        circleOverlayView.layer.addSublayer(circularRingLayer)
    }
}

// MARK: - FaceRecognitionDelegate
extension FaceScanViewController: FaceRecognitionDelegate {
    func didUpdateFaceQuality(result: FaceQualityResult) {
        promptLabel.text = result.prompt.rawValue
        
        if result.isQualityAcceptable {
            circularRingLayer.strokeColor = UIColor.systemGreen.cgColor
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        } else {
            circularRingLayer.strokeColor = UIColor.white.withAlphaComponent(0.8).cgColor
        }
    }
    
    func didCompleteFaceVerification(croppedImage: UIImage, fullImage: UIImage) {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        promptLabel.text = "Verifying & Saving..."
        viewModel.submitFaceVerification(croppedFace: croppedImage, fullImage: fullImage)
    }
}
