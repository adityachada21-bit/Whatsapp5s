import UIKit

class ChatDetailViewController: UIViewController {

    private let chat: Chat
    private var messages: [Message] = []
    private var tableView: UITableView!
    private let refreshControl = UIRefreshControl()
    private let stateLabel = UILabel()
    private var isLoading = false

    init(chat: Chat) {
        self.chat = chat
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = chat.title
        view.backgroundColor = UIColor.white
        setupTableView()
        setupStateLabel()
        loadMessages()
    }

    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = UIColor.white
        tableView.separatorStyle = .none
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 64
        tableView.dataSource = self
        tableView.register(MessageTableViewCell.self, forCellReuseIdentifier: MessageTableViewCell.reuseIdentifier)
        tableView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refreshMessages), for: .valueChanged)
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupStateLabel() {
        stateLabel.font = UIFont.systemFont(ofSize: 15)
        stateLabel.textColor = UIColor.darkGray
        stateLabel.textAlignment = .center
        stateLabel.numberOfLines = 0
        stateLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stateLabel)

        NSLayoutConstraint.activate([
            stateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stateLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            stateLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24)
        ])
    }

    @objc private func refreshMessages() {
        loadMessages()
    }

    private func loadMessages() {
        guard !isLoading else { return }
        isLoading = true
        if messages.isEmpty {
            stateLabel.text = "Loading messages..."
            stateLabel.isHidden = false
        }

        WhatsAppService.shared.fetchMessages(for: chat.id) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isLoading = false
                self.refreshControl.endRefreshing()

                switch result {
                case .success(let fetchedMessages):
                    self.messages = fetchedMessages
                    self.tableView.reloadData()
                    self.stateLabel.text = fetchedMessages.isEmpty ? "No messages found in this chat." : nil
                    self.stateLabel.isHidden = !fetchedMessages.isEmpty
                    if !fetchedMessages.isEmpty {
                        self.tableView.scrollToRow(at: IndexPath(row: fetchedMessages.count - 1, section: 0), at: .bottom, animated: false)
                    }
                case .failure(let error):
                    self.stateLabel.text = "Couldn't load messages.\n\(error.localizedDescription)\nPull down to retry."
                    self.stateLabel.isHidden = false
                }
            }
        }
    }
}

extension ChatDetailViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return messages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: MessageTableViewCell.reuseIdentifier, for: indexPath) as! MessageTableViewCell
        cell.configure(with: messages[indexPath.row])
        return cell
    }
}
