//
// PostEndpoint.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import HTTPContractKit

enum PostEndpoint: Endpoint {
    case list(limit: Int, skip: Int)
    case create(CreatePostRequestDTO)
    case update(id: Int, UpdatePostRequestDTO)
    case updateReactions(id: Int, UpdateReactionsRequestDTO)
    case delete(id: Int)

    var baseURL: String { DummyJSON.baseURL }

    var path: String {
        switch self {
        case .list: return "/posts"
        case .create: return "/posts/add"
        case .update(let id, _), .updateReactions(let id, _), .delete(let id): return "/posts/\(id)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .list: return .get
        case .create: return .post
        case .update: return .put
        case .updateReactions: return .patch
        case .delete: return .delete
        }
    }

    var headers: [String: String] { DummyJSON.defaultHeaders }

    var body: HTTPBody {
        switch self {
        case .create(let request): return .json(request)
        case .update(_, let request): return .json(request)
        case .updateReactions(_, let request): return .json(request)
        case .list, .delete: return .empty
        }
    }

    var queryItems: [String: String] {
        guard case let .list(limit, skip) = self else { return [:] }
        return ["limit": "\(limit)", "skip": "\(skip)"]
    }
}
