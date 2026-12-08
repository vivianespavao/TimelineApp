//
// UserSession.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

struct UserSession: Equatable, Sendable {
    let user: AuthenticatedUser
    let accessToken: String
}
