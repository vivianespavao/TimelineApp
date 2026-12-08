//
// PostCell.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import UIKit

final class PostCell: UITableViewCell {
    static let reuseIdentifier = "PostCell"

    var onLikeTapped: (() -> Void)?
    var onEditTapped: (() -> Void)?
    var onDeleteTapped: (() -> Void)?

    private static let avatarSize: CGFloat = 44
    private static let placeholderAvatar = UIImage(systemName: "person.crop.circle.fill")

    private let avatarImageView = UIImageView()
    private let authorLabel = UILabel()
    private let badgeLabel = UILabel()
    private let menuButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let bodyLabel = UILabel()
    private let tagsLabel = UILabel()
    private let likeButton = UIButton(configuration: .plain())
    private let viewsLabel = UILabel()

    private var avatarURL: URL?
    private var avatarTask: Task<Void, Never>?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
        setupLayout()
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        avatarTask?.cancel()
        avatarTask = nil
        avatarURL = nil
        avatarImageView.image = Self.placeholderAvatar
        onLikeTapped = nil
        onEditTapped = nil
        onDeleteTapped = nil
    }

    func configure(with data: TimelinePostViewData, editTitle: String, deleteTitle: String, imageLoader: ImageLoaderProtocol) {
        authorLabel.text = data.authorName
        badgeLabel.text = data.badgeText
        badgeLabel.isHidden = data.badgeText == nil
        titleLabel.text = data.title
        bodyLabel.text = data.body
        tagsLabel.text = data.tagsText
        tagsLabel.isHidden = data.tagsText == nil
        viewsLabel.text = data.viewsText

        var likeConfiguration = likeButton.configuration
        likeConfiguration?.title = data.likesText
        likeConfiguration?.image = UIImage(systemName: data.isLiked ? "heart.fill" : "heart")
        likeConfiguration?.baseForegroundColor = data.isLiked ? .systemPink : .secondaryLabel
        likeButton.configuration = likeConfiguration
        let likeKey = data.isLiked ? "timeline.accessibility.unlike" : "timeline.accessibility.like"
        likeButton.accessibilityLabel = likeKey.localized()
        likeButton.accessibilityValue = "timeline.accessibility.likes".localized(data.likesText)

        menuButton.isHidden = !data.canModify
        menuButton.menu = makeMenu(editTitle: editTitle, deleteTitle: deleteTitle)

        loadAvatar(from: data.avatarURL, using: imageLoader)
    }

    private func loadAvatar(from url: URL?, using imageLoader: ImageLoaderProtocol) {
        guard url != avatarURL else { return }
        avatarTask?.cancel()
        avatarURL = url
        avatarImageView.image = Self.placeholderAvatar
        guard let url else { return }

        avatarTask = Task { [weak self] in
            let image = await imageLoader.image(for: url)
            guard !Task.isCancelled, let self, avatarURL == url, let image else { return }
            avatarImageView.image = image
        }
    }

    private func makeMenu(editTitle: String, deleteTitle: String) -> UIMenu {
        UIMenu(children: [
            UIAction(title: editTitle, image: UIImage(systemName: "pencil")) { [weak self] _ in
                self?.onEditTapped?()
            },
            UIAction(title: deleteTitle, image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
                self?.onDeleteTapped?()
            }
        ])
    }

    private func setupViews() {
        selectionStyle = .none

        avatarImageView.image = Self.placeholderAvatar
        avatarImageView.tintColor = .systemGray3
        avatarImageView.contentMode = .scaleAspectFill
        avatarImageView.backgroundColor = .secondarySystemBackground
        avatarImageView.layer.cornerRadius = Self.avatarSize / 2
        avatarImageView.clipsToBounds = true

        authorLabel.font = .preferredFont(forTextStyle: .headline)
        badgeLabel.font = .preferredFont(forTextStyle: .caption1)
        badgeLabel.textColor = .systemBlue
        titleLabel.font = .preferredFont(forTextStyle: .body).withTraits(.traitBold)
        titleLabel.numberOfLines = 0
        bodyLabel.font = .preferredFont(forTextStyle: .body)
        bodyLabel.textColor = .label
        bodyLabel.numberOfLines = 0
        tagsLabel.font = .preferredFont(forTextStyle: .footnote)
        tagsLabel.textColor = .systemBlue
        tagsLabel.numberOfLines = 0
        viewsLabel.font = .preferredFont(forTextStyle: .footnote)
        viewsLabel.textColor = .secondaryLabel
        [authorLabel, badgeLabel, titleLabel, bodyLabel, tagsLabel, viewsLabel].forEach {
            $0.adjustsFontForContentSizeCategory = true
        }

        menuButton.setImage(UIImage(systemName: "ellipsis"), for: .normal)
        menuButton.tintColor = .secondaryLabel
        menuButton.showsMenuAsPrimaryAction = true
        menuButton.accessibilityLabel = "timeline.accessibility.options".localized()

        likeButton.configuration?.imagePadding = 6
        likeButton.configuration?.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 12)
        likeButton.addAction(UIAction { [weak self] _ in self?.onLikeTapped?() }, for: .touchUpInside)
    }

    private func setupLayout() {
        let nameStack = UIStackView(arrangedSubviews: [authorLabel, badgeLabel])
        nameStack.axis = .vertical
        nameStack.spacing = 2

        let headerStack = UIStackView(arrangedSubviews: [avatarImageView, nameStack, menuButton])
        headerStack.alignment = .center
        headerStack.spacing = 12

        let footerStack = UIStackView(arrangedSubviews: [likeButton, viewsLabel, UIView()])
        footerStack.alignment = .center
        footerStack.spacing = 8

        let contentStack = UIStackView(arrangedSubviews: [headerStack, titleLabel, bodyLabel, tagsLabel, footerStack])
        contentStack.axis = .vertical
        contentStack.spacing = 8
        contentStack.setCustomSpacing(12, after: headerStack)
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(contentStack)

        let bottom = contentStack.bottomAnchor.constraint(equalTo: contentView.layoutMarginsGuide.bottomAnchor)
        bottom.priority = .defaultHigh

        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: contentView.layoutMarginsGuide.topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            bottom,
            avatarImageView.widthAnchor.constraint(equalToConstant: Self.avatarSize),
            avatarImageView.heightAnchor.constraint(equalToConstant: Self.avatarSize),
            menuButton.widthAnchor.constraint(equalToConstant: 44),
            menuButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }
}
