//
// LoginViewModelTests.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import XCTest
@testable import TimelineApp

@MainActor
final class LoginViewModelTests: XCTestCase {
    func test_login_onSuccess_startsSessionAndShowsTimeline() async {
        let sessionStore = SessionStore()
        let worker = AuthWorkerStub(result: .success(Fixtures.session))
        let (sut, view, coordinator) = makeSUT(worker: worker, sessionStore: sessionStore)

        await sut.login(username: "emilys", password: "emilyspass")

        XCTAssertEqual(worker.receivedCredentials.first?.username, "emilys")
        let token = await sessionStore.accessToken()
        XCTAssertEqual(token, "token")
        XCTAssertEqual(view.states, [.loading(buttonTitle: "Entrando...")])
        XCTAssertEqual(coordinator.shownTimelineUsers, [Fixtures.currentUser])
    }

    func test_login_onInvalidCredentials_displaysErrorBanner() async {
        let (sut, view, coordinator) = makeSUT(worker: AuthWorkerStub(result: .failure(LoginError.invalidCredentials)))

        await sut.login(username: "emilys", password: "wrong")

        let banner = BannerContent(style: .error, title: "Não foi possível entrar", message: "Usuário ou senha inválidos.")
        XCTAssertEqual(view.states, [.loading(buttonTitle: "Entrando..."), .failure(banner, buttonTitle: "Entrar")])
        XCTAssertTrue(coordinator.shownTimelineUsers.isEmpty)
    }

    func test_loginAnonymously_endsSessionAndShowsTimelineWithoutUser() async {
        let sessionStore = await Fixtures.loggedInSessionStore()
        let worker = AuthWorkerStub(result: .success(Fixtures.session))
        let (sut, _, coordinator) = makeSUT(worker: worker, sessionStore: sessionStore)

        await sut.loginAnonymously()

        XCTAssertTrue(worker.receivedCredentials.isEmpty)
        let token = await sessionStore.accessToken()
        XCTAssertNil(token)
        XCTAssertEqual(coordinator.shownTimelineUsers, [nil])
    }

    func test_fillDemoCredentials_displaysTestAccount() {
        let (sut, view, _) = makeSUT(worker: AuthWorkerStub(result: .success(Fixtures.session)))

        sut.fillDemoCredentials()

        XCTAssertEqual(view.credentials, [.init(username: "emilys", password: "emilyspass")])
    }

    func test_viewData_usesLoginButtonTitle() {
        let (sut, _, _) = makeSUT(worker: AuthWorkerStub(result: .success(Fixtures.session)))

        XCTAssertEqual(sut.viewData.loginButtonTitle, "Entrar")
    }

    private func makeSUT(
        worker: AuthWorkerStub,
        sessionStore: SessionStore = SessionStore()
    ) -> (LoginViewModel, LoginViewControllerSpy, LoginCoordinatorSpy) {
        let view = LoginViewControllerSpy()
        let coordinator = LoginCoordinatorSpy()
        let sut = LoginViewModel(worker: worker, sessionStore: sessionStore)
        sut.view = view
        sut.coordinator = coordinator
        return (sut, view, coordinator)
    }
}
