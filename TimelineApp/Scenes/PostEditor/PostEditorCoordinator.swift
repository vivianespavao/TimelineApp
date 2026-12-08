//
// PostEditorCoordinator.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import UIKit

@MainActor
protocol PostEditorCoordinatorProtocol: AnyObject {
    func postEditorDidSave(_ post: Post, mode: PostEditorMode)
    func postEditorDidCancel()
}

@MainActor
final class PostEditorCoordinator: PostEditorCoordinatorProtocol {
    var onFinish: (() -> Void)?

    private weak var listener: PostEditorListener?
    private weak var navigationController: UINavigationController?
    private let mode: PostEditorMode
    private let dependencies: AppDependencies

    init(mode: PostEditorMode, listener: PostEditorListener?, dependencies: AppDependencies) {
        self.mode = mode
        self.listener = listener
        self.dependencies = dependencies
    }

    func start(from presenter: UIViewController) {
        let viewModel = PostEditorViewModel(mode: mode, worker: dependencies.postsWorker, sessionStore: dependencies.sessionStore)
        viewModel.coordinator = self
        let navigationController = UINavigationController(rootViewController: PostEditorViewController(viewModel: viewModel))
        self.navigationController = navigationController
        presenter.present(navigationController, animated: true)
    }

    func postEditorDidSave(_ post: Post, mode: PostEditorMode) {
        switch mode {
        case .create: listener?.postEditorDidCreate(post)
        case .edit: listener?.postEditorDidUpdate(post)
        }
        finish()
    }

    func postEditorDidCancel() {
        finish()
    }

    private func finish() {
        navigationController?.dismiss(animated: true)
        onFinish?()
    }
}
