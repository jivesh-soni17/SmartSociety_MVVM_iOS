import UIKit

final class BillsViewController: BaseViewController {
    
    private let viewModel = BillingViewModel()
    
    // Total Dues Card
    private let summaryCardView: UIView = {
        let view = UIView()
        view.backgroundColor = .primaryBrand
        view.makeCard(cornerRadius: 16)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let totalDueTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Total Maintenance Due"
        label.font = .systemFont(ofSize: 14, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.85)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let totalDueAmountLabel: UILabel = {
        let label = UILabel()
        label.text = "₹ 0.00"
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.delegate = self
        tv.dataSource = self
        tv.register(BillItemTableCell.self, forCellReuseIdentifier: BillItemTableCell.identifier)
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Maintenance Bills"
        viewModel.fetchBills()
    }
    
    override func setupUI() {
        view.addSubview(summaryCardView)
        summaryCardView.addSubview(totalDueTitleLabel)
        summaryCardView.addSubview(totalDueAmountLabel)
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            summaryCardView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            summaryCardView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            summaryCardView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            summaryCardView.heightAnchor.constraint(equalToConstant: 90),
            
            totalDueTitleLabel.leadingAnchor.constraint(equalTo: summaryCardView.leadingAnchor, constant: 20),
            totalDueTitleLabel.topAnchor.constraint(equalTo: summaryCardView.topAnchor, constant: 18),
            
            totalDueAmountLabel.leadingAnchor.constraint(equalTo: totalDueTitleLabel.leadingAnchor),
            totalDueAmountLabel.topAnchor.constraint(equalTo: totalDueTitleLabel.bottomAnchor, constant: 6),
            
            tableView.topAnchor.constraint(equalTo: summaryCardView.bottomAnchor, constant: 16),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onBillsLoaded = { [weak self] in
            guard let self = self else { return }
            self.totalDueAmountLabel.text = String(format: "₹ %.2f", self.viewModel.totalUnpaid)
            self.tableView.reloadData()
        }
        
        viewModel.onInitiateRazorpayPayment = { [weak self] billId, amount in
            self?.showToast(message: "Opening Razorpay checkout for ₹\(amount)...")
        }
    }
}

// MARK: - TableView Delegate & DataSource
extension BillsViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.bills.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: BillItemTableCell.identifier, for: indexPath) as? BillItemTableCell else {
            return UITableViewCell()
        }
        let bill = viewModel.bills[indexPath.row]
        cell.configure(with: bill)
        cell.onPayTapped = { [weak self] in
            guard let self = self else { return }
            self.viewModel.payBill(bill: bill, from: self)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 110
    }
}

// MARK: - Custom Bill Table Cell
final class BillItemTableCell: UITableViewCell {
    static let identifier = "BillItemTableCell"
    
    var onPayTapped: (() -> Void)?
    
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
        label.font = .systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let dueDateLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let amountLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 16, weight: .bold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var payButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Pay Now", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 13, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 8
        btn.addTarget(self, action: #selector(didTapPay), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        
        contentView.addSubview(containerView)
        containerView.addSubview(titleLabel)
        containerView.addSubview(dueDateLabel)
        containerView.addSubview(amountLabel)
        containerView.addSubview(payButton)
        
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            containerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            containerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            containerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 16),
            
            dueDateLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            dueDateLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            
            amountLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            amountLabel.topAnchor.constraint(equalTo: titleLabel.topAnchor),
            
            payButton.trailingAnchor.constraint(equalTo: amountLabel.trailingAnchor),
            payButton.topAnchor.constraint(equalTo: amountLabel.bottomAnchor, constant: 8),
            payButton.widthAnchor.constraint(equalToConstant: 90),
            payButton.heightAnchor.constraint(equalToConstant: 32)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with bill: MaintenanceBillModel) {
        titleLabel.text = bill.billTitle
        dueDateLabel.text = "Due: \(bill.dueDate)"
        amountLabel.text = String(format: "₹ %.2f", bill.billAmount)
        
        if bill.billStatus == .paid {
            payButton.setTitle("Receipt", for: .normal)
            payButton.backgroundColor = .secondaryBrand
        } else {
            payButton.setTitle("Pay Now", for: .normal)
            payButton.backgroundColor = .primaryBrand
        }
    }
    
    @objc private func didTapPay() {
        onPayTapped?()
    }
}
