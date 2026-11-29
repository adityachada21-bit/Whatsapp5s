import UIKit

class ChatListViewController: UIViewController {

    // MARK: - Properties

    private var tableView: UITableView!
    private var chats: [Chat] = []
    private var isLoading = false

    private let refreshControl = UIRefreshControl()

    private var statusView: UIStackView?
    private var loadingView: UIStackView?
    private var errorView: UIStackView?
    private var hasPresentedTokenSetup = false

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        navigationItem.title = "Chats"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Settings",
            style: .plain,
            target: self,
            action: #selector(settingsTapped)
        )
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if (try? KeychainService.shared.retrieveToken()) != nil {
            loadChats()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if (try? KeychainService.shared.retrieveToken()) == nil && !hasPresentedTokenSetup {
            presentTokenSetup()
        }
    }

    // MARK: - Setup

    private func setupUI() {
        view.backgroundColor = UIColor.white

        setupTableView()
        setupRefreshControl()
    }

    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 70
        tableView.separatorStyle = .singleLine
        tableView.backgroundColor = UIColor.white

        // Register cell
        tableView.register(ChatTableViewCell.self, forCellReuseIdentifier: ChatTableViewCell.reuseIdentifier)

        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupRefreshControl() {
        refreshControl.addTarget(self, action: #selector(refreshControlValueChanged), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    // MARK: - Actions

    @objc private func refreshControlValueChanged() {
        loadChats(refresh: true)
    }

    // MARK: - API Configuration

    @objc private func settingsTapped() {
        presentTokenSetup()
    }

    private func presentTokenSetup() {
        guard presentedViewController == nil else { return }
        hasPresentedTokenSetup = true

        let setupController = TokenSetupViewController()
        setupController.onTokenSaved = { [weak self] in
            self?.loadChats()
        }
        let navigationController = UINavigationController(rootViewController: setupController)
        navigationController.modalPresentationStyle = .formSheet
        present(navigationController, animated: true)
    }

    // MARK: - Data Loading

    private func loadChats(refresh: Bool = false) {
        guard !isLoading else { return }

        isLoading = true

        if !refresh {
            showLoadingView()
        }

        WhatsAppService.shared.fetchChats { [weak self] result in
            guard let self = self else { return }

            DispatchQueue.main.async {
                self.isLoading = false

                if refresh {
                    self.refreshControl.endRefreshing()
                }

                switch result {
                case .success(let fetchedChats):
                    self.chats = fetchedChats
                    self.hideAllViews()
                    self.tableView.reloadData()

                    if self.chats.isEmpty {
                        self.showEmptyState()
                    }

                case .failure(let error):
                    self.hideAllViews()
                    self.showErrorView(with: error.localizedDescription)
                }
            }
        }
    }

    // MARK: - View State Management

    private func hideAllViews() {
        statusView?.removeFromSuperview()
        loadingView?.removeFromSuperview()
        errorView?.removeFromSuperview()
    }

    private func showEmptyState() {
        let emptyStateView = createEmptyStateView()
        view.addSubview(emptyStateView)

        NSLayoutConstraint.activate([
            emptyStateView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func showLoadingView() {
        let loadingStackView = createLoadingView()
        loadingView = loadingStackView
        view.addSubview(loadingStackView)

        NSLayoutConstraint.activate([
            loadingStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func showErrorView(with message: String) {
        let errorStackView = createErrorView(message: message)
        errorView = errorStackView
        view.addSubview(errorStackView)

        NSLayoutConstraint.activate([
            errorStackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            errorStackView.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func createLoadingView() -> UIStackView {
        let activityIndicator = UIActivityIndicatorView(style: .gray)
        activityIndicator.startAnimating()
        activityIndicator.hidesWhenStopped = true

        let label = UILabel()
        label.text = "Loading chats..."
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor.black

        let stackView = UIStackView(arrangedSubviews: [activityIndicator, label])
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .fill
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false

        return stackView
    }

    private func createEmptyStateView() -> UIStackView {
        let image = UIImageView(image: nil)
        image.tintColor = UIColor.darkGray
        image.contentMode = .scaleAspectFit
        image.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            image.widthAnchor.constraint(equalToConstant: 60),
            image.heightAnchor.constraint(equalToConstant: 60)
        ])

        let titleLabel = UILabel()
        titleLabel.text = "No chats yet"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        titleLabel.textColor = UIColor.black
        titleLabel.textAlignment = .center

        let messageLabel = UILabel()
        messageLabel.text = "When you start WhatsApp Web, your chats will appear here."
        messageLabel.font = UIFont.systemFont(ofSize: 16)
        messageLabel.textColor = UIColor.darkGray
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        let stackView = UIStackView(arrangedSubviews: [image, titleLabel, messageLabel])
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.distribution = .fill
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false

        return stackView
    }

    private func createErrorView(message: String) -> UIStackView {
        let image = UIImageView(image: nil)
        image.tintColor = UIColor.systemRed
        image.contentMode = .scaleAspectFit
        image.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            image.widthAnchor.constraint(equalToConstant: 60),
            image.heightAnchor.constraint(equalToConstant: 60)
        ])

        let titleLabel = UILabel()
        titleLabel.text = "Error Loading Chats"
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .semibold)
        titleLabel.textColor = UIColor.black
        titleLabel.textAlignment = .center

        let messageLabel = UILabel()
        messageLabel.text = message
        messageLabel.font = UIFont.systemFont(ofSize: 16)
        messageLabel.textColor = UIColor.darkGray
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        let retryButton = UIButton(type: .system)
        retryButton.setTitle("Retry", for: .normal)
        retryButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        retryButton.setTitleColor(UIColor.systemBlue, for: .normal)
        retryButton.addTarget(self, action: #selector(retryButtonTapped), for: .touchUpInside)

        let stackView = UIStackView(arrangedSubviews: [image, titleLabel, messageLabel, retryButton])
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.distribution = .fill
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false

        return stackView
    }

    @objc private func retryButtonTapped() {
        errorView?.removeFromSuperview()
        errorView = nil
        loadChats()
    }
}

// MARK: - UITableViewDataSource

extension ChatListViewController: UITableViewDataSource {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return chats.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let chat = chats[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: ChatTableViewCell.reuseIdentifier, for: indexPath) as! ChatTableViewCell
        cell.configure(with: chat)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ChatListViewController: UITableViewDelegate {

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let chat = chats[indexPath.row]

        let conversationVC = UIViewController()
        conversationVC.view.backgroundColor = UIColor.white
        conversationVC.navigationItem.title = chat.title

        let label = UILabel()
        label.text = "Message history not yet implemented"
        label.font = UIFont.systemFont(ofSize: 18)
        label.textColor = UIColor.darkGray
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false

        conversationVC.view.addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: conversationVC.view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: conversationVC.view.centerYAnchor)
        ])

        navigationController?.pushViewController(conversationVC, animated: true)
    }
}