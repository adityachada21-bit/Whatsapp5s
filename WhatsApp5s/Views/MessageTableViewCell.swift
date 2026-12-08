import UIKit

class MessageTableViewCell: UITableViewCell, UITextViewDelegate {

    static let reuseIdentifier = "MessageTableViewCell"

    private let bubbleView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 14
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let bodyLabel: UITextView = {
        let label = UITextView()
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .black
        label.backgroundColor = .clear
        label.isEditable = false
        label.isSelectable = true
        label.isScrollEnabled = false
        label.dataDetectorTypes = [.link]
        label.textContainerInset = .zero
        label.textContainer.lineFragmentPadding = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private let senderLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.boldSystemFont(ofSize: 13)
        label.textColor = UIColor(red: 0.05, green: 0.45, blue: 0.35, alpha: 1)
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    private let photoButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.imageView?.contentMode = .scaleAspectFit
        button.backgroundColor = UIColor(white: 0.88, alpha: 1)
        button.clipsToBounds = true
        return button
    }()
    private var photoHeight: NSLayoutConstraint!
    private var photoTask: URLSessionDataTask?
    private var representedMedia: String?
    var onPhotoTap: ((String) -> Void)?

    @objc private func photoTapped() {
        if let id = representedMedia { onPhotoTap?(id) }
    }

    private var senderHeight: NSLayoutConstraint!
    private var senderSpacing: NSLayoutConstraint!

    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 10)
        label.textColor = UIColor.darkGray
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    private var leadingConstraint: NSLayoutConstraint!
    private var trailingConstraint: NSLayoutConstraint!

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        backgroundColor = UIColor.white
        contentView.backgroundColor = UIColor.white

        contentView.addSubview(bubbleView)
        bubbleView.addSubview(senderLabel)
        bubbleView.addSubview(photoButton)
        photoButton.addTarget(self, action: #selector(photoTapped), for: .touchUpInside)
        bubbleView.addSubview(bodyLabel)
        bodyLabel.delegate = self
        bubbleView.addSubview(timeLabel)

        leadingConstraint = bubbleView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12)
        trailingConstraint = bubbleView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12)

        senderHeight = senderLabel.heightAnchor.constraint(equalToConstant: 0)
        senderSpacing = photoButton.topAnchor.constraint(equalTo: senderLabel.bottomAnchor)
        photoHeight = photoButton.heightAnchor.constraint(equalToConstant: 0)
        NSLayoutConstraint.activate([
            bubbleView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 5),
            bubbleView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -5),
            bubbleView.widthAnchor.constraint(lessThanOrEqualTo: contentView.widthAnchor, multiplier: 0.78),
            senderLabel.topAnchor.constraint(equalTo: bubbleView.topAnchor, constant: 9),
            senderLabel.leadingAnchor.constraint(equalTo: bodyLabel.leadingAnchor),
            senderLabel.trailingAnchor.constraint(equalTo: bodyLabel.trailingAnchor),
            senderSpacing,
            photoHeight,
            photoButton.leadingAnchor.constraint(equalTo: bodyLabel.leadingAnchor),
            photoButton.trailingAnchor.constraint(equalTo: bodyLabel.trailingAnchor),
            bodyLabel.topAnchor.constraint(equalTo: photoButton.bottomAnchor),
            bubbleView.widthAnchor.constraint(equalTo: contentView.widthAnchor, multiplier: 0.78),
            bodyLabel.leadingAnchor.constraint(equalTo: bubbleView.leadingAnchor, constant: 11),
            bodyLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -11),
            timeLabel.topAnchor.constraint(equalTo: bodyLabel.bottomAnchor, constant: 4),
            timeLabel.trailingAnchor.constraint(equalTo: bubbleView.trailingAnchor, constant: -9),
            timeLabel.leadingAnchor.constraint(greaterThanOrEqualTo: bodyLabel.leadingAnchor),
            timeLabel.bottomAnchor.constraint(equalTo: bubbleView.bottomAnchor, constant: -5)
        ])
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        photoTask?.cancel()
        representedMedia = nil
        onPhotoTap = nil
        photoButton.setImage(nil, for: .normal)
        senderLabel.text = nil
        bodyLabel.text = nil
        timeLabel.text = nil
        leadingConstraint.isActive = false
        trailingConstraint.isActive = false
    }

    func configure(with message: Message) {
        leadingConstraint.isActive = false
        trailingConstraint.isActive = false
        let sender = message.senderName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let showSender = !message.fromMe && !sender.isEmpty
        senderLabel.text = showSender ? sender : nil
        senderHeight.isActive = !showSender
        senderSpacing.constant = showSender ? 4 : 0
        bodyLabel.text = message.body
        photoTask?.cancel()
        representedMedia = message.mediaId
        photoButton.setImage(nil, for: .normal)
        photoButton.setTitle("Open image", for: .normal)
        photoButton.isHidden = message.mediaId == nil
        photoHeight.constant = message.mediaId == nil ? 0 : 150
        if let id = message.mediaId {
            photoTask = WhatsAppService.shared.fetchImage(id: id, thumbnail: true) { [weak self] data in
                DispatchQueue.main.async {
                    guard let self = self, self.representedMedia == id,
                          let data = data, let image = UIImage(data: data) else { return }
                    self.photoButton.setTitle(nil, for: .normal)
                    self.photoButton.setImage(image.withRenderingMode(.alwaysOriginal), for: .normal)
                }
            }
        }

        updateStatus(with: message)

        if message.fromMe {
            bubbleView.backgroundColor = UIColor(red: 0.83, green: 0.94, blue: 0.84, alpha: 1)
            trailingConstraint.isActive = true
        } else {
            bubbleView.backgroundColor = UIColor(white: 0.94, alpha: 1)
            leadingConstraint.isActive = true
        }
    }

    func updateStatus(with message: Message) {
        if let timestamp = message.timestamp {
            let date = Date(timeIntervalSince1970: timestamp)
            let formatter = DateFormatter()
            formatter.dateFormat = "h:mm a"
            timeLabel.text = formatter.string(from: date)
        } else {
            timeLabel.text = nil
        }

        let time = timeLabel.text ?? ""
        let status: String
        var color = UIColor.darkGray
        if message.fromMe {
            switch message.ack ?? Int.min {
            case -2, -1: status = "⚠"; color = .red
            case 0: status = "◷"
            case 1: status = "✓"
            case 2: status = "✓✓"
            case 3, 4: status = "✓✓"; color = UIColor(red: 0.1, green: 0.55, blue: 0.85, alpha: 1)
            default: status = ""
            }
        } else { status = "" }
        let result = NSMutableAttributedString(string: time, attributes: [.foregroundColor: UIColor.darkGray])
        if !status.isEmpty {
            result.append(NSAttributedString(string: "  " + status, attributes: [.foregroundColor: color]))
        }
        timeLabel.attributedText = result
    }
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange, interaction: UITextItemInteraction) -> Bool {
        guard let scheme = URL.scheme?.lowercased(), ["http", "https"].contains(scheme) else { return false }
        return true
    }
}
