import UIKit
import MapKit
import CoreLocation

final class LiveDeliveryTrackingViewController: BaseViewController {
    
    private let viewModel = DeliveryTrackingViewModel()
    private var driverAnnotation: MKPointAnnotation?
    private var gateAnnotation: MKPointAnnotation?
    private var destinationAnnotation: MKPointAnnotation?
    private var routePolyline: MKPolyline?
    
    // MARK: - UI Components
    private let mapView: MKMapView = {
        let map = MKMapView()
        map.showsUserLocation = true
        map.showsCompass = true
        map.showsScale = true
        map.translatesAutoresizingMaskIntoConstraints = false
        return map
    }()
    
    private let topBackHeaderView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.systemBackground.withAlphaComponent(0.9)
        view.layer.cornerRadius = 22
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.12
        view.layer.shadowRadius = 8
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private lazy var backButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .bold)
        btn.setImage(UIImage(systemName: "chevron.left", withConfiguration: config), for: .normal)
        btn.tintColor = .textPrimary
        btn.addTarget(self, action: #selector(didTapBack), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let headerTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Live Delivery & Cab Tracking"
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let livePulseIndicator: UIView = {
        let view = UIView()
        view.backgroundColor = .successGreen
        view.layer.cornerRadius = 5
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // Horizontal Delivery Switcher (Swiggy / Uber / Blinkit)
    private lazy var partnerCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.itemSize = CGSize(width: 140, height: 50)
        layout.minimumInteritemSpacing = 10
        layout.sectionInset = UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.showsHorizontalScrollIndicator = false
        cv.delegate = self
        cv.dataSource = self
        cv.register(DeliveryPartnerTabCell.self, forCellWithReuseIdentifier: DeliveryPartnerTabCell.reuseIdentifier)
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    // Floating Bottom Status Sheet
    private let bottomCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackground
        view.makeCard(cornerRadius: 24)
        view.addBorder(color: .borderLight, width: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let partnerLogoView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 24
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let partnerIconImageView: UIImageView = {
        let iv = UIImageView()
        iv.tintColor = .white
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let orderTitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 17, weight: .bold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let orderSubtitleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let etaBadgeContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.primaryBrand.withAlphaComponent(0.12)
        view.layer.cornerRadius = 10
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let etaLabel: UILabel = {
        let label = UILabel()
        label.text = "ETA: 8 mins"
        label.font = .systemFont(ofSize: 13, weight: .bold)
        label.textColor = .primaryBrand
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // Driver Details Container
    private let driverRowView: UIView = {
        let view = UIView()
        view.backgroundColor = .secondarySystemBackground
        view.layer.cornerRadius = 14
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let driverAvatarImageView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .medium)
        iv.image = UIImage(systemName: "person.circle.fill", withConfiguration: config)
        iv.tintColor = .primaryBrand
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let driverNameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let driverVehicleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var callDriverButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .semibold)
        btn.setImage(UIImage(systemName: "phone.fill", withConfiguration: config), for: .normal)
        btn.tintColor = .white
        btn.backgroundColor = .successGreen
        btn.layer.cornerRadius = 20
        btn.addTarget(self, action: #selector(didTapCallDriver), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    // Gate Pass OTP & Fast Approval
    private let gateOtpContainer: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.primaryBrand.withAlphaComponent(0.08)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let gateOtpTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Gate Entry PIN"
        label.font = .systemFont(ofSize: 11, weight: .semibold)
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let gateOtpValueLabel: UILabel = {
        let label = UILabel()
        label.text = "5824"
        label.font = .systemFont(ofSize: 20, weight: .heavy)
        label.textColor = .primaryBrand
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var approveGatePassButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Approve at Gate", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 14
        btn.addTarget(self, action: #selector(didTapApproveGatePass), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    // MARK: - Lifecycle
    override func setupUI() {
        view.backgroundColor = .systemBackground
        navigationController?.setNavigationBarHidden(true, animated: false)
        
        mapView.delegate = self
        view.addSubview(mapView)
        
        view.addSubview(topBackHeaderView)
        topBackHeaderView.addSubview(backButton)
        topBackHeaderView.addSubview(livePulseIndicator)
        topBackHeaderView.addSubview(headerTitleLabel)
        
        view.addSubview(partnerCollectionView)
        
        view.addSubview(bottomCardView)
        bottomCardView.addSubview(partnerLogoView)
        partnerLogoView.addSubview(partnerIconImageView)
        bottomCardView.addSubview(orderTitleLabel)
        bottomCardView.addSubview(orderSubtitleLabel)
        bottomCardView.addSubview(etaBadgeContainer)
        etaBadgeContainer.addSubview(etaLabel)
        
        bottomCardView.addSubview(driverRowView)
        driverRowView.addSubview(driverAvatarImageView)
        driverRowView.addSubview(driverNameLabel)
        driverRowView.addSubview(driverVehicleLabel)
        driverRowView.addSubview(callDriverButton)
        
        bottomCardView.addSubview(gateOtpContainer)
        gateOtpContainer.addSubview(gateOtpTitleLabel)
        gateOtpContainer.addSubview(gateOtpValueLabel)
        bottomCardView.addSubview(approveGatePassButton)
        
        NSLayoutConstraint.activate([
            mapView.topAnchor.constraint(equalTo: view.topAnchor),
            mapView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            mapView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            mapView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            topBackHeaderView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            topBackHeaderView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            topBackHeaderView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            topBackHeaderView.heightAnchor.constraint(equalToConstant: 48),
            
            backButton.leadingAnchor.constraint(equalTo: topBackHeaderView.leadingAnchor, constant: 12),
            backButton.centerYAnchor.constraint(equalTo: topBackHeaderView.centerYAnchor),
            backButton.widthAnchor.constraint(equalToConstant: 32),
            backButton.heightAnchor.constraint(equalToConstant: 32),
            
            livePulseIndicator.leadingAnchor.constraint(equalTo: backButton.trailingAnchor, constant: 8),
            livePulseIndicator.centerYAnchor.constraint(equalTo: topBackHeaderView.centerYAnchor),
            livePulseIndicator.widthAnchor.constraint(equalToConstant: 10),
            livePulseIndicator.heightAnchor.constraint(equalToConstant: 10),
            
            headerTitleLabel.leadingAnchor.constraint(equalTo: livePulseIndicator.trailingAnchor, constant: 8),
            headerTitleLabel.centerYAnchor.constraint(equalTo: topBackHeaderView.centerYAnchor),
            headerTitleLabel.trailingAnchor.constraint(equalTo: topBackHeaderView.trailingAnchor, constant: -12),
            
            partnerCollectionView.topAnchor.constraint(equalTo: topBackHeaderView.bottomAnchor, constant: 10),
            partnerCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            partnerCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            partnerCollectionView.heightAnchor.constraint(equalToConstant: 54),
            
            bottomCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            bottomCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            bottomCardView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
            
            partnerLogoView.topAnchor.constraint(equalTo: bottomCardView.topAnchor, constant: 16),
            partnerLogoView.leadingAnchor.constraint(equalTo: bottomCardView.leadingAnchor, constant: 16),
            partnerLogoView.widthAnchor.constraint(equalToConstant: 48),
            partnerLogoView.heightAnchor.constraint(equalToConstant: 48),
            
            partnerIconImageView.centerXAnchor.constraint(equalTo: partnerLogoView.centerXAnchor),
            partnerIconImageView.centerYAnchor.constraint(equalTo: partnerLogoView.centerYAnchor),
            partnerIconImageView.widthAnchor.constraint(equalToConstant: 24),
            partnerIconImageView.heightAnchor.constraint(equalToConstant: 24),
            
            orderTitleLabel.topAnchor.constraint(equalTo: bottomCardView.topAnchor, constant: 16),
            orderTitleLabel.leadingAnchor.constraint(equalTo: partnerLogoView.trailingAnchor, constant: 12),
            orderTitleLabel.trailingAnchor.constraint(equalTo: etaBadgeContainer.leadingAnchor, constant: -8),
            
            orderSubtitleLabel.topAnchor.constraint(equalTo: orderTitleLabel.bottomAnchor, constant: 4),
            orderSubtitleLabel.leadingAnchor.constraint(equalTo: partnerLogoView.trailingAnchor, constant: 12),
            orderSubtitleLabel.trailingAnchor.constraint(equalTo: etaBadgeContainer.leadingAnchor, constant: -8),
            
            etaBadgeContainer.topAnchor.constraint(equalTo: bottomCardView.topAnchor, constant: 16),
            etaBadgeContainer.trailingAnchor.constraint(equalTo: bottomCardView.trailingAnchor, constant: -16),
            etaBadgeContainer.heightAnchor.constraint(equalToConstant: 32),
            
            etaLabel.topAnchor.constraint(equalTo: etaBadgeContainer.topAnchor, constant: 6),
            etaLabel.bottomAnchor.constraint(equalTo: etaBadgeContainer.bottomAnchor, constant: -6),
            etaLabel.leadingAnchor.constraint(equalTo: etaBadgeContainer.leadingAnchor, constant: 10),
            etaLabel.trailingAnchor.constraint(equalTo: etaBadgeContainer.trailingAnchor, constant: -10),
            
            driverRowView.topAnchor.constraint(equalTo: partnerLogoView.bottomAnchor, constant: 16),
            driverRowView.leadingAnchor.constraint(equalTo: bottomCardView.leadingAnchor, constant: 16),
            driverRowView.trailingAnchor.constraint(equalTo: bottomCardView.trailingAnchor, constant: -16),
            driverRowView.heightAnchor.constraint(equalToConstant: 60),
            
            driverAvatarImageView.leadingAnchor.constraint(equalTo: driverRowView.leadingAnchor, constant: 12),
            driverAvatarImageView.centerYAnchor.constraint(equalTo: driverRowView.centerYAnchor),
            driverAvatarImageView.widthAnchor.constraint(equalToConstant: 36),
            driverAvatarImageView.heightAnchor.constraint(equalToConstant: 36),
            
            driverNameLabel.topAnchor.constraint(equalTo: driverRowView.topAnchor, constant: 10),
            driverNameLabel.leadingAnchor.constraint(equalTo: driverAvatarImageView.trailingAnchor, constant: 10),
            driverNameLabel.trailingAnchor.constraint(equalTo: callDriverButton.leadingAnchor, constant: -8),
            
            driverVehicleLabel.topAnchor.constraint(equalTo: driverNameLabel.bottomAnchor, constant: 2),
            driverVehicleLabel.leadingAnchor.constraint(equalTo: driverAvatarImageView.trailingAnchor, constant: 10),
            driverVehicleLabel.trailingAnchor.constraint(equalTo: callDriverButton.leadingAnchor, constant: -8),
            
            callDriverButton.trailingAnchor.constraint(equalTo: driverRowView.trailingAnchor, constant: -10),
            callDriverButton.centerYAnchor.constraint(equalTo: driverRowView.centerYAnchor),
            callDriverButton.widthAnchor.constraint(equalToConstant: 40),
            callDriverButton.heightAnchor.constraint(equalToConstant: 40),
            
            gateOtpContainer.topAnchor.constraint(equalTo: driverRowView.bottomAnchor, constant: 14),
            gateOtpContainer.leadingAnchor.constraint(equalTo: bottomCardView.leadingAnchor, constant: 16),
            gateOtpContainer.widthAnchor.constraint(equalToConstant: 110),
            gateOtpContainer.heightAnchor.constraint(equalToConstant: 50),
            gateOtpContainer.bottomAnchor.constraint(equalTo: bottomCardView.bottomAnchor, constant: -16),
            
            gateOtpTitleLabel.topAnchor.constraint(equalTo: gateOtpContainer.topAnchor, constant: 6),
            gateOtpTitleLabel.centerXAnchor.constraint(equalTo: gateOtpContainer.centerXAnchor),
            
            gateOtpValueLabel.topAnchor.constraint(equalTo: gateOtpTitleLabel.bottomAnchor, constant: 1),
            gateOtpValueLabel.centerXAnchor.constraint(equalTo: gateOtpContainer.centerXAnchor),
            
            approveGatePassButton.leadingAnchor.constraint(equalTo: gateOtpContainer.trailingAnchor, constant: 12),
            approveGatePassButton.trailingAnchor.constraint(equalTo: bottomCardView.trailingAnchor, constant: -16),
            approveGatePassButton.centerYAnchor.constraint(equalTo: gateOtpContainer.centerYAnchor),
            approveGatePassButton.heightAnchor.constraint(equalToConstant: 50)
        ])
        
        startPulseAnimation()
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onDeliveriesUpdated = { [weak self] in
            guard let self = self else { return }
            self.partnerCollectionView.reloadData()
            self.updateSelectedDeliveryUI()
            self.plotRouteOnMap()
        }
        
        viewModel.onSelectedDeliveryLocationUpdated = { [weak self] coord, bearing, eta in
            guard let self = self else { return }
            self.animateDriverMarker(to: coord, bearing: bearing)
            self.etaLabel.text = "ETA: \(eta) mins"
        }
        
        viewModel.onGateApproved = { [weak self] orderId in
            self?.showToast(message: "Gate Pass successfully approved! Guard alerted.")
        }
        
        viewModel.fetchActiveDeliveries()
    }
    
    // MARK: - UI Updates
    private func updateSelectedDeliveryUI() {
        guard let delivery = viewModel.selectedDelivery else { return }
        
        orderTitleLabel.text = delivery.partnerType.displayName
        orderSubtitleLabel.text = delivery.orderDescription
        etaLabel.text = "ETA: \(delivery.etaMinutes) mins"
        
        partnerLogoView.backgroundColor = UIColor(hex: delivery.partnerType.brandColorHex)
        partnerIconImageView.image = UIImage(systemName: delivery.partnerType.systemIcon)
        
        driverNameLabel.text = "\(delivery.driverName) • ⭐ \(String(format: "%.1f", delivery.driverRating ?? 4.8))"
        driverVehicleLabel.text = delivery.vehicleNumber ?? "Delivery Partner"
        gateOtpValueLabel.text = delivery.gateOTP
        
        if delivery.gateStatus == .gateApproved {
            approveGatePassButton.setTitle("✓ Approved", for: .normal)
            approveGatePassButton.backgroundColor = .successGreen
            approveGatePassButton.isEnabled = false
        } else {
            approveGatePassButton.setTitle("Approve at Gate", for: .normal)
            approveGatePassButton.backgroundColor = .primaryBrand
            approveGatePassButton.isEnabled = true
        }
    }
    
    private func plotRouteOnMap() {
        guard let delivery = viewModel.selectedDelivery else { return }
        
        mapView.removeAnnotations(mapView.annotations)
        if let polyline = routePolyline {
            mapView.removeOverlay(polyline)
        }
        
        // Driver Marker
        let driver = MKPointAnnotation()
        driver.coordinate = delivery.driverCurrentLocation.clLocationCoordinate2D
        driver.title = "\(delivery.partnerType.displayName) - \(delivery.driverName)"
        driver.subtitle = delivery.vehicleNumber
        self.driverAnnotation = driver
        mapView.addAnnotation(driver)
        
        // Main Gate Marker
        let gate = MKPointAnnotation()
        gate.coordinate = delivery.societyGateLocation.clLocationCoordinate2D
        gate.title = "Society Main Gate"
        self.gateAnnotation = gate
        mapView.addAnnotation(gate)
        
        // Tower Destination
        let tower = MKPointAnnotation()
        tower.coordinate = delivery.destinationTowerLocation.clLocationCoordinate2D
        tower.title = "Your Tower"
        self.destinationAnnotation = tower
        mapView.addAnnotation(tower)
        
        // Polyline
        if let coords = delivery.routePolylineCoordinates, !coords.isEmpty {
            let clCoords = coords.map { $0.clLocationCoordinate2D }
            let polyline = MKPolyline(coordinates: clCoords, count: clCoords.count)
            self.routePolyline = polyline
            mapView.addOverlay(polyline)
        }
        
        // Zoom Map
        let midLat = (delivery.driverCurrentLocation.latitude + delivery.societyGateLocation.latitude) / 2
        let midLng = (delivery.driverCurrentLocation.longitude + delivery.societyGateLocation.longitude) / 2
        let center = CLLocationCoordinate2D(latitude: midLat, longitude: midLng)
        let region = MKCoordinateRegion(center: center, latitudinalMeters: 2500, longitudinalMeters: 2500)
        mapView.setRegion(region, animated: true)
    }
    
    private func animateDriverMarker(to newCoord: CLLocationCoordinate2D, bearing: Double) {
        guard let annotation = driverAnnotation else { return }
        UIView.animate(withDuration: 1.5, delay: 0, options: [.curveLinear]) {
            annotation.coordinate = newCoord
        }
    }
    
    private func startPulseAnimation() {
        UIView.animate(withDuration: 0.8, delay: 0, options: [.repeat, .autoreverse], animations: {
            self.livePulseIndicator.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
            self.livePulseIndicator.alpha = 0.5
        }, completion: nil)
    }
    
    // MARK: - Actions
    @objc private func didTapBack() {
        navigationController?.popViewController(animated: true)
    }
    
    @objc private func didTapCallDriver() {
        guard let phone = viewModel.selectedDelivery?.driverPhone else { return }
        viewModel.callDriver(phone: phone)
    }
    
    @objc private func didTapApproveGatePass() {
        guard let orderId = viewModel.selectedDelivery?.orderId else { return }
        viewModel.approveGatePass(for: orderId)
    }
}

// MARK: - UICollectionView Delegate & DataSource
extension LiveDeliveryTrackingViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.activeDeliveries.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: DeliveryPartnerTabCell.reuseIdentifier, for: indexPath) as! DeliveryPartnerTabCell
        let item = viewModel.activeDeliveries[indexPath.item]
        let isSelected = (item.orderId == viewModel.selectedDelivery?.orderId)
        cell.configure(with: item, isSelected: isSelected)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        viewModel.selectDelivery(at: indexPath.item)
    }
}

// MARK: - MKMapViewDelegate
extension LiveDeliveryTrackingViewController: MKMapViewDelegate {
    func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
        if let polyline = overlay as? MKPolyline {
            let renderer = MKPolylineRenderer(polyline: polyline)
            renderer.strokeColor = .primaryBrand
            renderer.lineWidth = 4.5
            renderer.lineDashPattern = [10, 5]
            return renderer
        }
        return MKOverlayRenderer(overlay: overlay)
    }
    
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
        if annotation is MKUserLocation { return nil }
        
        let identifier = "TrackingAnnotation"
        var annotationView = mapView.dequeueReusableAnnotationView(withIdentifier: identifier) as? MKMarkerAnnotationView
        if annotationView == nil {
            annotationView = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: identifier)
            annotationView?.canShowCallout = true
        } else {
            annotationView?.annotation = annotation
        }
        
        if annotation === driverAnnotation {
            let brandColor = UIColor(hex: viewModel.selectedDelivery?.partnerType.brandColorHex ?? "#2563EB")
            annotationView?.markerTintColor = brandColor
            annotationView?.glyphImage = UIImage(systemName: viewModel.selectedDelivery?.partnerType.systemIcon ?? "car.fill")
        } else if annotation === gateAnnotation {
            annotationView?.markerTintColor = .systemOrange
            annotationView?.glyphImage = UIImage(systemName: "door.left.hand.open")
        } else {
            annotationView?.markerTintColor = .primaryBrand
            annotationView?.glyphImage = UIImage(systemName: "building.2.fill")
        }
        
        return annotationView
    }
}

// MARK: - Partner Tab Cell
final class DeliveryPartnerTabCell: UICollectionViewCell {
    static let reuseIdentifier = "DeliveryPartnerTabCell"
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.layer.cornerRadius = 14
        contentView.addBorder(color: .borderLight, width: 1.0)
        
        contentView.addSubview(iconImageView)
        contentView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            iconImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconImageView.widthAnchor.constraint(equalToConstant: 20),
            iconImageView.heightAnchor.constraint(equalToConstant: 20),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.trailingAnchor, constant: 6),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -10),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with item: DeliveryOrderModel, isSelected: Bool) {
        titleLabel.text = item.partnerType.displayName
        iconImageView.image = UIImage(systemName: item.partnerType.systemIcon)
        
        if isSelected {
            let brandColor = UIColor(hex: item.partnerType.brandColorHex)
            contentView.backgroundColor = brandColor
            titleLabel.textColor = .white
            iconImageView.tintColor = .white
            contentView.layer.borderColor = brandColor.cgColor
        } else {
            contentView.backgroundColor = .cardBackground
            titleLabel.textColor = .textPrimary
            iconImageView.tintColor = .textSecondary
            contentView.layer.borderColor = UIColor.borderLight.cgColor
        }
    }
}
