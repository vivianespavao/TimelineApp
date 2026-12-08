//
// PostsWorker.swift
//
// Created by Viviane Sevilha Pavão on 18/10/2026.
//

import HTTPContractKit

protocol PostsWorkerProtocol: Sendable {
    func fetchPosts(limit: Int, skip: Int) async throws -> TimelinePage
    func createPost(_ draft: PostDraft, userId: Int?) async throws -> Post
    func updatePost(id: Int, with draft: PostDraft) async throws -> Post
    func updateReactions(_ reactions: Reactions, forPostWithID id: Int) async throws -> Reactions
    func deletePost(id: Int) async throws -> Bool
}

struct PostsWorker: PostsWorkerProtocol {
    private let network: NetworkServicing

    init(network: NetworkServicing) {
        self.network = network
    }

    func fetchPosts(limit: Int, skip: Int) async throws -> TimelinePage {
        try await network.request(PostEndpoint.list(limit: limit, skip: skip), as: PostsPageDTO.self).toDomain()
    }

    func createPost(_ draft: PostDraft, userId: Int?) async throws -> Post {
        let request = CreatePostRequestDTO(title: draft.title, body: draft.body, userId: userId)
        return try await network.request(PostEndpoint.create(request), as: PostDTO.self).toDomain()
    }

    func updatePost(id: Int, with draft: PostDraft) async throws -> Post {
        let request = UpdatePostRequestDTO(title: draft.title, body: draft.body)
        return try await network.request(PostEndpoint.update(id: id, request), as: PostDTO.self).toDomain()
    }

    func updateReactions(_ reactions: Reactions, forPostWithID id: Int) async throws -> Reactions {
        let request = UpdateReactionsRequestDTO(reactions: ReactionsDTO(reactions))
        let response = try await network.request(PostEndpoint.updateReactions(id: id, request), as: PostDTO.self)
        return response.reactions?.toDomain() ?? reactions
    }

    func deletePost(id: Int) async throws -> Bool {
        try await network.request(PostEndpoint.delete(id: id), as: PostDTO.self).isDeleted ?? false
    }
}
