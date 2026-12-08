//
// AuthWorkerTests.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import HTTPContractKit
import XCTest
@testable import TimelineApp

final class AuthWorkerTests: XCTestCase {
    func test_login_sendsPOSTAndMapsSession() async throws {
        let network = NetworkServicingSpy(json: """
        {"id": 1, "username": "emilys", "firstName": "Emily", "lastName": "Johnson",
         "image": "https://dummyjson.com/icon/emilys/128", "accessToken": "token"}
        """)
        let sut = AuthWorker(network: network)

        let session = try await sut.login(username: "emilys", password: "emilyspass")

        let endpoint = try XCTUnwrap(network.endpoints.first)
        XCTAssertEqual(endpoint.method, .post)
        XCTAssertEqual(endpoint.path, "/auth/login")
        XCTAssertEqual(session, Fixtures.session)
    }

    func test_login_withBadRequest_throwsInvalidCredentials() async {
        let error = NetworkError.clientError(statusCode: 400, data: Data())
        let sut = AuthWorker(network: NetworkServicingSpy(error: error))

        await XCTAssertThrowsError(LoginError.invalidCredentials) {
            _ = try await sut.login(username: "emilys", password: "wrong")
        }
    }
}
