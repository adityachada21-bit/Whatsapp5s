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
    private var liveTimer: Timer?
    private var liveRequest = false
    private var historyGeneration = 0
    private var isLoading = false
    private var isSending = false
    private var optimisticID: String?
    private var confirmedID: String?
    private var unconfirmedText: String?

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

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        liveTimer?.invalidate()
        liveTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] _ in self?.pollHistory() }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        liveTimer?.invalidate()
        liveTimer = nil
        historyGeneration += 1
    }

    private func pollHistory() {
        guard UIApplication.shared.applicationState == .active, view.window != nil,
              presentedViewController == nil, !isLoading, !isSending, !liveRequest,
              optimisticID == nil, !messages.isEmpty, !tableView.isDragging, !tableView.isDecelerating else { return }
        liveRequest = true
        let generation = historyGeneration
        WhatsAppService.shared.fetchMessages(for: chat.id) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.liveRequest = false
                guard generation == self.historyGeneration, self.liveTimer != nil,
                      UIApplication.shared.applicationState == .active,
                      !self.isLoading, !self.isSending, self.optimisticID == nil,
                      !self.tableView.isDragging, !self.tableView.isDecelerating,
                      case .success(let fetched) = result,
                      let last = self.messages.last,
                      let anchor = fetched.lastIndex(where: { $0.id == last.id }) else { return }
                var acknowledgements: [String: Int] = [:]
                for message in fetched where message.fromMe {
                    if let ack = message.ack { acknowledgements[message.id] = ack }
                }
                for index in self.messages.indices where self.messages[index].fromMe {
                    if let ack = acknowledgements[self.messages[index].id], self.messages[index].ack != ack {
                        self.messages[index].ack = ack
                        (self.tableView.cellForRow(at: IndexPath(row: index, section: 0)) as? MessageTableViewCell)?.updateStatus(with: self.messages[index])
                    }
                }
                var seen = Set(self.messages.map { $0.id })
                let additions = fetched.dropFirst(anchor + 1).filter { seen.insert($0.id).inserted }
                guard !additions.isEmpty else { return }
                let table = self.tableView!
                let nearBottom = table.contentSize.height - table.contentOffset.y - table.bounds.height < 100
                let start = self.messages.count
                self.messages.append(contentsOf: additions)
                table.insertRows(at: (start..<self.messages.count).map { IndexPath(row: $0, section: 0) }, with: .none)
                if nearBottom { table.scrollToRow(at: IndexPath(row: self.messages.count - 1, section: 0), at: .bottom, animated: false) }
            }
        }
    }

    deinit {
        liveTimer?.invalidate()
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
        tableView.keyboardDismissMode = .interactive
        let dismissKeyboard = UITapGestureRecognizer(target: self, action: #selector(dismissConversationKeyboard))
        dismissKeyboard.cancelsTouchesInView = false
        tableView.addGestureRecognizer(dismissKeyboard)
        tableView.register(MessageTableViewCell.self, forCellReuseIdentifier: MessageTableViewCell.reuseIdentifier)
        tableView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refreshMessages), for: .valueChanged)
        view.addSubview(tableView)
    }

    @objc private func dismissConversationKeyboard() {
        messageField.resignFirstResponder()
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
        guard !text.isEmpty, !isSending, !isLoading, optimisticID == nil else { return }

        historyGeneration += 1
        isSending = true
        sendButton.isEnabled = false
        stateLabel.text = "Sending..."
        stateLabel.isHidden = false

        let requestID = UUID().uuidString
        let localID = "local-" + requestID
        optimisticID = localID
        confirmedID = nil
        unconfirmedText = nil
        messages.append(Message(id: localID, body: text, timestamp: Date().timeIntervalSince1970, fromMe: true, senderName: nil, mediaId: nil, ack: 0))
        messageField.text = ""
        stateLabel.isHidden = false
        tableView.reloadData()
        tableView.scrollToRow(at: IndexPath(row: messages.count - 1, section: 0), at: .bottom, animated: false)
        WhatsAppService.shared.sendMessage(to: chat.id, text: text, clientMessageID: requestID) { [weak self] result in
            DispatchQueue.main.async {
                guard let self = self else { return }
                self.isSending = false

                switch result {
                case .success(let response) where response.success:
                    self.confirmedID = response.messageId
                    self.stateLabel.text = "Refreshing conversation..."
                    self.loadMessages()
                default:
                    if let index = self.messages.firstIndex(where: { $0.id == localID }) {
                        self.messages[index].ack = -2
                        (self.tableView.cellForRow(at: IndexPath(row: index, section: 0)) as? MessageTableViewCell)?.updateStatus(with: self.messages[index])
                    }
                    self.unconfirmedText = text
                    self.stateLabel.text = "Send not confirmed. Pull to refresh before sending again."
                    self.stateLabel.isHidden = false
                }
            }
        }
    }

    private func showPhoto(id: String) {
        let viewer = FullScreenPhotoController(mediaId: id)
        viewer.modalPresentationStyle = .fullScreen
        present(viewer, animated: true)
    }

    private func loadMessages() {
        guard !isLoading, !isSending else {
            refreshControl.endRefreshing()
            return
        }
        historyGeneration += 1
        isLoading = true
        sendButton.isEnabled = false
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
                    // History is authoritative: never merge temporary bubbles by text.
                    let missingConfirmation = self.confirmedID.map { id in !fetchedMessages.contains { $0.id == id } } ?? false
                    let wasUnconfirmed = self.unconfirmedText != nil
                    self.messages = fetchedMessages
                    self.optimisticID = nil
                    self.confirmedID = nil
                    self.unconfirmedText = nil
                    self.sendButton.isEnabled = true
                    self.tableView.reloadData()
                    if wasUnconfirmed || missingConfirmation {
                        self.stateLabel.text = "Check the refreshed conversation before resending."
                        self.stateLabel.isHidden = false
                    } else {
                        self.stateLabel.text = fetchedMessages.isEmpty ? "No messages found in this chat." : nil
                        self.stateLabel.isHidden = !fetchedMessages.isEmpty
                    }
                    if !fetchedMessages.isEmpty {
                        self.tableView.scrollToRow(at: IndexPath(row: fetchedMessages.count - 1, section: 0), at: .bottom, animated: false)
                    }
                case .failure(let error):
                    self.sendButton.isEnabled = self.optimisticID == nil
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
