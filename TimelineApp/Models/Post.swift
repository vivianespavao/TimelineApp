//
// Post.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import Foundation

struct Post: Equatable, Sendable {
    enum Origin: Hashable, Sendable {
        case remote
        case local(UUID)
    }

    struct Identifier: Hashable, Sendable {
        let id: Int
        let origin: Origin
    }

    let id: Int
    let userId: Int
    var title: String
    var body: String
    var tags: [String]
    var reactions: Reactions
    var views: Int
    var origin: Origin = .remote

    var identifier: Identifier { Identifier(id: id, origin: origin) }
    var isLocal: Bool { origin != .remote }
}
