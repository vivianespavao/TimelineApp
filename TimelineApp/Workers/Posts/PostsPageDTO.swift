//
// PostsPageDTO.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

struct PostsPageDTO: Decodable {
    let posts: [PostDTO]
    let total: Int
    let skip: Int
}

extension PostsPageDTO {
    func toDomain() -> TimelinePage {
        TimelinePage(posts: posts.map { $0.toDomain() }, total: total, skip: skip)
    }
}
