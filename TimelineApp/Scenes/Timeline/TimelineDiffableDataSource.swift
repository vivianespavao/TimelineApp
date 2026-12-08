//
// TimelineDiffableDataSource.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import UIKit

@MainActor
final class TimelineDiffableDataSource {
    typealias CellConfigurator = (PostCell, TimelinePostViewData) -> Void

    private typealias Snapshot = NSDiffableDataSourceSnapshot<Int, Post.Identifier>

    private let tableView: UITableView
    private let configureCell: CellConfigurator
    private var items: [Post.Identifier: TimelinePostViewData] = [:]
    private lazy var dataSource = UITableViewDiffableDataSource<Int, Post.Identifier>(
        tableView: tableView
    ) { [weak self] tableView, indexPath, identifier in
        let cell = tableView.dequeueReusableCell(withIdentifier: PostCell.reuseIdentifier, for: indexPath)
        guard let self, let postCell = cell as? PostCell, let item = items[identifier] else { return cell }
        configureCell(postCell, item)
        return postCell
    }

    init(tableView: UITableView, configureCell: @escaping CellConfigurator) {
        self.tableView = tableView
        self.configureCell = configureCell
        tableView.register(PostCell.self, forCellReuseIdentifier: PostCell.reuseIdentifier)
        tableView.dataSource = dataSource
    }

    func item(at indexPath: IndexPath) -> TimelinePostViewData? {
        dataSource.itemIdentifier(for: indexPath).flatMap { items[$0] }
    }

    func apply(_ posts: [TimelinePostViewData]) {
        let previous = items
        items = Dictionary(posts.map { ($0.identifier, $0) }) { first, _ in first }

        var snapshot = Snapshot()
        snapshot.appendSections([0])
        snapshot.appendItems(posts.map(\.identifier))
        let changed = posts.filter { post in
            previous[post.identifier].map { $0 != post } ?? false
        }
        snapshot.reconfigureItems(changed.map(\.identifier))
        dataSource.apply(snapshot, animatingDifferences: !previous.isEmpty)
    }
}
