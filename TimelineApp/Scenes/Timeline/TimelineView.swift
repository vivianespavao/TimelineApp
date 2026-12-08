//
// TimelineView.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import UIKit

final class TimelineView: UIView {
    let tableView = UITableView(frame: .zero, style: .plain)
    let messageView = TimelineMessageView()

    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let pagingIndicator = UIActivityIndicatorView(style: .medium)

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
        setupLayout()
    }

    required init?(coder: NSCoder) {
        nil
    }

    func showLoading() {
        loadingIndicator.startAnimating()
        tableView.isHidden = true
        messageView.isHidden = true
    }

    func showList() {
        loadingIndicator.stopAnimating()
        tableView.isHidden = false
        messageView.isHidden = true
    }

    func showMessage(_ viewData: TimelineMessageViewData) {
        loadingIndicator.stopAnimating()
        tableView.isHidden = true
        messageView.isHidden = false
        messageView.configure(
            message: viewData.message,
            systemImageName: viewData.systemImageName,
            buttonTitle: viewData.buttonTitle
        )
    }

    func setPaging(isLoading: Bool) {
        if isLoading {
            pagingIndicator.startAnimating()
        } else {
            pagingIndicator.stopAnimating()
        }
    }

    private func setupViews() {
        backgroundColor = .systemBackground

        tableView.translatesAutoresizingMaskIntoConstraints = false
        pagingIndicator.frame = CGRect(x: 0, y: 0, width: 0, height: 56)
        tableView.tableFooterView = pagingIndicator

        loadingIndicator.hidesWhenStopped = true
        loadingIndicator.translatesAutoresizingMaskIntoConstraints = false

        messageView.isHidden = true
        messageView.translatesAutoresizingMaskIntoConstraints = false

        [tableView, messageView, loadingIndicator].forEach(addSubview)
    }

    private func setupLayout() {
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: topAnchor),
            tableView.leadingAnchor.constraint(equalTo: leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: bottomAnchor),
            messageView.topAnchor.constraint(equalTo: safeAreaLayoutGuide.topAnchor),
            messageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            messageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            messageView.bottomAnchor.constraint(equalTo: safeAreaLayoutGuide.bottomAnchor),
            loadingIndicator.centerXAnchor.constraint(equalTo: centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }
}
