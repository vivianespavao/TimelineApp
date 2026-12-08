//
// UserDTO.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import Foundation

struct UsersPageDTO: Decodable {
    let users: [UserDTO]
}

struct UserDTO: Decodable {
    let id: Int
    let firstName: String
    let lastName: String
    let image: String?
}

extension UserDTO {
    func toDomain() -> Author {
        Author(id: id, name: "\(firstName) \(lastName)", avatarURL: image.flatMap(URL.init(string:)))
    }
}
