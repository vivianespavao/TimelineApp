//
// UserEndpoint.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import HTTPContractKit

enum UserEndpoint: Endpoint {
    case authors

    var baseURL: String { DummyJSON.baseURL }

    var path: String {
        switch self {
        case .authors: return "/users"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .authors: return .get
        }
    }

    var headers: [String: String] { DummyJSON.defaultHeaders }

    var body: HTTPBody { .empty }

    var queryItems: [String: String] {
        switch self {
        case .authors: return ["limit": "0", "select": "firstName,lastName,image"]
        }
    }
}
