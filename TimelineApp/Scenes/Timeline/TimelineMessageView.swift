//
// TimelineMessageView.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import UIKit

final class TimelineMessageView: UIView {
    var onButtonTapped: (() -> Void)?

    private let imageView = UIImageView()
    private let messageLabel = UILabel()
    private let button = UIButton(configuration: .tinted())

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        nil
    }

    func configure(message: String, systemImageName: String, buttonTitle: String) {
        messageLabel.text = message
        imageView.image = UIImage(systemName: systemImageName)
        button.configuration?.title = buttonTitle
    }

    private func setupViews() {
        imageView.tintColor = .tertiaryLabel
        imageView.contentMode = .scaleAspectFit
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 44, weight: .regular)

        messageLabel.font = .preferredFont(forTextStyle: .body)
        messageLabel.adjustsFontForContentSizeCategory = true
        messageLabel.textColor = .secondaryLabel
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        button.addAction(UIAction { [weak self] _ in self?.onButtonTapped?() }, for: .touchUpInside)

        let stackView = UIStackView(arrangedSubviews: [imageView, messageLabel, button])
        stackView.axis = .vertical
        stackView.alignment = .center
        stackView.spacing = 16
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.centerYAnchor.constraint(equalTo: centerYAnchor),
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 32),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -32)
        ])
    }
}
