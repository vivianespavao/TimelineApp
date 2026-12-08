//
// TimelineCoordinator.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import UIKit

@MainActor
protocol TimelineCoordinatorProtocol: AnyObject {
    func showPostEditor(mode: PostEditorMode)
    func showLogin()
}

@MainActor
protocol TimelineCoordinatorDelegate: AnyObject {
    func timelineCoordinatorDidLogout(_ coordinator: TimelineCoordinator)
}

@MainActor
final class TimelineCoordinator: TimelineCoordinatorProtocol {
    weak var delegate: TimelineCoordinatorDelegate?

    private weak var navigationController: UINavigationController?
    private weak var editorListener: PostEditorListener?
    private var editorCoordinator: PostEditorCoordinator?
    private let currentUser: AuthenticatedUser?
    private let dependencies: AppDependencies

    init(currentUser: AuthenticatedUser?, dependencies: AppDependencies) {
        self.currentUser = currentUser
        self.dependencies = dependencies
    }

    func start() -> UIViewController {
        let viewModel = TimelineViewModel(
            currentUser: currentUser,
            postsWorker: dependencies.postsWorker,
            usersWorker: dependencies.usersWorker,
            sessionStore: dependencies.sessionStore
        )
        viewModel.coordinator = self
        editorListener = viewModel

        let viewController = TimelineViewController(viewModel: viewModel, imageLoader: dependencies.imageLoader)
        let navigationController = UINavigationController(rootViewController: viewController)
        navigationController.navigationBar.prefersLargeTitles = true
        self.navigationController = navigationController
        return navigationController
    }

    func showPostEditor(mode: PostEditorMode) {
        guard let navigationController else { return }
        let coordinator = PostEditorCoordinator(mode: mode, listener: editorListener, dependencies: dependencies)
        coordinator.onFinish = { [weak self] in self?.editorCoordinator = nil }
        editorCoordinator = coordinator
        coordinator.start(from: navigationController)
    }

    func showLogin() {
        delegate?.timelineCoordinatorDidLogout(self)
    }
}
