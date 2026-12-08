//
// LoginView.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import UIKit

final class LoginView: UIView {
    // MARK: Views

    let usernameField = UITextField()
    let passwordField = UITextField()
    let loginButton = UIButton(configuration: .filled())
    let demoButton = UIButton(configuration: .plain())
    let anonymousButton = UIButton(configuration: .plain())

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let iconView = UIImageView(image: UIImage(systemName: "text.bubble.fill"))
    private let stackView = UIStackView()

    // MARK: Init
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupLayout()
    }

    required init?(coder: NSCoder) {
        nil
    }

    // MARK: Setup

    func setup(with viewData: LoginViewData) {
        titleLabel.text = viewData.title
        subtitleLabel.text = viewData.subtitle
        usernameField.placeholder = viewData.usernamePlaceholder
        passwordField.placeholder = viewData.passwordPlaceholder
        loginButton.configuration?.title = viewData.loginButtonTitle
        demoButton.configuration?.title = viewData.demoButtonTitle
        anonymousButton.configuration?.title = viewData.anonymousButtonTitle
    }

    func setLoading(_ isLoading: Bool, title: String) {
        loginButton.configuration?.showsActivityIndicator = isLoading
        loginButton.configuration?.title = title
        loginButton.isUserInteractionEnabled = !isLoading
        demoButton.isEnabled = !isLoading
        anonymousButton.isEnabled = !isLoading
        usernameField.isEnabled = !isLoading
        passwordField.isEnabled = !isLoading
    }

    private func setupViews() {
        backgroundColor = .systemBackground

        iconView.tintColor = .systemBlue
        iconView.contentMode = .scaleAspectFit
        iconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 56, weight: .semibold)

        titleLabel.font = .preferredFont(forTextStyle: .largeTitle).withTraits(.traitBold)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.textAlignment = .center

        subtitleLabel.font = .preferredFont(forTextStyle: .subheadline)
        subtitleLabel.adjustsFontForContentSizeCategory = true
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0

        configure(usernameField, contentType: .username, returnKey: .next)
        usernameField.autocapitalizationType = .none
        usernameField.autocorrectionType = .no

        configure(passwordField, contentType: .password, returnKey: .go)
        passwordField.isSecureTextEntry = true

        loginButton.configuration?.cornerStyle = .large
        loginButton.configuration?.buttonSize = .large

        stackView.axis = .vertical
        stackView.spacing = 12
        stackView.translatesAutoresizingMaskIntoConstraints = false
        [iconView, titleLabel, subtitleLabel, usernameField, passwordField, loginButton, demoButton, anonymousButton]
            .forEach(stackView.addArrangedSubview)
        stackView.setCustomSpacing(4, after: iconView)
        stackView.setCustomSpacing(4, after: titleLabel)
        stackView.setCustomSpacing(28, after: subtitleLabel)
        stackView.setCustomSpacing(20, after: passwordField)
        addSubview(stackView)
    }

    private func setupLayout() {
        let centerY = stackView.centerYAnchor.constraint(equalTo: safeAreaLayoutGuide.centerYAnchor)
        centerY.priority = .defaultLow

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: readableContentGuide.leadingAnchor, constant: 8),
            stackView.trailingAnchor.constraint(equalTo: readableContentGuide.trailingAnchor, constant: -8),
            stackView.topAnchor.constraint(greaterThanOrEqualTo: safeAreaLayoutGuide.topAnchor, constant: 16),
            stackView.bottomAnchor.constraint(lessThanOrEqualTo: keyboardLayoutGuide.topAnchor, constant: -16),
            centerY,
            usernameField.heightAnchor.constraint(equalToConstant: 50),
            passwordField.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    private func configure(_ textField: UITextField, contentType: UITextContentType, returnKey: UIReturnKeyType) {
        textField.textContentType = contentType
        textField.returnKeyType = returnKey
        textField.font = .preferredFont(forTextStyle: .body)
        textField.adjustsFontForContentSizeCategory = true
        textField.backgroundColor = .secondarySystemBackground
        textField.layer.cornerRadius = 12
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 14, height: 0))
        textField.leftViewMode = .always
        textField.clearButtonMode = .whileEditing
    }
}
