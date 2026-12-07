import UIKit

final class ParcelHubViewController: BaseViewController {
    
    private let viewModel = ParcelHubViewModel()
    
    // MARK: - UI Components
    private lazy var filterSegmentedControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["All", "Locker / Gate", "Expected", "History"])
        sc.selectedSegmentIndex = 0
        sc.selectedSegmentTintColor = .primaryBrand
        sc.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 13, weight: .semibold)], for: .selected)
        sc.addTarget(self, action: #selector(didChangeFilter), for: .valueChanged)
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()
    
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.showsVerticalScrollIndicator = false
        tv.delegate = self
        tv.dataSource = self
        tv.register(ParcelCardTableViewCell.self, forCellReuseIdentifier: ParcelCardTableViewCell.reuseIdentifier)
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private lazy var preApproveFloatingButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .bold)
        btn.setImage(UIImage(systemName: "plus", withConfiguration: config), for: .normal)
        btn.setTitle(" Pre-Approve Parcel", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.tintColor = .white
        btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 24
        btn.layer.shadowColor = UIColor.primaryBrand.cgColor
        btn.layer.shadowOpacity = 0.35
        btn.layer.shadowRadius = 8
        btn.layer.shadowOffset = CGSize(width: 0, height: 4)
        btn.addTarget(self, action: #selector(didTapPreApprove), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let emptyStateView: UIView = {
        let view = UIView()
        view.isHidden = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let emptyIconImageView: UIImageView = {
        let iv = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 48, weight: .light)
        iv.image = UIImage(systemName: "shippingbox", withConfiguration: config)
        iv.tintColor = .textSecondary
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let emptyTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "No parcels found in this section"
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .textSecondary
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // MARK: - Lifecycle
    override func setupUI() {
        title = "Amazon & Parcel Hub"
        view.backgroundColor = .systemGroupedBackground
        
        view.addSubview(filterSegmentedControl)
        view.addSubview(tableView)
        view.addSubview(preApproveFloatingButton)
        
        view.addSubview(emptyStateView)
        emptyStateView.addSubview(emptyIconImageView)
        emptyStateView.addSubview(emptyTitleLabel)
        
        NSLayoutConstraint.activate([
            filterSegmentedControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            filterSegmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            filterSegmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            filterSegmentedControl.heightAnchor.constraint(equalToConstant: 38),
            
            tableView.topAnchor.constraint(equalTo: filterSegmentedControl.bottomAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            preApproveFloatingButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            preApproveFloatingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -16),
            preApproveFloatingButton.heightAnchor.constraint(equalToConstant: 48),
            preApproveFloatingButton.widthAnchor.constraint(equalToConstant: 220),
            
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyStateView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            
            emptyIconImageView.topAnchor.constraint(equalTo: emptyStateView.topAnchor),
            emptyIconImageView.centerXAnchor.constraint(equalTo: emptyStateView.centerXAnchor),
            emptyIconImageView.widthAnchor.constraint(equalToConstant: 64),
            emptyIconImageView.heightAnchor.constraint(equalToConstant: 64),
            
            emptyTitleLabel.topAnchor.constraint(equalTo: emptyIconImageView.bottomAnchor, constant: 12),
            emptyTitleLabel.leadingAnchor.constraint(equalTo: emptyStateView.leadingAnchor),
            emptyTitleLabel.trailingAnchor.constraint(equalTo: emptyStateView.trailingAnchor),
            emptyTitleLabel.bottomAnchor.constraint(equalTo: emptyStateView.bottomAnchor)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onDataUpdated = { [weak self] in
            guard let self = self else { return }
            self.tableView.reloadData()
            self.emptyStateView.isHidden = !self.viewModel.filteredParcels.isEmpty
        }
        
        viewModel.onParcelPreApproved = { [weak self] in
            self?.showToast(message: "Delivery Pre-Approved! Security Guard alerted.")
        }
        
        viewModel.fetchParcels()
    }
    
    // MARK: - Actions
    @objc private func didChangeFilter() {
        viewModel.setFilter(index: filterSegmentedControl.selectedSegmentIndex)
    }
    
    @objc private func didTapPreApprove() {
        let sheet = PreApproveParcelSheetViewController()
        sheet.onPreApprovalSubmitted = { [weak self] courier, tracking, date in
            self?.viewModel.preApproveParcel(courier: courier, tracking: tracking, expectedDate: date)
        }
        if let sheetNav = sheet.sheetPresentationController {
            sheetNav.detents = [.medium(), .large()]
            sheetNav.prefersGrabberVisible = true
        }
        present(sheet, animated: true)
    }
}

// MARK: - UITableView Delegate & DataSource
extension ParcelHubViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.filteredParcels.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: ParcelCardTableViewCell.reuseIdentifier, for: indexPath) as! ParcelCardTableViewCell
        let item = viewModel.filteredParcels[indexPath.row]
        cell.configure(with: item)
        
        cell.onCollectTapped = { [weak self] in
            self?.viewModel.markAsCollected(parcelId: item.parcelId)
            self?.showToast(message: "Parcel marked as collected.")
        }
        
        cell.onCopyPinTapped = { [weak self] pin in
            UIPasteboard.general.string = pin
            self?.showToast(message: "Locker PIN \(pin) copied to clipboard!")
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}

// MARK: - Parcel Card TableViewCell
final class ParcelCardTableViewCell: UITableViewCell {
    static let reuseIdentifier = "ParcelCardTableViewCell"
    
    var onCollectTapped: (() -> Void)?
    var onCopyPinTapped: ((String) -> Void)?
    private var currentPIN: String?
    
    private let containerCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackground
        view.makeCard(cornerRadius: 18)
        view.addBorder(color: .borderLight, width: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let courierTagView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 8
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let courierNameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statusBadgeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .semibold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .bold)
        label.textColor = .textPrimary
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let trackingLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let arrivalTimeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // Smart Locker PIN Box
    private let pinBoxView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.primaryBrand.withAlphaComponent(0.08)
        view.layer.cornerRadius = 12
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let lockerTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "SMART LOCKER PIN"
        label.font = .systemFont(ofSize: 10, weight: .bold)
        label.textColor = .primaryBrand
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let pinDigitsLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 22, weight: .heavy)
        label.textColor = .primaryBrand
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var copyPinButton: UIButton = {
        let btn = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        btn.setImage(UIImage(systemName: "doc.on.doc", withConfiguration: config), for: .normal)
        btn.tintColor = .primaryBrand
        btn.addTarget(self, action: #selector(didTapCopyPin), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var actionButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.titleLabel?.font = .systemFont(ofSize: 13, weight: .bold)
        btn.layer.cornerRadius = 10
        btn.addTarget(self, action: #selector(didTapAction), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        
        contentView.addSubview(containerCardView)
        containerCardView.addSubview(courierTagView)
        courierTagView.addSubview(courierNameLabel)
        containerCardView.addSubview(statusBadgeLabel)
        
        containerCardView.addSubview(descriptionLabel)
        containerCardView.addSubview(trackingLabel)
        containerCardView.addSubview(arrivalTimeLabel)
        
        containerCardView.addSubview(pinBoxView)
        pinBoxView.addSubview(lockerTitleLabel)
        pinBoxView.addSubview(pinDigitsLabel)
        pinBoxView.addSubview(copyPinButton)
        
        containerCardView.addSubview(actionButton)
        
        NSLayoutConstraint.activate([
            containerCardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            containerCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            containerCardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            
            courierTagView.topAnchor.constraint(equalTo: containerCardView.topAnchor, constant: 14),
            courierTagView.leadingAnchor.constraint(equalTo: containerCardView.leadingAnchor, constant: 14),
            courierTagView.heightAnchor.constraint(equalToConstant: 24),
            
            courierNameLabel.topAnchor.constraint(equalTo: courierTagView.topAnchor, constant: 3),
            courierNameLabel.bottomAnchor.constraint(equalTo: courierTagView.bottomAnchor, constant: -3),
            courierNameLabel.leadingAnchor.constraint(equalTo: courierTagView.leadingAnchor, constant: 8),
            courierNameLabel.trailingAnchor.constraint(equalTo: courierTagView.trailingAnchor, constant: -8),
            
            statusBadgeLabel.centerYAnchor.constraint(equalTo: courierTagView.centerYAnchor),
            statusBadgeLabel.trailingAnchor.constraint(equalTo: containerCardView.trailingAnchor, constant: -14),
            
            descriptionLabel.topAnchor.constraint(equalTo: courierTagView.bottomAnchor, constant: 10),
            descriptionLabel.leadingAnchor.constraint(equalTo: containerCardView.leadingAnchor, constant: 14),
            descriptionLabel.trailingAnchor.constraint(equalTo: containerCardView.trailingAnchor, constant: -14),
            
            trackingLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 4),
            trackingLabel.leadingAnchor.constraint(equalTo: containerCardView.leadingAnchor, constant: 14),
            trackingLabel.trailingAnchor.constraint(equalTo: containerCardView.trailingAnchor, constant: -14),
            
            arrivalTimeLabel.topAnchor.constraint(equalTo: trackingLabel.bottomAnchor, constant: 2),
            arrivalTimeLabel.leadingAnchor.constraint(equalTo: containerCardView.leadingAnchor, constant: 14),
            arrivalTimeLabel.trailingAnchor.constraint(equalTo: containerCardView.trailingAnchor, constant: -14),
            
            pinBoxView.topAnchor.constraint(equalTo: arrivalTimeLabel.bottomAnchor, constant: 12),
            pinBoxView.leadingAnchor.constraint(equalTo: containerCardView.leadingAnchor, constant: 14),
            pinBoxView.trailingAnchor.constraint(equalTo: containerCardView.trailingAnchor, constant: -14),
            pinBoxView.heightAnchor.constraint(equalToConstant: 54),
            
            lockerTitleLabel.topAnchor.constraint(equalTo: pinBoxView.topAnchor, constant: 6),
            lockerTitleLabel.leadingAnchor.constraint(equalTo: pinBoxView.leadingAnchor, constant: 12),
            
            pinDigitsLabel.topAnchor.constraint(equalTo: lockerTitleLabel.bottomAnchor, constant: 1),
            pinDigitsLabel.leadingAnchor.constraint(equalTo: pinBoxView.leadingAnchor, constant: 12),
            
            copyPinButton.trailingAnchor.constraint(equalTo: pinBoxView.trailingAnchor, constant: -12),
            copyPinButton.centerYAnchor.constraint(equalTo: pinBoxView.centerYAnchor),
            copyPinButton.widthAnchor.constraint(equalToConstant: 32),
            copyPinButton.heightAnchor.constraint(equalToConstant: 32),
            
            actionButton.topAnchor.constraint(equalTo: pinBoxView.bottomAnchor, constant: 12),
            actionButton.trailingAnchor.constraint(equalTo: containerCardView.trailingAnchor, constant: -14),
            actionButton.heightAnchor.constraint(equalToConstant: 36),
            actionButton.widthAnchor.constraint(equalToConstant: 140),
            actionButton.bottomAnchor.constraint(equalTo: containerCardView.bottomAnchor, constant: -14)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with parcel: ParcelItemModel) {
        self.currentPIN = parcel.lockerPickupPIN
        
        courierTagView.backgroundColor = UIColor(hex: parcel.courierCompany.brandColorHex)
        courierNameLabel.text = parcel.courierCompany.companyName
        
        descriptionLabel.text = parcel.senderDescription
        trackingLabel.text = "Tracking ID: \(parcel.trackingNumber)"
        arrivalTimeLabel.text = "⏰ \(parcel.arrivalDate)"
        
        statusBadgeLabel.text = parcel.status.displayTitle
        
        if let pin = parcel.lockerPickupPIN, !pin.isEmpty {
            pinBoxView.isHidden = false
            pinDigitsLabel.text = pin
            lockerTitleLabel.text = (parcel.lockerNumber != nil) ? "\(parcel.lockerNumber!) • PICKUP PIN" : "GATE PASS / PICKUP PIN"
        } else {
            pinBoxView.isHidden = true
        }
        
        switch parcel.status {
        case .inDigitalLocker, .arrivedAtGuard:
            statusBadgeLabel.textColor = .systemOrange
            actionButton.setTitle("Mark Collected", for: .normal)
            actionButton.backgroundColor = .primaryBrand
            actionButton.setTitleColor(.white, for: .normal)
            actionButton.isHidden = false
            
        case .expected:
            statusBadgeLabel.textColor = .primaryBrand
            actionButton.setTitle("Pre-Approved", for: .normal)
            actionButton.backgroundColor = UIColor.primaryBrand.withAlphaComponent(0.12)
            actionButton.setTitleColor(.primaryBrand, for: .normal)
            actionButton.isHidden = false
            
        case .collected:
            statusBadgeLabel.textColor = .successGreen
            actionButton.setTitle("✓ Received", for: .normal)
            actionButton.backgroundColor = UIColor.successGreen.withAlphaComponent(0.12)
            actionButton.setTitleColor(.successGreen, for: .normal)
            actionButton.isHidden = false
        }
    }
    
    @objc private func didTapCopyPin() {
        guard let pin = currentPIN else { return }
        onCopyPinTapped?(pin)
    }
    
    @objc private func didTapAction() {
        onCollectTapped?()
    }
}
