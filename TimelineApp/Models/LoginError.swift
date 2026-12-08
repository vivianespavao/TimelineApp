//
// LoginError.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import Foundation

enum LoginError: Error, Equatable {
    case invalidCredentials
}

extension LoginError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidCredentials: return "error.invalidCredentials".localized()
        }
    }
}
