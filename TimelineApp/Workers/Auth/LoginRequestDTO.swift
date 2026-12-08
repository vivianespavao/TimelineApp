//
// LoginRequestDTO.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

struct LoginRequestDTO: Encodable, Sendable {
    let username: String
    let password: String
    let expiresInMins: Int
}
