import UIKit

class ChatTableViewCell: UITableViewCell {

    static let reuseIdentifier = "ChatTableViewCell"

    private let avatar = UIImageView()
    private var avatarTask: URLSessionDataTask?
    private var avatarKey: String?

    static func placeholder(group: Bool) -> UIImage {
        let size = CGSize(width: 48, height: 48)
        return UIGraphicsImageRenderer(size: size).image { context in
            UIColor(red: 0.86, green: 0.91, blue: 0.89, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.36, green: 0.51, blue: 0.47, alpha: 1).setFill()
            let centers: [CGFloat] = group ? [17, 31] : [24]
            for x in centers {
                UIBezierPath(ovalIn: CGRect(x: x-6, y: 11, width: 12, height: 12)).fill()
                UIBezierPath(roundedRect: CGRect(x: x-9, y: 25, width: 18, height: 15), cornerRadius: 7).fill()
            }
        }
    }

    // MARK: - Properties

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = UIColor.black
        label.numberOfLines = 1
        return label
    }()

    private let unreadBadgeView: UIStackView = {
        let badge = UIStackView()
        badge.axis = .horizontal
        badge.alignment = .center
        badge.distribution = .fill
        badge.spacing = 4
        badge.backgroundColor = UIColor.systemBlue
        badge.layer.cornerRadius = 8
        badge.clipsToBounds = true
        badge.translatesAutoresizingMaskIntoConstraints = false

        let countLabel = UILabel()
        countLabel.font = UIFont.systemFont(ofSize: 12, weight: .bold)
        countLabel.textColor = .white
        countLabel.textAlignment = .center
        countLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        countLabel.tag = 1
        countLabel.numberOfLines = 1

        badge.addArrangedSubview(countLabel)

        return badge
    }()

    private let pinnedImageView: UIImageView = {
        let image = UIImageView()
        image.image = nil
        image.tintColor = UIColor.systemBlue
        image.contentMode = .scaleAspectFit
        image.isHidden = true
        return image
    }()

    private let mutedImageView: UIImageView = {
        let image = UIImageView()
        image.image = nil
        image.tintColor = UIColor.systemGray
        image.contentMode = .scaleAspectFit
        image.isHidden = true
        return image
    }()

    private let spacerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    // MARK: - Lifecycle

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        avatarTask?.cancel()
        avatarKey = nil
        avatar.image = nil
        titleLabel.text = nil
        updateUnreadBadge(0)
        pinnedImageView.isHidden = true
        mutedImageView.isHidden = true
    }

    // MARK: - Setup

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = UIColor.white

        avatar.contentMode = .scaleAspectFill
        avatar.clipsToBounds = true
        avatar.layer.cornerRadius = 22
        avatar.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([avatar.widthAnchor.constraint(equalToConstant: 44), avatar.heightAnchor.constraint(equalToConstant: 44)])
        let contentStack = UIStackView(arrangedSubviews: [avatar, titleLabel, unreadBadgeView])
        contentStack.axis = .horizontal
        contentStack.alignment = .center
        contentStack.distribution = .fill
        contentStack.spacing = 8
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        let indicatorStack = UIStackView(arrangedSubviews: [pinnedImageView, mutedImageView])
        indicatorStack.axis = .horizontal
        indicatorStack.alignment = .center
        indicatorStack.distribution = .fill
        indicatorStack.spacing = 4
        indicatorStack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(contentStack)
        contentView.addSubview(spacerView)
        contentView.addSubview(indicatorStack)

        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            contentStack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(lessThanOrEqualTo: spacerView.leadingAnchor, constant: -8),
            contentStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),

            spacerView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            spacerView.leadingAnchor.constraint(equalTo: contentStack.trailingAnchor, constant: 8),
            spacerView.trailingAnchor.constraint(equalTo: indicatorStack.leadingAnchor, constant: -8),
            spacerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),

            indicatorStack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            indicatorStack.leadingAnchor.constraint(equalTo: spacerView.trailingAnchor, constant: 8),
            indicatorStack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            indicatorStack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])

        NSLayoutConstraint.activate([
            unreadBadgeView.heightAnchor.constraint(greaterThanOrEqualToConstant: CGFloat(22)),
            unreadBadgeView.widthAnchor.constraint(greaterThanOrEqualToConstant: CGFloat(16))
        ])
    }

    // MARK: - Configuration

    func configure(with chat: Chat) {
        avatarTask?.cancel()
        avatarKey = chat.avatarId
        avatar.image = Self.placeholder(group: chat.id.hasSuffix("@g.us"))
        if let id = chat.avatarId {
            avatarTask = WhatsAppService.shared.fetchImage(id: id, thumbnail: true) { [weak self] data in
                DispatchQueue.main.async {
                    guard let self = self, self.avatarKey == id, let data = data, let image = UIImage(data: data) else { return }
                    self.avatar.image = image
                }
            }
        }
        titleLabel.text = chat.title
        updateUnreadBadge(chat.unreadCount)
        pinnedImageView.isHidden = !chat.pinned
        mutedImageView.isHidden = !chat.muted
    }

    private func updateUnreadBadge(_ count: Int) {
        let badge = unreadBadgeView.arrangedSubviews.first { $0.tag == 1 } as? UILabel
        badge?.text = count > 99 ? "99+" : "\(count)"
        unreadBadgeView.isHidden = count == 0
        unreadBadgeView.layer.cornerRadius = unreadBadgeView.bounds.height / 2
    }
}