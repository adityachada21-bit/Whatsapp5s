import UIKit

final class TokenSetupViewController: UIViewController, UITextFieldDelegate {

    var onTokenSaved: (() -> Void)?

    private let tokenField = UITextField()
    private let saveButton = UIButton(type: .system)
    private let errorLabel = UILabel()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private var keyboardObserverTokens: [NSObjectProtocol] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "API Configuration"
        view.backgroundColor = .white
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )
        setupForm()
        registerForKeyboardNotifications()
    }

    deinit {
        keyboardObserverTokens.forEach { NotificationCenter.default.removeObserver($0) }
    }

    private func setupForm() {
        let heading = UILabel()
        heading.text = "Connect to your NAS"
        heading.font = UIFont.systemFont(ofSize: 22, weight: .semibold)
        heading.textColor = .black

        let instructions = UILabel()
        instructions.text = "Enter the API token configured on your WhatsApp bridge. The token is stored securely on this iPhone in the iOS Keychain."
        instructions.font = UIFont.systemFont(ofSize: 15)
        instructions.textColor = .darkGray
        instructions.numberOfLines = 0

        tokenField.borderStyle = .roundedRect
        tokenField.placeholder = "NAS API token"
        // Keep native editing and the iOS Paste menu available for tokens copied from the NAS.
        tokenField.isSecureTextEntry = false
        tokenField.autocapitalizationType = .none
        tokenField.autocorrectionType = .no
        tokenField.spellCheckingType = .no
        tokenField.clearButtonMode = .whileEditing
        tokenField.returnKeyType = .done
        tokenField.delegate = self
        tokenField.translatesAutoresizingMaskIntoConstraints = false
        tokenField.addTarget(self, action: #selector(tokenFieldChanged), for: .editingChanged)

        saveButton.setTitle("Save Token", for: .normal)
        saveButton.titleLabel?.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        saveButton.addTarget(self, action: #selector(saveTapped), for: .touchUpInside)

        errorLabel.font = UIFont.systemFont(ofSize: 13)
        errorLabel.textColor = .red
        errorLabel.numberOfLines = 0
        errorLabel.isHidden = true

        let stack = UIStackView(arrangedSubviews: [heading, instructions, tokenField, saveButton, errorLabel])
        stack.axis = .vertical
        stack.alignment = .fill
        stack.distribution = .fill
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.keyboardDismissMode = .interactive
        scrollView.alwaysBounceVertical = true
        contentView.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(stack)

        NSLayoutConstraint.activate([
            scrollView.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor),
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            contentView.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            stack.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 28),
            stack.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -28),
            tokenField.heightAnchor.constraint(equalToConstant: 44),
            saveButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func registerForKeyboardNotifications() {
        let center = NotificationCenter.default
        keyboardObserverTokens.append(center.addObserver(
            forName: UIResponder.keyboardWillChangeFrameNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            self?.keyboardFrameWillChange(notification)
        })
        keyboardObserverTokens.append(center.addObserver(
            forName: UIResponder.keyboardWillHideNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            self?.keyboardWillHide(notification)
        })
    }

    private func keyboardFrameWillChange(_ notification: Notification) {
        guard
            let userInfo = notification.userInfo,
            let frameValue = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue
        else { return }

        let keyboardFrame = view.convert(frameValue.cgRectValue, from: nil)
        let overlap = max(0, view.bounds.maxY - keyboardFrame.minY - view.safeAreaInsets.bottom)
        let duration = (userInfo[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? 0.25
        let curve = (userInfo[UIResponder.keyboardAnimationCurveUserInfoKey] as? NSNumber)?.uintValue ?? UInt(UIView.AnimationCurve.easeInOut.rawValue)
        let options = UIView.AnimationOptions(rawValue: curve << 16)

        UIView.animate(withDuration: duration, delay: 0, options: options, animations: {
            self.scrollView.contentInset.bottom = overlap + 16
            self.scrollView.scrollIndicatorInsets.bottom = overlap
            self.scrollView.layoutIfNeeded()
        }, completion: { _ in
            if self.tokenField.isFirstResponder {
                self.scrollView.scrollRectToVisible(self.tokenField.convert(self.tokenField.bounds, to: self.scrollView).insetBy(dx: 0, dy: -16), animated: true)
            }
        })
    }

    private func keyboardWillHide(_ notification: Notification) {
        let userInfo = notification.userInfo
        let duration = (userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber)?.doubleValue ?? 0.25
        UIView.animate(withDuration: duration) {
            self.scrollView.contentInset.bottom = 0
            self.scrollView.scrollIndicatorInsets.bottom = 0
        }
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }

    @objc private func tokenFieldChanged() {
        errorLabel.isHidden = true
    }

    @objc private func saveTapped() {
        let token = (tokenField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !token.isEmpty else {
            showError("Enter the API token from your NAS.")
            return
        }

        tokenField.resignFirstResponder()
        do {
            try KeychainService.shared.storeToken(token)
            tokenField.text = nil
            dismiss(animated: true) { [weak self] in
                self?.onTokenSaved?()
            }
        } catch {
            showError("Could not securely save the token. Please try again.")
        }
    }

    @objc private func cancelTapped() {
        view.endEditing(true)
        dismiss(animated: true)
    }

    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
        scrollView.scrollRectToVisible(errorLabel.convert(errorLabel.bounds, to: scrollView), animated: true)
    }
}
