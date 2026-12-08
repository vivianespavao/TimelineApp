//
// PostRequestDTOs.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

struct CreatePostRequestDTO: Encodable, Sendable {
    let title: String
    let body: String
    let userId: Int?
}

struct UpdatePostRequestDTO: Encodable, Sendable {
    let title: String
    let body: String
}

struct UpdateReactionsRequestDTO: Encodable, Sendable {
    let reactions: ReactionsDTO
}
