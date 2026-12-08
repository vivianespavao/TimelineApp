//
// PostsWorkerTests.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import HTTPContractKit
import XCTest
@testable import TimelineApp

final class PostsWorkerTests: XCTestCase {
    private let postJSON = """
    {"id": 1, "title": "Título", "body": "Conteúdo", "userId": 121, "tags": ["swift"],
     "reactions": {"likes": 5, "dislikes": 1}, "views": 30, "isDeleted": true}
    """

    func test_fetchPosts_sendsGETWithPagination() async throws {
        let network = NetworkServicingSpy(json: #"{"posts": [], "total": 251, "skip": 40, "limit": 20}"#)
        let sut = PostsWorker(network: network)

        let page = try await sut.fetchPosts(limit: 20, skip: 40)

        let endpoint = try XCTUnwrap(network.endpoints.first)
        XCTAssertEqual(endpoint.method, .get)
        XCTAssertEqual(endpoint.path, "/posts")
        XCTAssertEqual(endpoint.queryItems, ["limit": "20", "skip": "40"])
        XCTAssertEqual(page, TimelinePage(posts: [], total: 251, skip: 40))
    }

    func test_createPost_sendsPOSTWithDraftAndUser() async throws {
        let network = NetworkServicingSpy(json: postJSON)
        let sut = PostsWorker(network: network)

        _ = try await sut.createPost(PostDraft(title: "Olá", body: "Mundo"), userId: 1)

        let endpoint = try XCTUnwrap(network.endpoints.first)
        XCTAssertEqual(endpoint.method, .post)
        XCTAssertEqual(endpoint.path, "/posts/add")
        XCTAssertEqual(try jsonBody(of: endpoint), ["title": "Olá", "body": "Mundo", "userId": 1])
    }

    func test_createPost_withoutUser_omitsUserId() async throws {
        let network = NetworkServicingSpy(json: postJSON)
        let sut = PostsWorker(network: network)

        _ = try await sut.createPost(PostDraft(title: "Olá", body: "Mundo"), userId: nil)

        let endpoint = try XCTUnwrap(network.endpoints.first)
        XCTAssertEqual(try jsonBody(of: endpoint), ["title": "Olá", "body": "Mundo"])
    }

    func test_updatePost_sendsPUTWithFullContent() async throws {
        let network = NetworkServicingSpy(json: postJSON)
        let sut = PostsWorker(network: network)

        let post = try await sut.updatePost(id: 1, with: PostDraft(title: "Novo", body: "Texto"))

        let endpoint = try XCTUnwrap(network.endpoints.first)
        XCTAssertEqual(endpoint.method, .put)
        XCTAssertEqual(endpoint.path, "/posts/1")
        XCTAssertEqual(try jsonBody(of: endpoint), ["title": "Novo", "body": "Texto"])
        XCTAssertEqual(post.reactions, Reactions(likes: 5, dislikes: 1))
    }

    func test_updateReactions_sendsPATCHWithOnlyReactions() async throws {
        let network = NetworkServicingSpy(json: postJSON)
        let sut = PostsWorker(network: network)

        let reactions = try await sut.updateReactions(Reactions(likes: 6, dislikes: 1), forPostWithID: 1)

        let endpoint = try XCTUnwrap(network.endpoints.first)
        XCTAssertEqual(endpoint.method, .patch)
        XCTAssertEqual(endpoint.path, "/posts/1")
        XCTAssertEqual(try jsonBody(of: endpoint), ["reactions": ["likes": 6, "dislikes": 1]])
        XCTAssertEqual(reactions, Reactions(likes: 5, dislikes: 1))
    }

    func test_deletePost_sendsDELETEAndReturnsServerConfirmation() async throws {
        let network = NetworkServicingSpy(json: postJSON)
        let sut = PostsWorker(network: network)

        let isDeleted = try await sut.deletePost(id: 1)

        let endpoint = try XCTUnwrap(network.endpoints.first)
        XCTAssertEqual(endpoint.method, .delete)
        XCTAssertEqual(endpoint.path, "/posts/1")
        XCTAssertTrue(isDeleted)
    }

    func test_fetchPosts_propagatesNetworkError() async {
        let error = NetworkError.serverError(statusCode: 500, data: Data())
        let sut = PostsWorker(network: NetworkServicingSpy(error: error))

        await XCTAssertThrowsError(error) {
            _ = try await sut.fetchPosts(limit: 20, skip: 0)
        }
    }

    private func jsonBody(of endpoint: any Endpoint) throws -> NSDictionary {
        guard case .json(let value) = endpoint.body else {
            XCTFail("Expected a JSON body")
            return [:]
        }
        let data = try JSONEncoder().encode(value)
        return try XCTUnwrap(JSONSerialization.jsonObject(with: data) as? NSDictionary)
    }
}
