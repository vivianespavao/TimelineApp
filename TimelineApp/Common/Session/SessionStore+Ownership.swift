//
// SessionStore+Ownership.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

extension SessionStoreProtocol {
    @discardableResult
    func ensureAuthenticated() async throws -> AuthenticatedUser {
        guard let user = await currentUser() else { throw PostActionError.notAuthenticated }
        return user
    }

    func ensureOwnership(of post: Post) async throws {
        let user = try await ensureAuthenticated()
        guard post.userId == user.id else { throw PostActionError.notOwner }
    }
}
