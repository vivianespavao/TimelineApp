//
// LoginDTO.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import Foundation

struct LoginDTO: Decodable {
    let id: Int
    let username: String
    let firstName: String
    let lastName: String
    let image: String?
    let accessToken: String
}

extension LoginDTO {
    func toDomain() -> UserSession {
        let user = AuthenticatedUser(
            id: id,
            username: username,
            firstName: firstName,
            lastName: lastName,
            avatarURL: image.flatMap(URL.init(string:))
        )
        return UserSession(user: user, accessToken: accessToken)
    }
}
