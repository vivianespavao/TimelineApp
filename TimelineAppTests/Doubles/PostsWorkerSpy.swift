//
// PostsWorkerSpy.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

@testable import TimelineApp

final class PostsWorkerSpy: PostsWorkerProtocol, @unchecked Sendable {
    enum Message: Equatable {
        case fetchPosts(limit: Int, skip: Int)
        case createPost(PostDraft, userId: Int?)
        case updatePost(id: Int, PostDraft)
        case updateReactions(Reactions, id: Int)
        case deletePost(id: Int)
    }

    private(set) var messages: [Message] = []
    var fetchPostsResults: [Result<TimelinePage, Error>] = []
    var createPostResult: Result<Post, Error> = .success(Fixtures.post(id: 252))
    var updatePostResult: Result<Post, Error> = .success(Fixtures.post())
    var updateReactionsError: Error?
    var deletePostResult: Result<Bool, Error> = .success(true)

    func fetchPosts(limit: Int, skip: Int) async throws -> TimelinePage {
        messages.append(.fetchPosts(limit: limit, skip: skip))
        guard !fetchPostsResults.isEmpty else { return Fixtures.page([]) }
        return try fetchPostsResults.removeFirst().get()
    }

    func createPost(_ draft: PostDraft, userId: Int?) async throws -> Post {
        messages.append(.createPost(draft, userId: userId))
        return try createPostResult.get()
    }

    func updatePost(id: Int, with draft: PostDraft) async throws -> Post {
        messages.append(.updatePost(id: id, draft))
        return try updatePostResult.get()
    }

    func updateReactions(_ reactions: Reactions, forPostWithID id: Int) async throws -> Reactions {
        messages.append(.updateReactions(reactions, id: id))
        if let updateReactionsError {
            throw updateReactionsError
        }
        return reactions
    }

    func deletePost(id: Int) async throws -> Bool {
        messages.append(.deletePost(id: id))
        return try deletePostResult.get()
    }
}
