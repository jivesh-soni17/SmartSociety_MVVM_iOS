import UIKit
import Kingfisher

final class DashboardViewController: BaseViewController {
    
    private let viewModel = DashboardViewModel()
    
    // Header View
    private let headerContainerView: UIView = {
        let view = UIView()
        view.backgroundColor = .primaryBrand
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let societyNameLabel: UILabel = {
        let label = UILabel()
        label.text = "Smart Society Heights"
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textColor = .white
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let unitNameLabel: UILabel = {
        let label = UILabel()
        label.text = "Block A - 402 (Owner)"
        label.font = .systemFont(ofSize: 13, weight: .medium)
        label.textColor = UIColor.white.withAlphaComponent(0.85)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var switchSocietyButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "arrow.triangle.2.circlepath"), for: .normal)
        btn.tintColor = .white
        btn.addTarget(self, action: #selector(didTapSwitchSociety), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private lazy var searchBar: UISearchBar = {
        let sb = UISearchBar()
        sb.placeholder = "Search features..."
        sb.searchBarStyle = .minimal
        sb.delegate = self
        sb.translatesAutoresizingMaskIntoConstraints = false
        return sb
    }()
    
    private lazy var menuCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 16
        layout.minimumLineSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 16, left: 16, bottom: 24, right: 16)
        
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.backgroundColor = .clear
        cv.delegate = self
        cv.dataSource = self
        cv.register(DashboardMenuCollectionCell.self, forCellWithReuseIdentifier: DashboardMenuCollectionCell.identifier)
        cv.translatesAutoresizingMaskIntoConstraints = false
        return cv
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        updateHeaderInfo()
        viewModel.fetchDashboardData()
    }
    
    override func setupUI() {
        view.addSubview(headerContainerView)
        headerContainerView.addSubview(societyNameLabel)
        headerContainerView.addSubview(unitNameLabel)
        headerContainerView.addSubview(switchSocietyButton)
        
        view.addSubview(searchBar)
        view.addSubview(menuCollectionView)
        
        NSLayoutConstraint.activate([
            headerContainerView.topAnchor.constraint(equalTo: view.topAnchor),
            headerContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerContainerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 70),
            
            societyNameLabel.leadingAnchor.constraint(equalTo: headerContainerView.leadingAnchor, constant: 20),
            societyNameLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 10),
            
            unitNameLabel.leadingAnchor.constraint(equalTo: societyNameLabel.leadingAnchor),
            unitNameLabel.topAnchor.constraint(equalTo: societyNameLabel.bottomAnchor, constant: 4),
            
            switchSocietyButton.trailingAnchor.constraint(equalTo: headerContainerView.trailingAnchor, constant: -20),
            switchSocietyButton.centerYAnchor.constraint(equalTo: societyNameLabel.centerYAnchor),
            switchSocietyButton.widthAnchor.constraint(equalToConstant: 32),
            switchSocietyButton.heightAnchor.constraint(equalToConstant: 32),
            
            searchBar.topAnchor.constraint(equalTo: headerContainerView.bottomAnchor, constant: 8),
            searchBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            searchBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            
            menuCollectionView.topAnchor.constraint(equalTo: searchBar.bottomAnchor, constant: 8),
            menuCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            menuCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            menuCollectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onDataUpdated = { [weak self] in
            self?.menuCollectionView.reloadData()
        }
        
        viewModel.onNavigateToFeature = { [weak self] action in
            guard let self = self else { return }
            AppCoordinator.shared.navigateTo(feature: action, from: self)
        }
    }
    
    private func updateHeaderInfo() {
        if let currentSociety = SessionManager.shared.currentSociety {
            societyNameLabel.text = currentSociety.societyName
            unitNameLabel.text = "\(currentSociety.blockName ?? "") - \(currentSociety.unitName) (\(currentSociety.userType ?? "Member"))"
        }
    }
    
    @objc private func didTapSwitchSociety() {
        let societies = SessionManager.shared.availableSocieties
        guard societies.count > 1 else {
            showToast(message: "No other societies linked with this account.")
            return
        }
        
        let alert = UIAlertController(title: "Switch Property", message: "Select your unit", preferredStyle: .actionSheet)
        for s in societies {
            let title = "\(s.societyName) - \(s.unitName)"
            let action = UIAlertAction(title: title, style: .default) { _ in
                SessionManager.shared.switchSociety(to: s)
                self.updateHeaderInfo()
                self.viewModel.fetchDashboardData()
            }
            alert.addAction(action)
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - UICollectionView Delegate & DataSource
extension DashboardViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return viewModel.filteredMenuItems.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: DashboardMenuCollectionCell.identifier, for: indexPath) as? DashboardMenuCollectionCell else {
            return UICollectionViewCell()
        }
        cell.configure(with: viewModel.filteredMenuItems[indexPath.item])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        viewModel.handleMenuSelection(at: indexPath.item)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat = 16 * 3 // 2 outer + 1 inner spacing
        let width = (collectionView.bounds.width - padding) / 2
        return CGSize(width: width, height: 110)
    }
}

// MARK: - UISearchBarDelegate
extension DashboardViewController: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        viewModel.searchMenu(query: searchText)
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
}

// MARK: - Custom Menu Cell
final class DashboardMenuCollectionCell: UICollectionViewCell {
    static let identifier = "DashboardMenuCollectionCell"
    
    private let iconImageView: UIImageView = {
        let iv = UIImageView()
        iv.tintColor = .primaryBrand
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textColor = .textPrimary
        label.numberOfLines = 2
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let badgeLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 11, weight: .bold)
        label.textColor = .white
        label.backgroundColor = .dangerRed
        label.textAlignment = .center
        label.layer.cornerRadius = 9
        label.layer.masksToBounds = true
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = .cardBackground
        contentView.makeCard(cornerRadius: 14)
        contentView.addBorder(color: .borderLight, width: 1.0)
        
        contentView.addSubview(iconImageView)
        contentView.addSubview(titleLabel)
        contentView.addSubview(badgeLabel)
        
        NSLayoutConstraint.activate([
            iconImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            iconImageView.widthAnchor.constraint(equalToConstant: 32),
            iconImageView.heightAnchor.constraint(equalToConstant: 32),
            
            badgeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            badgeLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            badgeLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 18),
            badgeLabel.heightAnchor.constraint(equalToConstant: 18),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconImageView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with item: DashboardMenuItem) {
        titleLabel.text = item.menuTitle
        
        if let systemName = item.systemIconName {
            iconImageView.image = UIImage(systemName: systemName)
        } else if let iconUrl = item.menuIconUrl, let url = URL(string: iconUrl) {
            iconImageView.kf.setImage(with: url)
        } else {
            iconImageView.image = UIImage(systemName: "app.fill")
        }
        
        if let count = item.badgeCount, count > 0 {
            badgeLabel.text = "\(count)"
            badgeLabel.isHidden = false
        } else {
            badgeLabel.isHidden = true
        }
    }
}
