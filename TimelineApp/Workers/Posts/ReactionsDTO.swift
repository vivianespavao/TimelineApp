//
// ReactionsDTO.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

struct ReactionsDTO: Codable, Sendable {
    let likes: Int
    let dislikes: Int
}

extension ReactionsDTO {
    init(_ reactions: Reactions) {
        self.init(likes: reactions.likes, dislikes: reactions.dislikes)
    }

    func toDomain() -> Reactions {
        Reactions(likes: likes, dislikes: dislikes)
    }
}
