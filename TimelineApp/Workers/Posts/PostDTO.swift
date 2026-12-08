//
// PostDTO.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

struct PostDTO: Decodable {
    let id: Int
    let title: String
    let body: String
    let userId: Int?
    let tags: [String]?
    let reactions: ReactionsDTO?
    let views: Int?
    let isDeleted: Bool?
}

extension PostDTO {
    func toDomain() -> Post {
        Post(
            id: id,
            userId: userId ?? 0,
            title: title,
            body: body,
            tags: tags ?? [],
            reactions: reactions?.toDomain() ?? .zero,
            views: views ?? 0
        )
    }
}
