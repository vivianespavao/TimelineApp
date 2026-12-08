//
// AuthenticatedUser.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import Foundation

struct AuthenticatedUser: Equatable, Sendable {
    let id: Int
    let username: String
    let firstName: String
    let lastName: String
    let avatarURL: URL?

    var fullName: String { "\(firstName) \(lastName)" }
}
