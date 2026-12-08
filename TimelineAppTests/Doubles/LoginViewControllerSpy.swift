//
// LoginViewControllerSpy.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

@testable import TimelineApp

@MainActor
final class LoginViewControllerSpy: LoginViewControllerProtocol {
    private(set) var credentials: [LoginCredentialsViewData] = []
    private(set) var states: [LoginStateViewData] = []

    func displayCredentials(_ viewData: LoginCredentialsViewData) {
        credentials.append(viewData)
    }

    func displayState(_ state: LoginStateViewData) {
        states.append(state)
    }
}
