//
// AppCoordinatorTests.swift
//
// Created by Viviane Sevilha Pavão on 08/12/2026.
//

import UIKit
import XCTest
@testable import TimelineApp

@MainActor
final class AppCoordinatorTests: XCTestCase {
    /// Regression: the login coordinator was only weakly referenced, so it was deallocated
    /// right after `start()` and the "Entrar" button kept loading forever.
    func test_start_keepsLoginCoordinatorAlive() throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 568))
        let sut = AppCoordinator(window: window, dependencies: AppDependencies())

        sut.start()

        let loginController = try XCTUnwrap(window.rootViewController as? LoginViewController)
        let viewModel = try XCTUnwrap(Mirror(reflecting: loginController).descendant("viewModel") as? LoginViewModel)
        XCTAssertNotNil(viewModel.coordinator)
    }
}
