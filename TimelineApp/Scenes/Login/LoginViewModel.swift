//
// LoginViewModel.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

@MainActor
protocol LoginViewControllerProtocol: AnyObject {
    func displayCredentials(_ viewData: LoginCredentialsViewData)
    func displayState(_ state: LoginStateViewData)
}

@MainActor
protocol LoginViewModelProtocol: AnyObject {
    var view: LoginViewControllerProtocol? { get set }
    var viewData: LoginViewData { get }
    func fillDemoCredentials()
    func login(username: String, password: String) async
    func loginAnonymously() async
}

@MainActor
final class LoginViewModel: LoginViewModelProtocol {
    static let demoUsername = "emilys"
    static let demoPassword = "emilyspass"

    weak var view: LoginViewControllerProtocol?
    weak var coordinator: LoginCoordinatorProtocol?
    private var isLoggingIn = false

    private let worker: AuthWorkerProtocol
    private let sessionStore: SessionStoreProtocol

    init(worker: AuthWorkerProtocol, sessionStore: SessionStoreProtocol) {
        self.worker = worker
        self.sessionStore = sessionStore
    }

    var viewData: LoginViewData {
        LoginViewData(
            title: "login.title".localized(),
            subtitle: "login.subtitle".localized(),
            usernamePlaceholder: "login.username".localized(),
            passwordPlaceholder: "login.password".localized(),
            loginButtonTitle: Self.loginButtonTitle,
            demoButtonTitle: "login.button.demo".localized(),
            anonymousButtonTitle: "login.button.anonymous".localized()
        )
    }

    func fillDemoCredentials() {
        view?.displayCredentials(LoginCredentialsViewData(username: Self.demoUsername, password: Self.demoPassword))
    }

    func loginAnonymously() async {
        guard !isLoggingIn else { return }
        await sessionStore.end()
        coordinator?.showTimeline(for: nil)
    }

    func login(username: String, password: String) async {
        guard !isLoggingIn else { return }
        isLoggingIn = true
        defer { isLoggingIn = false }
        view?.displayState(.loading(buttonTitle: Self.loadingButtonTitle))

        do {
            let session = try await worker.login(username: username, password: password)
            await sessionStore.start(session)
            coordinator?.showTimeline(for: session.user)
        } catch {
            let banner = BannerContent(
                style: .error,
                title: "login.error.title".localized(),
                message: ErrorMessageFormatter.message(for: error)
            )
            view?.displayState(.failure(banner, buttonTitle: Self.loginButtonTitle))
        }
    }

    private static let loginButtonTitle = "login.button.enter".localized()
    private static let loadingButtonTitle = "login.button.entering".localized()
}
