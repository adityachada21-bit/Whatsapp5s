import UIKit

class ChatDetailViewController: UIViewController {

    private let chat: Chat
    private var messages: [Message] = []
    private var tableView: UITableView!
    private let refreshControl = UIRefreshControl()
    private let stateLabel = UILabel()
    private let composerView = UIView()
    private let messageField = UITextField()
    private let sendButton = UIButton(type: .system)
    private var composerBottomConstraint: NSLayoutConstraint!
    private var isLoading = false
    private var isSending = false
    private var pollTimer: Timer?
    private var isPolling = false
    private var pending: [Message] = []
    private var cacheSeen: Set<String>?
    private var pollGeneration = 0
    private var visibleChat = false

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        visibleChat = true
        pollTimer?.invalidate()
        pollTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in self?.pollMessages() }
        pollMessages()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        visibleChat = false
        pollTimer?.invalidate()
        pollTimer = nil
    }

    private func sameID(_ a: String, _ b: String) -> Bool {
        return a == b
    }

    private func pollMessages() {
        guard visibleChat, !isLoading, !isSending, !isPolling else { return }
        isPolling = true
        let generation = pollGeneration
        WhatsAppService.shared.refreshMessages(for: chat.id) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isPolling = false
                guard generation == self.pollGeneration, self.visibleChat, !self.isLoading, !self.isSending,
                      case .success(let incoming) = result else { return }
                let old = self.messages
                let seen = self.cacheSeen
                self.cacheSeen = Set(incoming.map { $0.id })
                for item in incoming {
                    if let i = self.messages.firstIndex(where: { self.sameID($0.id, item.id) }) {
                        self.messages[i].ack = item.ack ?? self.messages[i].ack
                    } else if seen != nil, !seen!.contains(item.id), !item.body.isEmpty,
                              !self.pending.contains(where: { $0.ack == -1 && $0.body == item.body && item.fromMe }) {
                        self.messages.append(item)
                    }
                }
                if old != self.messages {
                    let nearBottom = self.tableView.contentSize.height - self.tableView.contentOffset.y - self.tableView.bounds.height < 100
                    self.tableView.reloadData()
                    if nearBottom { self.scrollBottom() }
                }
            }
        }
    }

    private func scrollBottom() {
        guard !messages.isEmpty else { return }
        tableView.scrollToRow(at: IndexPath(row: messages.count - 1, section: 0), at: .bottom, animated: false)
    }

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
        navigationItem.largeTitleDisplayMode = .never
        let avatar = UIImageView(image: ChatTableViewCell.placeholder(group: chat.id.hasSuffix("@g.us")))
        avatar.contentMode = .scaleAspectFill
        avatar.clipsToBounds = true
        avatar.layer.cornerRadius = 15
        avatar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([avatar.widthAnchor.constraint(equalToConstant: 30), avatar.heightAnchor.constraint(equalToConstant: 30)])
        let name = UILabel()
        name.text = chat.title
        name.font = UIFont.boldSystemFont(ofSize: 15)
        name.lineBreakMode = .byTruncatingTail
        let header = UIStackView(arrangedSubviews: [avatar, name])
        header.alignment = .center
        header.spacing = 7
        navigationItem.titleView = header
        if let id = chat.avatarId {
            WhatsAppService.shared.fetchImage(id: id, thumbnail: true) { [weak avatar] data in
                DispatchQueue.main.async {
                    if let data = data, let image = UIImage(data: data) { avatar?.image = image }
                }
            }
        }
        view.backgroundColor = UIColor.white
        setupTableView()
        setupComposer()
        setupStateLabel()
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillChangeFrame(_:)), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(_:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        loadMessages()
    }

    deinit {
        pollTimer?.invalidate()
        NotificationCenter.default.removeObserver(self)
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
    }

    private func setupComposer() {
        composerView.translatesAutoresizingMaskIntoConstraints = false
        composerView.backgroundColor = UIColor(white: 0.97, alpha: 1)
        view.addSubview(composerView)

        messageField.translatesAutoresizingMaskIntoConstraints = false
        messageField.borderStyle = .roundedRect
        messageField.backgroundColor = UIColor.white
        messageField.placeholder = "Message"
        messageField.returnKeyType = .send
        messageField.autocorrectionType = .default
        messageField.autocapitalizationType = .sentences
        messageField.delegate = self
        composerView.addSubview(messageField)

        sendButton.translatesAutoresizingMaskIntoConstraints = false
        sendButton.setTitle("Send", for: .normal)
        sendButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 16)
        sendButton.addTarget(self, action: #selector(sendPressed), for: .touchUpInside)
        composerView.addSubview(sendButton)

        composerBottomConstraint = composerView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        NSLayoutConstraint.activate([
            composerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            composerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            composerBottomConstraint,
            composerView.heightAnchor.constraint(equalToConstant: 56),

            messageField.leadingAnchor.constraint(equalTo: composerView.leadingAnchor, constant: 10),
            messageField.centerYAnchor.constraint(equalTo: composerView.centerYAnchor),
            messageField.heightAnchor.constraint(equalToConstant: 38),

            sendButton.leadingAnchor.constraint(equalTo: messageField.trailingAnchor, constant: 8),
            sendButton.trailingAnchor.constraint(equalTo: composerView.trailingAnchor, constant: -12),
            sendButton.centerYAnchor.constraint(equalTo: composerView.centerYAnchor),
            sendButton.widthAnchor.constraint(equalToConstant: 48),

            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: composerView.topAnchor),
            messageField.trailingAnchor.constraint(equalTo: sendButton.leadingAnchor, constant: -8)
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
            stateLabel.centerYAnchor.constraint(equalTo: tableView.centerYAnchor),
            stateLabel.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 24),
            stateLabel.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -24)
        ])
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let info = notification.userInfo,
              let frame = info[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else { return }
        let keyboardFrame = view.convert(frame, from: nil)
        let overlap = max(0, view.bounds.maxY - keyboardFrame.minY)
        let duration = (info[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? 0.25
        let curve = (info[UIResponder.keyboardAnimationCurveUserInfoKey] as? NSNumber)?.uintValue ?? 7
        composerBottomConstraint.constant = -overlap
        UIView.animate(withDuration: duration, delay: 0, options: UIView.AnimationOptions(rawValue: curve << 16), animations: {
            self.view.layoutIfNeeded()
        }, completion: nil)
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        let info = notification.userInfo
        let duration = (info?[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? 0.25
        composerBottomConstraint.constant = 0
        UIView.animate(withDuration: duration) {
            self.view.layoutIfNeeded()
        }
    }

    @objc private func refreshMessages() {
        loadMessages()
    }

    @objc private func sendPressed() {
        sendCurrentMessage()
    }

    private func sendCurrentMessage() {
        let text = (messageField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isSending, !isLoading else { return }

        pollGeneration += 1
        isSending = true
        sendButton.isEnabled = false
        messageField.isEnabled = false
        stateLabel.isHidden = true
        let requestID = UUID().uuidString
        let local = Message(id: requestID, body: text, timestamp: Date().timeIntervalSince1970, fromMe: true, senderName: nil, mediaId: nil, ack: 0)
        pending.append(local)
        messages.append(local)
        messageField.text = ""
        tableView.reloadData()
        scrollBottom()
        WhatsAppService.shared.sendMessage(to: chat.id, text: text, clientMessageID: requestID) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isSending = false
                self.sendButton.isEnabled = true
                self.messageField.isEnabled = true

                switch result {
                case .success(let response) where response.success:
                    if let id = response.messageId, let i = self.messages.firstIndex(where: { $0.id == requestID }) {
                        let confirmed = Message(id: id, body: text, timestamp: local.timestamp, fromMe: true, senderName: nil, mediaId: nil, ack: response.ack ?? 0)
                        self.messages[i] = confirmed
                        self.pending.removeAll { $0.id == requestID }
                        self.pending.append(confirmed)
                    }
                    self.stateLabel.isHidden = true
                    self.pollMessages()
                case .success:
                    self.markUnconfirmed(requestID)
                    self.stateLabel.text = "The server did not confirm the message. Refresh to check before trying again."
                    self.stateLabel.isHidden = false
                case .failure(let error):
                    self.markUnconfirmed(requestID)
                    self.stateLabel.text = "Send status could not be confirmed. Refresh the chat before trying again.\n\(error.localizedDescription)"
                    self.stateLabel.isHidden = false
                }
                self.tableView.reloadData()
                self.scrollBottom()
            }
        }
    }

    private func markUnconfirmed(_ id: String) {
        if let i = messages.firstIndex(where: { $0.id == id }) { messages[i].ack = -1 }
        if let i = pending.firstIndex(where: { $0.id == id }) { pending[i].ack = -1 }
    }

    private func showPhoto(id: String) {
        let viewer = FullScreenPhotoController(mediaId: id)
        viewer.modalPresentationStyle = .fullScreen
        present(viewer, animated: true)
    }

    private func loadMessages() {
        guard !isLoading, !isSending else { refreshControl.endRefreshing(); return }
        pollGeneration += 1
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
                    // Full history is authoritative. Confirmed optimistic rows are not
                    // appended again, even if a legacy DOM ID could not be resolved.
                    self.pending.removeAll { $0.ack != -1 }
                    var ids = Set<String>()
                    self.messages = (fetchedMessages + self.pending).filter { ids.insert($0.id).inserted }
                    self.cacheSeen = nil
                    self.pollMessages()
                    self.tableView.reloadData()
                    if !self.isSending {
                        self.stateLabel.text = fetchedMessages.isEmpty ? "No messages found in this chat." : nil
                        self.stateLabel.isHidden = !fetchedMessages.isEmpty
                    }
                    self.scrollBottom()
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
        cell.onPhotoTap = { [weak self] id in self?.showPhoto(id: id) }
        return cell
    }
}

extension ChatDetailViewController: UITextFieldDelegate {

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        sendCurrentMessage()
        return false
    }
}


private final class FullScreenPhotoController: UIViewController, UIScrollViewDelegate {
    private let mediaId: String
    private let scroll = UIScrollView()
    private let photo = UIImageView()
    private let close = UIButton(type: .system)
    private let status = UILabel()
    private var task: URLSessionDataTask?
    init(mediaId: String) {
        self.mediaId = mediaId
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError("init(coder:)") }
    override var prefersStatusBarHidden: Bool { return true }
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        scroll.frame = view.bounds
        scroll.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        scroll.contentInsetAdjustmentBehavior = .never
        scroll.minimumZoomScale = 1
        scroll.maximumZoomScale = 4
        scroll.delegate = self
        photo.frame = scroll.bounds
        photo.contentMode = .scaleAspectFit
        scroll.addSubview(photo)
        scroll.contentSize = photo.bounds.size
        view.addSubview(scroll)
        close.setTitle("×", for: .normal)
        close.titleLabel?.font = UIFont.systemFont(ofSize: 32)
        close.setTitleColor(.white, for: .normal)
        close.backgroundColor = UIColor(white: 0.15, alpha: 0.8)
        close.layer.cornerRadius = 22
        close.accessibilityLabel = "Close photo"
        close.translatesAutoresizingMaskIntoConstraints = false
        close.addTarget(self, action: #selector(dismissPhoto), for: .touchUpInside)
        view.addSubview(close)
        status.text = "Loading image…"
        status.textColor = .white
        status.textAlignment = .center
        status.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(status)
        NSLayoutConstraint.activate([
            close.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 12),
            close.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 12),
            close.widthAnchor.constraint(equalToConstant: 44), close.heightAnchor.constraint(equalToConstant: 44),
            status.centerXAnchor.constraint(equalTo: view.centerXAnchor), status.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        let double = UITapGestureRecognizer(target: self, action: #selector(zoomTap(_:)))
        double.numberOfTapsRequired = 2
        let single = UITapGestureRecognizer(target: self, action: #selector(toggleControls))
        single.require(toFail: double)
        scroll.addGestureRecognizer(double)
        scroll.addGestureRecognizer(single)
        let swipe = UISwipeGestureRecognizer(target: self, action: #selector(swipeDown))
        swipe.direction = .down
        scroll.addGestureRecognizer(swipe)
        task = WhatsAppService.shared.fetchImage(id: mediaId, thumbnail: false) { [weak self] data in
            DispatchQueue.main.async {
                guard let self = self else { return }
                if let data = data, let image = UIImage(data: data) {
                    self.photo.image = image
                    self.status.isHidden = true
                } else { self.status.text = "Image unavailable" }
            }
        }
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if scroll.zoomScale == 1 {
            photo.frame = scroll.bounds
            scroll.contentSize = photo.bounds.size
        }
    }
    func viewForZooming(in scrollView: UIScrollView) -> UIView? { return photo }
    @objc private func dismissPhoto() { dismiss(animated: true) }
    @objc private func swipeDown() { if scroll.zoomScale <= 1.01 { dismissPhoto() } }
    @objc private func toggleControls() { close.isHidden.toggle() }
    @objc private func zoomTap(_ tap: UITapGestureRecognizer) {
        if scroll.zoomScale > 1.01 { scroll.setZoomScale(1, animated: true); return }
        let point = tap.location(in: photo)
        let w = scroll.bounds.width / 2.5, h = scroll.bounds.height / 2.5
        scroll.zoom(to: CGRect(x: point.x-w/2, y: point.y-h/2, width: w, height: h), animated: true)
    }
    deinit { task?.cancel() }
}
