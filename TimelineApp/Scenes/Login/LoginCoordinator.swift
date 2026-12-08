//
// LoginCoordinator.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import UIKit

@MainActor
protocol LoginCoordinatorProtocol: AnyObject {
    func showTimeline(for user: AuthenticatedUser?)
}

@MainActor
protocol LoginCoordinatorDelegate: AnyObject {
    func loginCoordinator(_ coordinator: LoginCoordinator, didFinishWith user: AuthenticatedUser?)
}

@MainActor
final class LoginCoordinator: LoginCoordinatorProtocol {
    weak var delegate: LoginCoordinatorDelegate?

    private let dependencies: AppDependencies

    init(dependencies: AppDependencies) {
        self.dependencies = dependencies
    }

    func start() -> UIViewController {
        let viewModel = LoginViewModel(worker: dependencies.authWorker, sessionStore: dependencies.sessionStore)
        viewModel.coordinator = self
        return LoginViewController(viewModel: viewModel)
    }

    func showTimeline(for user: AuthenticatedUser?) {
        delegate?.loginCoordinator(self, didFinishWith: user)
    }
}
