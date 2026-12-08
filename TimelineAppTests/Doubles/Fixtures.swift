//
// Fixtures.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import Foundation
@testable import TimelineApp

enum Fixtures {
    static let currentUser = AuthenticatedUser(
        id: 1,
        username: "emilys",
        firstName: "Emily",
        lastName: "Johnson",
        avatarURL: URL(string: "https://dummyjson.com/icon/emilys/128")
    )

    static let session = UserSession(user: currentUser, accessToken: "token")

    static let author = Author(id: 2, name: "Michael Williams", avatarURL: nil)

    static func post(
        id: Int = 15,
        userId: Int = 1,
        likes: Int = 10,
        origin: Post.Origin = .remote
    ) -> Post {
        Post(
            id: id,
            userId: userId,
            title: "Título",
            body: "Conteúdo",
            tags: ["swift"],
            reactions: Reactions(likes: likes, dislikes: 1),
            views: 100,
            origin: origin
        )
    }

    static func page(_ posts: [Post], total: Int? = nil, skip: Int = 0) -> TimelinePage {
        TimelinePage(posts: posts, total: total ?? posts.count, skip: skip)
    }

    static func loggedInSessionStore() async -> SessionStore {
        let store = SessionStore()
        await store.start(session)
        return store
    }
}
