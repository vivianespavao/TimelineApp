//
// Reactions.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

struct Reactions: Equatable, Sendable {
    static let zero = Reactions(likes: 0, dislikes: 0)

    var likes: Int
    var dislikes: Int
}
