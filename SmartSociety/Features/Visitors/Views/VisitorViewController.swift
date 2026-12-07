import UIKit
import Kingfisher

final class VisitorViewController: BaseViewController {
    
    private let viewModel = VisitorViewModel()
    
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.delegate = self
        tv.dataSource = self
        tv.register(VisitorCardTableCell.self, forCellReuseIdentifier: VisitorCardTableCell.identifier)
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private lazy var addPassFloatingButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("+ Pre-Approve Guest", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 25
        btn.makeCard()
        btn.addTarget(self, action: #selector(didTapAddPass), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Gate Visitors"
        viewModel.fetchVisitors()
    }
    
    override func setupUI() {
        view.addSubview(tableView)
        view.addSubview(addPassFloatingButton)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            addPassFloatingButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addPassFloatingButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            addPassFloatingButton.widthAnchor.constraint(equalToConstant: 180),
            addPassFloatingButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onDataUpdated = { [weak self] in
            self?.tableView.reloadData()
        }
        
        viewModel.onApprovalCompleted = { [weak self] message in
            self?.showToast(message: message)
        }
    }
    
    @objc private func didTapAddPass() {
        let alert = UIAlertController(title: "Pre-Approve Visitor", message: "Enter Visitor Details", preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Visitor Name" }
        alert.addTextField { $0.placeholder = "Mobile Number"; $0.keyboardType = .phonePad }
        
        let confirmAction = UIAlertAction(title: "Create Pass", style: .default) { [weak self] _ in
            let name = alert.textFields?[0].text ?? ""
            let phone = alert.textFields?[1].text ?? ""
            let date = Date().toString(format: "yyyy-MM-dd")
            self?.viewModel.createPreApprovedPass(name: name, phone: phone, type: .guest, validDate: date)
        }
        
        alert.addAction(confirmAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - TableView Delegate & DataSource
extension VisitorViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.visitors.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: VisitorCardTableCell.identifier, for: indexPath) as? VisitorCardTableCell else {
            return UITableViewCell()
        }
        let visitor = viewModel.visitors[indexPath.row]
        cell.configure(with: visitor)
        cell.onApproveTapped = { [weak self] in
            self?.viewModel.approveVisitor(visitorId: visitor.visitorId, isApproved: true)
        }
        cell.onDenyTapped = { [weak self] in
            self?.viewModel.approveVisitor(visitorId: visitor.visitorId, isApproved: false)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 130
    }
}

// MARK: - Custom Visitor Card Table Cell
final class VisitorCardTableCell: UITableViewCell {
    static let identifier = "VisitorCardTableCell"
    
    var onApproveTapped: (() -> Void)?
    var onDenyTapped: (() -> Void)?
    
    private let cardContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackground
        view.makeCard(cornerRadius: 12)
        view.addBorder(color: .borderLight, width: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let visitorImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.layer.cornerRadius = 24
        iv.layer.masksToBounds = true
        iv.image = UIImage(systemName: "person.circle.fill")
        iv.tintColor = .textSecondary
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let typeAndCompanyLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let entryTimeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var approveButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Approve", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 12, weight: .bold)
        btn.backgroundColor = .successGreen
        btn.layer.cornerRadius = 8
        btn.addTarget(self, action: #selector(didTapApprove), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var denyButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Deny", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 12, weight: .bold)
        btn.backgroundColor = .dangerRed
        btn.layer.cornerRadius = 8
        btn.addTarget(self, action: #selector(didTapDeny), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        
        contentView.addSubview(cardContainerView)
        cardContainerView.addSubview(visitorImageView)
        cardContainerView.addSubview(nameLabel)
        cardContainerView.addSubview(typeAndCompanyLabel)
        cardContainerView.addSubview(entryTimeLabel)
        cardContainerView.addSubview(approveButton)
        cardContainerView.addSubview(denyButton)
        
        NSLayoutConstraint.activate([
            cardContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            cardContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            visitorImageView.leadingAnchor.constraint(equalTo: cardContainerView.leadingAnchor, constant: 14),
            visitorImageView.centerYAnchor.constraint(equalTo: cardContainerView.centerYAnchor),
            visitorImageView.widthAnchor.constraint(equalToConstant: 48),
            visitorImageView.heightAnchor.constraint(equalToConstant: 48),
            
            nameLabel.leadingAnchor.constraint(equalTo: visitorImageView.trailingAnchor, constant: 12),
            nameLabel.topAnchor.constraint(equalTo: cardContainerView.topAnchor, constant: 16),
            nameLabel.trailingAnchor.constraint(equalTo: approveButton.leadingAnchor, constant: -8),
            
            typeAndCompanyLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            typeAndCompanyLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            typeAndCompanyLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            
            entryTimeLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            entryTimeLabel.topAnchor.constraint(equalTo: typeAndCompanyLabel.bottomAnchor, constant: 4),
            
            approveButton.trailingAnchor.constraint(equalTo: cardContainerView.trailingAnchor, constant: -12),
            approveButton.topAnchor.constraint(equalTo: cardContainerView.topAnchor, constant: 18),
            approveButton.widthAnchor.constraint(equalToConstant: 75),
            approveButton.heightAnchor.constraint(equalToConstant: 32),
            
            denyButton.trailingAnchor.constraint(equalTo: approveButton.trailingAnchor),
            denyButton.topAnchor.constraint(equalTo: approveButton.bottomAnchor, constant: 8),
            denyButton.widthAnchor.constraint(equalToConstant: 75),
            denyButton.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with visitor: VisitorModel) {
        nameLabel.text = visitor.visitorName
        typeAndCompanyLabel.text = "\(visitor.visitorType.rawValue) • \(visitor.deliveryCompanyName ?? visitor.vehicleNumber ?? "Personal")"
        entryTimeLabel.text = "Time: \(visitor.entryTime ?? "Just now")"
        
        if let photoUrl = visitor.visitorPhotoUrl, let url = URL(string: photoUrl) {
            visitorImageView.kf.setImage(with: url)
        }
        
        let isPending = visitor.visitorStatus == .pending
        approveButton.isHidden = !isPending
        denyButton.isHidden = !isPending
    }
    
    @objc private func didTapApprove() {
        onApproveTapped?()
    }
    
    @objc private func didTapDeny() {
        onDenyTapped?()
    }
}
