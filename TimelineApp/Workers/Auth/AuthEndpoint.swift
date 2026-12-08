//
// AuthEndpoint.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import HTTPContractKit

enum AuthEndpoint: Endpoint {
    case login(LoginRequestDTO)

    var baseURL: String { DummyJSON.baseURL }

    var path: String {
        switch self {
        case .login: return "/auth/login"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .login: return .post
        }
    }

    var headers: [String: String] { DummyJSON.defaultHeaders }

    var body: HTTPBody {
        switch self {
        case .login(let request): return .json(request)
        }
    }
}
