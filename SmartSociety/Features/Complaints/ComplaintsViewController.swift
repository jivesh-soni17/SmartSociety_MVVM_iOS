import UIKit

final class ComplaintsViewController: BaseViewController {
    
    private let viewModel = ComplaintsViewModel()
    
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.delegate = self
        tv.dataSource = self
        tv.register(ComplaintCardTableCell.self, forCellReuseIdentifier: ComplaintCardTableCell.identifier)
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private lazy var newTicketButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("+ Raise Ticket", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 15, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 25
        btn.makeCard()
        btn.addTarget(self, action: #selector(didTapNewTicket), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Helpdesk & Complaints"
        viewModel.fetchComplaints()
    }
    
    override func setupUI() {
        view.addSubview(tableView)
        view.addSubview(newTicketButton)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            newTicketButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            newTicketButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
            newTicketButton.widthAnchor.constraint(equalToConstant: 150),
            newTicketButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onDataUpdated = { [weak self] in
            self?.tableView.reloadData()
        }
        
        viewModel.onComplaintSubmitted = { [weak self] message in
            self?.showToast(message: message)
        }
    }
    
    @objc private func didTapNewTicket() {
        let alert = UIAlertController(title: "Raise Complaint / Service Ticket", message: "Describe the issue clearly", preferredStyle: .alert)
        alert.addTextField { $0.placeholder = "Issue Title (e.g. Water Leakage, Lift Not Working)" }
        alert.addTextField { $0.placeholder = "Category (e.g. Plumbing, Electrical, Cleaning)" }
        alert.addTextField { $0.placeholder = "Detailed Description" }
        
        let submitAction = UIAlertAction(title: "Submit Ticket", style: .default) { [weak self] _ in
            let title = alert.textFields?[0].text ?? ""
            let category = alert.textFields?[1].text ?? "General"
            let desc = alert.textFields?[2].text ?? ""
            self?.viewModel.submitComplaint(title: title, description: desc, category: category)
        }
        
        alert.addAction(submitAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - TableView Delegate & DataSource
extension ComplaintsViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.complaints.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ComplaintCardTableCell.identifier, for: indexPath) as? ComplaintCardTableCell else {
            return UITableViewCell()
        }
        cell.configure(with: viewModel.complaints[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
}

// MARK: - Complaint Card Cell
final class ComplaintCardTableCell: UITableViewCell {
    static let identifier = "ComplaintCardTableCell"
    
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackground
        view.makeCard(cornerRadius: 12)
        view.addBorder(color: .borderLight, width: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let descLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.textColor = .textSecondary
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let statusBadge: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 11, weight: .bold)
        label.textColor = .white
        label.backgroundColor = .secondaryBrand
        label.textAlignment = .center
        label.layer.cornerRadius = 6
        label.layer.masksToBounds = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        
        contentView.addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(descLabel)
        containerView.addSubview(statusBadge)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 14),
            titleLabel.trailingAnchor.constraint(equalTo: statusBadge.leadingAnchor, constant: -8),
            
            statusBadge.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -14),
            statusBadge.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 14),
            statusBadge.widthAnchor.constraint(equalToConstant: 80),
            statusBadge.heightAnchor.constraint(equalToConstant: 22),
            
            descLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            descLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            descLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with complaint: ComplaintModel) {
        titleLabel.text = complaint.complaintTitle
        descLabel.text = "\(complaint.complaintCategory) • \(complaint.complaintDescription)"
        
        if complaint.complaintStatus == "2" {
            statusBadge.text = "Resolved"
            statusBadge.backgroundColor = .successGreen
        } else if complaint.complaintStatus == "1" {
            statusBadge.text = "In Progress"
            statusBadge.backgroundColor = .accentOrange
        } else {
            statusBadge.text = "Open"
            statusBadge.backgroundColor = .secondaryBrand
        }
    }
}
