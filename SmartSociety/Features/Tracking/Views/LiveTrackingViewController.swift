import UIKit
import MapKit
import CoreLocation

final class LiveTrackingViewController: BaseViewController {
    
    private let viewModel = TrackingViewModel()
    
    private lazy var mapView: MKMapView = {
        let map = MKMapView()
        map.delegate = self
        map.showsUserLocation = true
        map.userTrackingMode = .follow
        map.translatesAutoresizingMaskIntoConstraints = false
        return map
    }()
    
    private let statusInfoCard: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackground
        view.makeCard(cornerRadius: 16)
        view.addBorder(color: .borderLight, width: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let statusTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Campus Geofence Status"
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statusValueLabel: UILabel = {
        let label = UILabel()
        label.text = "Checking GPS Location..."
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let distanceLabel: UILabel = {
        let label = UILabel()
        label.text = "Distance from Gate: -- m"
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = .primaryBrand
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var geofenceOverlay: MKCircle?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Live Campus Tracking"
        
        // Example society center: 23.0225° N, 72.5714° E (Ahmedabad)
        let societyCenter = CLLocationCoordinate2D(latitude: 23.0225, longitude: 72.5714)
        viewModel.startSocietyCampusTracking(campusCenter: societyCenter, radiusMeters: 400.0)
        
        addGeofenceCircle(center: societyCenter, radius: 400.0)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        viewModel.stopTracking()
    }
    
    override func setupUI() {
        view.addSubview(mapView)
        view.addSubview(statusInfoCard)
        statusInfoCard.addSubview(statusTitleLabel)
        statusInfoCard.addSubview(statusValueLabel)
        statusInfoCard.addSubview(distanceLabel)
        
        NSLayoutConstraint.activate([
            mapView.topAnchor.constraint(equalTo: view.topAnchor),
            mapView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            mapView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            statusInfoCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statusInfoCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            statusInfoCard.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            statusInfoCard.heightAnchor.constraint(equalToConstant: 100),
            
            statusTitleLabel.topAnchor.constraint(equalTo: statusInfoCard.topAnchor, constant: 14),
            statusTitleLabel.leadingAnchor.constraint(equalTo: statusInfoCard.leadingAnchor, constant: 16),
            
            statusValueLabel.topAnchor.constraint(equalTo: statusTitleLabel.bottomAnchor, constant: 4),
            statusValueLabel.leadingAnchor.constraint(equalTo: statusTitleLabel.leadingAnchor),
            statusValueLabel.trailingAnchor.constraint(equalTo: statusInfoCard.trailingAnchor, constant: -16),
            
            distanceLabel.topAnchor.constraint(equalTo: statusValueLabel.bottomAnchor, constant: 6),
            distanceLabel.leadingAnchor.constraint(equalTo: statusTitleLabel.leadingAnchor)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onLocationUpdated = { [weak self] coord in
            let region = MKCoordinateRegion(center: coord, latitudinalMeters: 1000, longitudinalMeters: 1000)
            self?.mapView.setRegion(region, animated: true)
        }
        
        viewModel.onGeofenceStatusChanged = { [weak self] isInside, distance in
            guard let self = self else { return }
            if isInside {
                self.statusValueLabel.text = "🟢 Inside Society Boundary"
                self.statusValueLabel.textColor = .systemGreen
            } else {
                self.statusValueLabel.text = "🔴 Outside Society Boundary"
                self.statusValueLabel.textColor = .dangerRed
            }
            self.distanceLabel.text = String(format: "Distance from Center: %.1f meters", distance)
        }
    }
    
    private func addGeofenceCircle(center: CLLocationCoordinate2D, radius: Double) {
        if let existing = geofenceOverlay {
            mapView.removeOverlay(existing)
        }
        let circle = MKCircle(center: center, radius: radius)
        geofenceOverlay = circle
        mapView.addOverlay(circle)
    }
}

// MARK: - MKMapViewDelegate
extension LiveTrackingViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        if let circleOverlay = overlay as? MKCircle {
            let renderer = MKCircleRenderer(circle: circleOverlay)
            renderer.fillColor = UIColor.primaryBrand.withAlphaComponent(0.15)
            renderer.strokeColor = UIColor.primaryBrand
            renderer.lineWidth = 2.0
            return renderer
        }
        return MKOverlayRenderer(overlay: overlay)
    }
}
