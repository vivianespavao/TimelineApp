//
// ErrorMessageFormatter.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import Foundation
import HTTPContractKit

enum ErrorMessageFormatter {
    static let fallbackMessage = "error.generic".localized()

    static func message(for error: Error) -> String {
        if let networkError = error as? NetworkError {
            return message(for: networkError)
        }
        if let localizedError = error as? LocalizedError, let description = localizedError.errorDescription {
            return description
        }
        return fallbackMessage
    }

    private static func message(for error: NetworkError) -> String {
        switch error {
        case .transport:
            return "error.noConnection".localized()
        case .clientError(_, let data), .serverError(_, let data), .unexpectedStatusCode(_, let data):
            let networkMessage = tagged(error.localizedDescription, source: networkSource)
            guard let apiError = try? JSONDecoder().decode(APIErrorDTO.self, from: data) else {
                return networkMessage
            }
            return "\(networkMessage)\n\(tagged(apiError.message, source: apiSource))"
        default:
            return error.localizedDescription
        }
    }

    // MARK: Source tags

    private static let networkSource = "HTTPContractKit"
    private static let apiSource = "DummyJSON"

    /// Appends where the message came from, e.g. "Erro na requisição (HTTP 400) [HTTPContractKit]".
    private static func tagged(_ message: String, source: String) -> String {
        let trimmed = message.hasSuffix(".") ? String(message.dropLast()) : message
        return "\(trimmed) [\(source)]"
    }
}
