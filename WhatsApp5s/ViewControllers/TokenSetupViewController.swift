import UIKit

final class TokenSetupViewController: UIViewController {

    var onTokenSaved: (() -> Void)?

    private let tokenField = UITextField()
    private let saveButton = UIButton(type: .system)
    private let errorLabel = UILabel()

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
        tokenField.isSecureTextEntry = true
        tokenField.autocapitalizationType = .none
        tokenField.autocorrectionType = .no
        tokenField.spellCheckingType = .no
        tokenField.clearButtonMode = .whileEditing
        tokenField.returnKeyType = .done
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

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 28),
            tokenField.heightAnchor.constraint(equalToConstant: 44),
            saveButton.heightAnchor.constraint(equalToConstant: 44)
        ])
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
        dismiss(animated: true)
    }

    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
    }
}
