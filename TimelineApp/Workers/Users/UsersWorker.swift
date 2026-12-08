//
// UsersWorker.swift
//
// Created by Viviane Sevilha Pavão on 18/10/2026.
//

import HTTPContractKit

protocol UsersWorkerProtocol: Sendable {
    func fetchAuthors() async throws -> [Int: Author]
}

struct UsersWorker: UsersWorkerProtocol {
    private let network: NetworkServicing

    init(network: NetworkServicing) {
        self.network = network
    }

    func fetchAuthors() async throws -> [Int: Author] {
        let users = try await network.request(UserEndpoint.authors, as: UsersPageDTO.self).users
        return Dictionary(users.map { ($0.id, $0.toDomain()) }) { first, _ in first }
    }
}
