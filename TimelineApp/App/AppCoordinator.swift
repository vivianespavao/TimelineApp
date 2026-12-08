//
// AppCoordinator.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import UIKit

@MainActor
final class AppCoordinator {
    private let window: UIWindow
    private let dependencies: AppDependencies
    private var childCoordinator: AnyObject?

    init(window: UIWindow, dependencies: AppDependencies) {
        self.window = window
        self.dependencies = dependencies
    }

    func start() {
        window.rootViewController = makeLogin()
        window.makeKeyAndVisible()
    }

    private func showLogin() {
        window.setRoot(makeLogin())
    }

    private func showTimeline(for user: AuthenticatedUser?) {
        let coordinator = TimelineCoordinator(currentUser: user, dependencies: dependencies)
        coordinator.delegate = self
        childCoordinator = coordinator
        window.setRoot(coordinator.start())
    }

    private func makeLogin() -> UIViewController {
        let coordinator = LoginCoordinator(dependencies: dependencies)
        coordinator.delegate = self
        childCoordinator = coordinator
        return coordinator.start()
    }
}

extension AppCoordinator: LoginCoordinatorDelegate {
    func loginCoordinator(_ coordinator: LoginCoordinator, didFinishWith user: AuthenticatedUser?) {
        showTimeline(for: user)
    }
}

extension AppCoordinator: TimelineCoordinatorDelegate {
    func timelineCoordinatorDidLogout(_ coordinator: TimelineCoordinator) {
        showLogin()
    }
}
