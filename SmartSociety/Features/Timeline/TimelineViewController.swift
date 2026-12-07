import UIKit

final class TimelineViewController: BaseViewController {
    
    private let viewModel = TimelineViewModel()
    
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.delegate = self
        tv.dataSource = self
        tv.register(TimelinePostTableCell.self, forCellReuseIdentifier: TimelinePostTableCell.identifier)
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Society Timeline"
        viewModel.fetchTimelineFeeds()
    }
    
    override func setupUI() {
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onFeedsUpdated = { [weak self] in
            self?.tableView.reloadData()
        }
    }
}

// MARK: - TableView Delegate & DataSource
extension TimelineViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.feeds.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: TimelinePostTableCell.identifier, for: indexPath) as? TimelinePostTableCell else {
            return UITableViewCell()
        }
        let feed = viewModel.feeds[indexPath.row]
        cell.configure(with: feed)
        cell.onLikeTapped = { [weak self] in
            self?.viewModel.toggleLike(feedId: feed.feedId)
        }
        return cell
    }
}

// MARK: - Custom Timeline Post Cell
final class TimelinePostTableCell: UITableViewCell {
    static let identifier = "TimelinePostTableCell"
    
    var onLikeTapped: (() -> Void)?
    
    private let cardView: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackground
        view.makeCard(cornerRadius: 12)
        view.addBorder(color: .borderLight, width: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let authorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .bold)
        label.textColor = .textPrimary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let unitLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .textSecondary
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let postLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .regular)
        label.textColor = .textPrimary
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private lazy var likeButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.tintColor = .dangerRed
        btn.addTarget(self, action: #selector(didTapLike), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        
        contentView.addSubview(cardView)
        cardView.addSubview(authorLabel)
        cardView.addSubview(unitLabel)
        cardView.addSubview(postLabel)
        cardView.addSubview(likeButton)
        
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            authorLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 14),
            authorLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            
            unitLabel.topAnchor.constraint(equalTo: authorLabel.bottomAnchor, constant: 2),
            unitLabel.leadingAnchor.constraint(equalTo: authorLabel.leadingAnchor),
            
            postLabel.topAnchor.constraint(equalTo: unitLabel.bottomAnchor, constant: 12),
            postLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            postLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            
            likeButton.topAnchor.constraint(equalTo: postLabel.bottomAnchor, constant: 12),
            likeButton.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            likeButton.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -14)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with item: TimelineFeedItem) {
        authorLabel.text = item.authorName
        unitLabel.text = "\(item.authorUnit) • \(item.timestamp)"
        postLabel.text = item.postText
        
        let heartImage = item.isLikedByMe ? UIImage(systemName: "heart.fill") : UIImage(systemName: "heart")
        likeButton.setImage(heartImage, for: .normal)
        likeButton.setTitle("  \(item.likesCount) Likes", for: .normal)
    }
    
    @objc private func didTapLike() {
        onLikeTapped?()
    }
}
