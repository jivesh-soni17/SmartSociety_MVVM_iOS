import UIKit

final class ChatRoomViewController: BaseViewController {
    
    private let viewModel: ChatViewModel
    
    private lazy var tableView: UITableView = {
        let tv = UITableView(frame: .zero, style: .plain)
        tv.backgroundColor = .clear
        tv.separatorStyle = .none
        tv.delegate = self
        tv.dataSource = self
        tv.register(ChatMessageBubbleCell.self, forCellReuseIdentifier: ChatMessageBubbleCell.identifier)
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()
    
    private let bottomInputBar: UIView = {
        let view = UIView()
        view.backgroundColor = .cardBackground
        view.addBorder(color: .borderLight, width: 1.0)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let messageTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Type a message..."
        tf.font = .systemFont(ofSize: 15)
        tf.textColor = .textPrimary
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private lazy var sendButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "paperplane.fill"), for: .normal)
        btn.tintColor = .primaryBrand
        btn.addTarget(self, action: #selector(didTapSend), for: .touchUpInside)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    init(roomId: String, title: String = "Society Chat") {
        self.viewModel = ChatViewModel(roomId: roomId)
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel.startListeningToMessages()
    }
    
    override func setupUI() {
        view.addSubview(tableView)
        view.addSubview(bottomInputBar)
        bottomInputBar.addSubview(messageTextField)
        bottomInputBar.addSubview(sendButton)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomInputBar.topAnchor),
            
            bottomInputBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomInputBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomInputBar.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
            bottomInputBar.heightAnchor.constraint(equalToConstant: 56),
            
            messageTextField.leadingAnchor.constraint(equalTo: bottomInputBar.leadingAnchor, constant: 16),
            messageTextField.trailingAnchor.constraint(equalTo: sendButton.leadingAnchor, constant: -12),
            messageTextField.centerYAnchor.constraint(equalTo: bottomInputBar.centerYAnchor),
            
            sendButton.trailingAnchor.constraint(equalTo: bottomInputBar.trailingAnchor, constant: -16),
            sendButton.centerYAnchor.constraint(equalTo: bottomInputBar.centerYAnchor),
            sendButton.widthAnchor.constraint(equalToConstant: 36),
            sendButton.heightAnchor.constraint(equalToConstant: 36)
        ])
    }
    
    override func bindViewModel() {
        viewModel.onStateChange = { [weak self] state in
            self?.handleStateChange(state)
        }
        
        viewModel.onMessagesUpdated = { [weak self] in
            guard let self = self else { return }
            self.tableView.reloadData()
            if self.viewModel.messages.count > 0 {
                let indexPath = IndexPath(row: self.viewModel.messages.count - 1, section: 0)
                self.tableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
            }
        }
    }
    
    @objc private func didTapSend() {
        guard let text = messageTextField.text, !text.isEmpty else { return }
        viewModel.sendMessage(text: text)
        messageTextField.text = ""
    }
}

// MARK: - TableView Delegate & DataSource
extension ChatRoomViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.messages.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ChatMessageBubbleCell.identifier, for: indexPath) as? ChatMessageBubbleCell else {
            return UITableViewCell()
        }
        cell.configure(with: viewModel.messages[indexPath.row])
        return cell
    }
}

// MARK: - Custom Chat Bubble Cell
final class ChatMessageBubbleCell: UITableViewCell {
    static let identifier = "ChatMessageBubbleCell"
    
    private let bubbleContainerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 14
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let senderNameLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 11, weight: .bold)
        label.textColor = .accentOrange
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let messageTextLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 15, weight: .regular)
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private var leadingConstraint: NSLayoutConstraint!
    private var trailingConstraint: NSLayoutConstraint!
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = .clear
        
        contentView.addSubview(bubbleContainerView)
        bubbleContainerView.addSubview(senderNameLabel)
        bubbleContainerView.addSubview(messageTextLabel)
        
        leadingConstraint = bubbleContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16)
        trailingConstraint = bubbleContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        
        NSLayoutConstraint.activate([
            bubbleContainerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            bubbleContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            bubbleContainerView.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.75),
            
            senderNameLabel.topAnchor.constraint(equalTo: bubbleContainerView.topAnchor, constant: 8),
            senderNameLabel.leadingAnchor.constraint(equalTo: bubbleContainerView.leadingAnchor, constant: 12),
            senderNameLabel.trailingAnchor.constraint(equalTo: bubbleContainerView.trailingAnchor, constant: -12),
            
            messageTextLabel.topAnchor.constraint(equalTo: senderNameLabel.bottomAnchor, constant: 4),
            messageTextLabel.leadingAnchor.constraint(equalTo: bubbleContainerView.leadingAnchor, constant: 12),
            messageTextLabel.trailingAnchor.constraint(equalTo: bubbleContainerView.trailingAnchor, constant: -12),
            messageTextLabel.bottomAnchor.constraint(equalTo: bubbleContainerView.bottomAnchor, constant: -8)
        ])
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    func configure(with message: ChatMessage) {
        messageTextLabel.text = message.messageText
        senderNameLabel.text = message.senderName
        
        if message.isFromCurrentUser {
            bubbleContainerView.backgroundColor = .primaryBrand
            messageTextLabel.textColor = .white
            senderNameLabel.isHidden = true
            leadingConstraint.isActive = false
            trailingConstraint.isActive = true
        } else {
            bubbleContainerView.backgroundColor = .cardBackground
            messageTextLabel.textColor = .textPrimary
            senderNameLabel.isHidden = false
            trailingConstraint.isActive = false
            leadingConstraint.isActive = true
        }
    }
}
