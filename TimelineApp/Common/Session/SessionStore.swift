//
// SessionStore.swift
//
// Created by Viviane Sevilha Pavão on 18/10/2026.
//

protocol SessionStoreProtocol: Sendable {
    func start(_ session: UserSession) async
    func end() async
    func currentUser() async -> AuthenticatedUser?
    func accessToken() async -> String?
}

actor SessionStore: SessionStoreProtocol {
    private var session: UserSession?

    func start(_ session: UserSession) {
        self.session = session
    }

    func end() {
        session = nil
    }

    func currentUser() -> AuthenticatedUser? {
        session?.user
    }

    func accessToken() -> String? {
        session?.accessToken
    }
}
