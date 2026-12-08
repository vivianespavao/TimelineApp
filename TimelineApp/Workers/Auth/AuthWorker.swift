//
// AuthWorker.swift
//
// Created by Viviane Sevilha Pavão on 18/10/2026.
//

import HTTPContractKit

protocol AuthWorkerProtocol: Sendable {
    func login(username: String, password: String) async throws -> UserSession
}

struct AuthWorker: AuthWorkerProtocol {
    static let sessionDurationInMinutes = 60

    private let network: NetworkServicing

    init(network: NetworkServicing) {
        self.network = network
    }

    func login(username: String, password: String) async throws -> UserSession {
        let request = LoginRequestDTO(
            username: username,
            password: password,
            expiresInMins: Self.sessionDurationInMinutes
        )
        do {
            return try await network.request(AuthEndpoint.login(request), as: LoginDTO.self).toDomain()
        } catch NetworkError.clientError(let statusCode, _) where statusCode == 400 || statusCode == 401 {
            throw LoginError.invalidCredentials
        }
    }
}
