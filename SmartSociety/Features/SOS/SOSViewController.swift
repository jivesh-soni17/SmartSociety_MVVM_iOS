import UIKit
import CoreLocation

final class SOSViewController: BaseViewController, CLLocationManagerDelegate {
    
    private let viewModel = SOSViewModel()
    private let locationManager = CLLocationManager()
    private var currentLocation: CLLocationCoordinate2D?
    
    private let warningLabel: UILabel = {
        let label = UILabel()
        label.text = "EMERGENCY PANIC BUTTON"
        label.font = .systemFont(ofSize: 22, weight: .black)
        label.textColor = .dangerRed
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let infoLabel: UILabel = {
        let label = UILabel()
        label.text = "Tapping SOS triggers an immediate siren, broadcasts your flat number & GPS coordinates to the Main Gate Security Guard and Management Committee."
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .textSecondary
        label.textAlignment = .center
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var panicButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("SOS", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 42, weight: .black)
        btn.backgroundColor = .dangerRed
        btn.layer.cornerRadius = 90
        btn.makeCard()
        btn.addTarget(self, action: #selector(didTapSOS), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var stopButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Dismiss Siren", for: .normal)
        btn.setTitleColor(.textPrimary, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .semibold)
        btn.backgroundColor = .cardBackground
        btn.layer.cornerRadius = 10
        btn.addBorder(color: .borderLight, width: 1.0)
        btn.addTarget(self, action: #selector(didTapStop), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Emergency SOS"
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    override func setupUI() {
        view.addSubview(warningLabel)
        view.addSubview(infoLabel)
        view.addSubview(panicButton)
        view.addSubview(stopButton)
        
        NSLayoutConstraint.activate([
            warningLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            warningLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            warningLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            infoLabel.topAnchor.constraint(equalTo: warningLabel.bottomAnchor, constant: 16),
            infoLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            infoLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            
            panicButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            panicButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            panicButton.widthAnchor.constraint(equalToConstant: 180),
            panicButton.heightAnchor.constraint(equalToConstant: 180),
            
            stopButton.topAnchor.constraint(equalTo: panicButton.bottomAnchor, constant: 40),
            stopButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stopButton.widthAnchor.constraint(equalToConstant: 160),
            stopButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onAlertBroadcasted = { [weak self] message in
            self?.showToast(message: message)
        }
    }
    
    @objc private func didTapSOS() {
        // Animate button pulsing
        UIView.animate(withDuration: 0.15, animations: {
            self.panicButton.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }) { _ in
            UIView.animate(withDuration: 0.15) {
                self.panicButton.transform = .identity
            }
        }
        
        viewModel.triggerEmergencySOS(type: "Medical / Fire / Security Alert", location: currentLocation)
    }
    
    @objc private func didTapStop() {
        viewModel.stopSiren()
        showToast(message: "Siren stopped")
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        currentLocation = locations.first?.coordinate
    }
}
