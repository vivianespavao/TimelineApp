//
// TimelineViewController.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import UIKit

final class TimelineViewController: UIViewController {
    private let viewModel: TimelineViewModelProtocol
    private let imageLoader: ImageLoaderProtocol
    private let contentView = TimelineView()
    private lazy var screen = viewModel.viewData
    private lazy var dataSource = TimelineDiffableDataSource(tableView: contentView.tableView) { [weak self] cell, item in
        self?.configure(cell, with: item)
    }

    init(viewModel: TimelineViewModelProtocol, imageLoader: ImageLoaderProtocol) {
        self.viewModel = viewModel
        self.imageLoader = imageLoader
        super.init(nibName: nil, bundle: nil)
        viewModel.view = self
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func loadView() {
        view = contentView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        setupNavigationItems()
        setupTableView()
        contentView.messageView.onButtonTapped = { [weak self] in
            self?.loadPosts(isRefresh: false)
        }
        loadPosts(isRefresh: false)
    }

    private func setupNavigationItems() {
        title = screen.title
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            systemItem: .compose,
            primaryAction: UIAction { [weak self] _ in self?.viewModel.compose() }
        )
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: screen.logoutButtonTitle,
            primaryAction: UIAction { [weak self] _ in
                guard let self else { return }
                Task { await self.viewModel.logout() }
            }
        )
    }

    private func setupTableView() {
        let tableView = contentView.tableView
        tableView.delegate = self
        _ = dataSource
        tableView.refreshControl = UIRefreshControl(frame: .zero, primaryAction: UIAction { [weak self] _ in
            guard let self else { return }
            Task {
                await self.viewModel.loadPosts(isRefresh: true)
                self.contentView.tableView.refreshControl?.endRefreshing()
            }
        })
    }

    private func loadPosts(isRefresh: Bool) {
        Task { await viewModel.loadPosts(isRefresh: isRefresh) }
    }

    private func configure(_ cell: PostCell, with item: TimelinePostViewData) {
        let identifier = item.identifier
        cell.configure(
            with: item,
            editTitle: screen.editActionTitle,
            deleteTitle: screen.deleteActionTitle,
            imageLoader: imageLoader
        )
        cell.onLikeTapped = { [weak self] in
            guard let self else { return }
            Task { await self.viewModel.toggleLike(identifier) }
        }
        cell.onEditTapped = { [weak self] in
            self?.viewModel.edit(identifier)
        }
        cell.onDeleteTapped = { [weak self] in
            self?.confirmDelete(identifier)
        }
    }

    private func confirmDelete(_ identifier: Post.Identifier) {
        let content = screen.deleteConfirmation
        let alert = UIAlertController(title: content.title, message: content.message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: screen.cancelActionTitle, style: .cancel))
        alert.addAction(UIAlertAction(title: screen.deleteActionTitle, style: .destructive) { [weak self] _ in
            guard let self else { return }
            Task { await self.viewModel.deletePost(identifier) }
        })
        present(alert, animated: true)
    }
}

extension TimelineViewController: TimelineViewControllerProtocol {
    func displayContent(_ content: TimelineContentViewData) {
        switch content {
        case .loading:
            contentView.showLoading()
        case .list(let posts):
            contentView.showList()
            dataSource.apply(posts)
        case .empty(let message):
            dataSource.apply([])
            contentView.showMessage(message)
        case .failure(let message):
            contentView.showMessage(message)
        }
    }

    func displayPaging(isLoading: Bool) {
        contentView.setPaging(isLoading: isLoading)
    }

    func displayAlert(_ alert: AlertContent) {
        showAlert(alert)
    }

    func displayBanner(_ banner: BannerContent) {
        view.window?.showBanner(banner)
    }
}

extension TimelineViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let index = indexPath.row
        Task { await viewModel.loadNextPage(displayedIndex: index) }
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        guard let item = dataSource.item(at: indexPath), item.canModify else { return nil }
        let identifier = item.identifier
        let delete = UIContextualAction(style: .destructive, title: screen.deleteActionTitle) { [weak self] _, _, completion in
            self?.confirmDelete(identifier)
            completion(true)
        }
        delete.image = UIImage(systemName: "trash")
        let edit = UIContextualAction(style: .normal, title: screen.editActionTitle) { [weak self] _, _, completion in
            self?.viewModel.edit(identifier)
            completion(true)
        }
        edit.image = UIImage(systemName: "pencil")
        edit.backgroundColor = .systemBlue
        return UISwipeActionsConfiguration(actions: [delete, edit])
    }
}
