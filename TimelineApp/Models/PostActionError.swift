//
// PostActionError.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import Foundation

enum PostActionError: Error, Equatable {
    case notAuthenticated
    case notOwner
    case notDeleted
}

extension PostActionError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .notAuthenticated: return "error.notAuthenticated".localized()
        case .notOwner: return "error.notOwner".localized()
        case .notDeleted: return "error.notDeleted".localized()
        }
    }
}
