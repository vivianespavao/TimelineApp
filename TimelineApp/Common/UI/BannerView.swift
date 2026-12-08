//
// BannerView.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import UIKit

final class BannerView: UIView {
    private let iconView = UIImageView()
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()

    init() {
        super.init(frame: .zero)
        setupViews()
        setupLayout()
    }

    required init?(coder: NSCoder) {
        nil
    }

    func setup(with content: BannerContent) {
        switch content.style {
        case .success:
            backgroundColor = .systemGreen
            iconView.image = UIImage(systemName: "checkmark.circle.fill")
        case .error:
            backgroundColor = .systemRed
            iconView.image = UIImage(systemName: "xmark.octagon.fill")
        }
        titleLabel.text = content.title
        messageLabel.text = content.message
        accessibilityLabel = "\(content.title). \(content.message)"
    }

    func show(in window: UIWindow, duration: TimeInterval) {
        translatesAutoresizingMaskIntoConstraints = false
        window.addSubview(self)
        NSLayoutConstraint.activate([
            leadingAnchor.constraint(equalTo: window.safeAreaLayoutGuide.leadingAnchor, constant: 16),
            trailingAnchor.constraint(equalTo: window.safeAreaLayoutGuide.trailingAnchor, constant: -16),
            topAnchor.constraint(equalTo: window.safeAreaLayoutGuide.topAnchor, constant: 8)
        ])
        window.layoutIfNeeded()
        fitMultilineLabels(in: window)
        transform = hiddenTransform

        UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0) {
            self.transform = .identity
        }
        UIAccessibility.post(notification: .announcement, argument: accessibilityLabel)

        Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            self?.dismiss()
        }
    }

    func dismiss() {
        guard superview != nil else { return }
        UIView.animate(withDuration: 0.25, animations: {
            self.transform = self.hiddenTransform
        }, completion: { _ in
            self.removeFromSuperview()
        })
    }

    private func fitMultilineLabels(in window: UIWindow) {
        [titleLabel, messageLabel].forEach { $0.preferredMaxLayoutWidth = $0.bounds.width }
        window.layoutIfNeeded()
    }

    private var hiddenTransform: CGAffineTransform {
        CGAffineTransform(translationX: 0, y: -(frame.maxY + 16))
    }

    private func setupViews() {
        layer.cornerRadius = 14
        layer.cornerCurve = .continuous
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.2
        layer.shadowRadius = 10
        layer.shadowOffset = CGSize(width: 0, height: 4)
        isAccessibilityElement = true
        accessibilityTraits = .staticText

        iconView.tintColor = .white
        iconView.contentMode = .scaleAspectFit
        iconView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 24, weight: .semibold)
        iconView.setContentHuggingPriority(.required, for: .horizontal)

        titleLabel.font = .preferredFont(forTextStyle: .subheadline).withTraits(.traitBold)
        titleLabel.textColor = .white
        titleLabel.numberOfLines = 0
        messageLabel.font = .preferredFont(forTextStyle: .footnote)
        messageLabel.textColor = .white
        messageLabel.numberOfLines = 0
        [titleLabel, messageLabel].forEach { $0.adjustsFontForContentSizeCategory = true }

        addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
        let swipe = UISwipeGestureRecognizer(target: self, action: #selector(handleTap))
        swipe.direction = .up
        addGestureRecognizer(swipe)
    }

    private func setupLayout() {
        let textStack = UIStackView(arrangedSubviews: [titleLabel, messageLabel])
        textStack.axis = .vertical
        textStack.spacing = 2

        let contentStack = UIStackView(arrangedSubviews: [iconView, textStack])
        contentStack.alignment = .center
        contentStack.spacing = 12
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(contentStack)

        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: topAnchor, constant: 14),
            contentStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            contentStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            contentStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -14)
        ])
    }

    @objc private func handleTap() {
        dismiss()
    }
}
