//
// AuthWorkerStub.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

@testable import TimelineApp

final class AuthWorkerStub: AuthWorkerProtocol, @unchecked Sendable {
    private(set) var receivedCredentials: [(username: String, password: String)] = []
    private let result: Result<UserSession, Error>

    init(result: Result<UserSession, Error>) {
        self.result = result
    }

    func login(username: String, password: String) async throws -> UserSession {
        receivedCredentials.append((username, password))
        return try result.get()
    }
}
