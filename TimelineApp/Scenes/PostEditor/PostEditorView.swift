//
// PostEditorView.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import UIKit

final class PostEditorView: UIView {
    var onContentChanged: (() -> Void)?

    let titleField = UITextField()
    let bodyTextView = UITextView()

    private let separator = UIView()
    private let bodyPlaceholderLabel = UILabel()

    var hasContent: Bool {
        let hasTitle = !(titleField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        let hasBody = !bodyTextView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        return hasTitle && hasBody
    }

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupLayout()
    }

    required init?(coder: NSCoder) {
        nil
    }

    func setup(with viewData: PostEditorViewData) {
        titleField.placeholder = viewData.titlePlaceholder
        titleField.text = viewData.initialTitle
        bodyTextView.text = viewData.initialBody
        bodyPlaceholderLabel.text = viewData.bodyPlaceholder
        updatePlaceholder()
    }

    func setEditingEnabled(_ isEnabled: Bool) {
        titleField.isEnabled = isEnabled
        bodyTextView.isEditable = isEnabled
    }

    func bodyTextDidChange() {
        updatePlaceholder()
        onContentChanged?()
    }

    private func updatePlaceholder() {
        bodyPlaceholderLabel.isHidden = !bodyTextView.text.isEmpty
    }

    private func setupViews() {
        backgroundColor = .systemBackground

        titleField.font = .preferredFont(forTextStyle: .title3).withTraits(.traitBold)
        titleField.adjustsFontForContentSizeCategory = true
        titleField.returnKeyType = .next
        titleField.addAction(UIAction { [weak self] _ in self?.onContentChanged?() }, for: .editingChanged)
        titleField.translatesAutoresizingMaskIntoConstraints = false

        separator.backgroundColor = .separator
        separator.translatesAutoresizingMaskIntoConstraints = false

        bodyTextView.font = .preferredFont(forTextStyle: .body)
        bodyTextView.adjustsFontForContentSizeCategory = true
        bodyTextView.textContainerInset = UIEdgeInsets(top: 12, left: 0, bottom: 12, right: 0)
        bodyTextView.textContainer.lineFragmentPadding = 0
        bodyTextView.translatesAutoresizingMaskIntoConstraints = false

        bodyPlaceholderLabel.font = bodyTextView.font
        bodyPlaceholderLabel.textColor = .placeholderText
        bodyPlaceholderLabel.translatesAutoresizingMaskIntoConstraints = false

        [titleField, separator, bodyTextView, bodyPlaceholderLabel].forEach(addSubview)
    }

    private func setupLayout() {
        let guide = layoutMarginsGuide
        NSLayoutConstraint.activate([
            titleField.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor, constant: 16),
            titleField.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            titleField.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            titleField.heightAnchor.constraint(greaterThanOrEqualToConstant: 44),
            separator.topAnchor.constraint(equalTo: titleField.bottomAnchor, constant: 8),
            separator.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            separator.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            separator.heightAnchor.constraint(equalToConstant: 1 / UIScreen.main.scale),
            bodyTextView.topAnchor.constraint(equalTo: separator.bottomAnchor),
            bodyTextView.leadingAnchor.constraint(equalTo: guide.leadingAnchor),
            bodyTextView.trailingAnchor.constraint(equalTo: guide.trailingAnchor),
            bodyTextView.bottomAnchor.constraint(equalTo: keyboardLayoutGuide.topAnchor, constant: -8),
            bodyPlaceholderLabel.topAnchor.constraint(equalTo: bodyTextView.topAnchor, constant: 12),
            bodyPlaceholderLabel.leadingAnchor.constraint(equalTo: bodyTextView.leadingAnchor),
            bodyPlaceholderLabel.trailingAnchor.constraint(equalTo: bodyTextView.trailingAnchor)
        ])
    }
}
