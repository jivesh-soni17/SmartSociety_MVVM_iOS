import UIKit

final class PreApproveParcelSheetViewController: BaseViewController {
    
    var onPreApprovalSubmitted: ((String, String, String) -> Void)?
    
    private let couriers = ["Amazon", "Flipkart", "Myntra", "BlueDart", "Delhivery", "DHL", "Other"]
    private var selectedCourier = "Amazon"
    
    // MARK: - UI Components
    private let handleBar: UIView = {
        let view = UIView()
        view.backgroundColor = .borderLight
        view.layer.cornerRadius = 2.5
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Pre-Approve Parcel Entry"
        label.font = .systemFont(ofSize: 20, weight: .bold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Guards will automatically accept your parcel without disturbing you."
        label.font = .systemFont(ofSize: 13, weight: .regular)
        label.textColor = .textSecondary
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    // Courier Selector
    private let courierLabel: UILabel = {
        let label = UILabel()
        label.text = "Select Courier Partner"
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var courierSegmentedControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["Amazon", "Flipkart", "Myntra", "BlueDart"])
        sc.selectedSegmentIndex = 0
        sc.selectedSegmentTintColor = .primaryBrand
        sc.setTitleTextAttributes([.foregroundColor: UIColor.white, .font: UIFont.systemFont(ofSize: 13, weight: .semibold)], for: .selected)
        sc.addTarget(self, action: #selector(didChangeCourierSegment), for: .valueChanged)
        sc.translatesAutoresizingMaskIntoConstraints = false
        return sc
    }()
    
    // Tracking number input
    private let trackingLabel: UILabel = {
        let label = UILabel()
        label.text = "Tracking / Order Number (Optional)"
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let trackingTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "e.g. TBA391028392"
        tf.font = .systemFont(ofSize: 15, weight: .medium)
        tf.backgroundColor = .secondarySystemBackground
        tf.layer.cornerRadius = 12
        tf.layer.borderWidth = 1.0
        tf.layer.borderColor = UIColor.borderLight.cgColor
        tf.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 50))
        tf.leftViewMode = .always
        tf.clearButtonMode = .whileEditing
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    // Expected Date
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.text = "Expected Arrival Date"
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let datePicker: UIDatePicker = {
        let dp = UIDatePicker()
        dp.datePickerMode = .dateAndTime
        dp.preferredDatePickerStyle = .compact
        dp.tintColor = .primaryBrand
        dp.translatesAutoresizingMaskIntoConstraints = false
        return dp
    }()
    
    private lazy var submitButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Save Pre-Approval", for: .normal)
        btn.setTitleColor(.white, for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        btn.backgroundColor = .primaryBrand
        btn.layer.cornerRadius = 14
        btn.addTarget(self, action: #selector(didTapSubmit), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    // MARK: - Lifecycle
    override func setupUI() {
        view.backgroundColor = .cardBackground
        view.layer.cornerRadius = 24
        
        view.addSubview(handleBar)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(courierLabel)
        view.addSubview(courierSegmentedControl)
        view.addSubview(trackingLabel)
        view.addSubview(trackingTextField)
        view.addSubview(dateLabel)
        view.addSubview(datePicker)
        view.addSubview(submitButton)
        
        NSLayoutConstraint.activate([
            handleBar.topAnchor.constraint(equalTo: view.topAnchor, constant: 12),
            handleBar.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            handleBar.widthAnchor.constraint(equalToConstant: 40),
            handleBar.heightAnchor.constraint(equalToConstant: 5),
            
            titleLabel.topAnchor.constraint(equalTo: handleBar.bottomAnchor, constant: 18),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            courierLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 20),
            courierLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            courierSegmentedControl.topAnchor.constraint(equalTo: courierLabel.bottomAnchor, constant: 8),
            courierSegmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            courierSegmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            courierSegmentedControl.heightAnchor.constraint(equalToConstant: 38),
            
            trackingLabel.topAnchor.constraint(equalTo: courierSegmentedControl.bottomAnchor, constant: 18),
            trackingLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            trackingTextField.topAnchor.constraint(equalTo: trackingLabel.bottomAnchor, constant: 8),
            trackingTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            trackingTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            trackingTextField.heightAnchor.constraint(equalToConstant: 48),
            
            dateLabel.topAnchor.constraint(equalTo: trackingTextField.bottomAnchor, constant: 18),
            dateLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            
            datePicker.centerYAnchor.constraint(equalTo: dateLabel.centerYAnchor),
            datePicker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            submitButton.topAnchor.constraint(equalTo: dateLabel.bottomAnchor, constant: 28),
            submitButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            submitButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            submitButton.heightAnchor.constraint(equalToConstant: 52),
            submitButton.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20)
        ])
    }
    
    // MARK: - Actions
    @objc private func didChangeCourierSegment() {
        let index = courierSegmentedControl.selectedSegmentIndex
        let titles = ["Amazon", "Flipkart", "Myntra", "BlueDart"]
        if index < titles.count {
            selectedCourier = titles[index]
        }
    }
    
    @objc private func didTapSubmit() {
        let tracking = trackingTextField.text ?? ""
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM dd, yyyy hh:mm a"
        let dateStr = formatter.string(from: datePicker.date)
        
        dismiss(animated: true) { [weak self] in
            guard let self = self else { return }
            self.onPreApprovalSubmitted?(self.selectedCourier, tracking, dateStr)
        }
    }
}
