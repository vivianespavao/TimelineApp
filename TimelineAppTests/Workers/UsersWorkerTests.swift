//
// UsersWorkerTests.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import XCTest
@testable import TimelineApp

final class UsersWorkerTests: XCTestCase {
    func test_fetchAuthors_sendsGETAndIndexesAuthorsByID() async throws {
        let network = NetworkServicingSpy(json: """
        {"users": [{"id": 2, "firstName": "Michael", "lastName": "Williams", "image": null}]}
        """)
        let sut = UsersWorker(network: network)

        let authors = try await sut.fetchAuthors()

        let endpoint = try XCTUnwrap(network.endpoints.first)
        XCTAssertEqual(endpoint.method, .get)
        XCTAssertEqual(endpoint.path, "/users")
        XCTAssertEqual(authors, [2: Fixtures.author])
    }
}
