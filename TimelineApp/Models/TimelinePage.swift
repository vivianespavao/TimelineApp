//
// TimelinePage.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

struct TimelinePage: Equatable, Sendable {
    let posts: [Post]
    let total: Int
    let skip: Int

    var nextSkip: Int { skip + posts.count }
    var hasMore: Bool { nextSkip < total }
}
