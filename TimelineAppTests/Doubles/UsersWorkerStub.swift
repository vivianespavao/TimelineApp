//
// UsersWorkerStub.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

@testable import TimelineApp

final class UsersWorkerStub: UsersWorkerProtocol, @unchecked Sendable {
    var result: Result<[Int: Author], Error>

    init(result: Result<[Int: Author], Error> = .success([Fixtures.author.id: Fixtures.author])) {
        self.result = result
    }

    func fetchAuthors() async throws -> [Int: Author] {
        try result.get()
    }
}
