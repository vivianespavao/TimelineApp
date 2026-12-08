//
// ErrorMessageFormatterTests.swift
//
// Created by Viviane Sevilha Pavão on 08/12/2026.
//

import HTTPContractKit
import XCTest
@testable import TimelineApp

final class ErrorMessageFormatterTests: XCTestCase {
    func test_message_clientErrorWithAPIMessage_tagsEachSource() {
        let error = NetworkError.clientError(statusCode: 400, data: Data(#"{"message":"User id is required"}"#.utf8))

        XCTAssertEqual(
            ErrorMessageFormatter.message(for: error),
            "Erro na requisição (HTTP 400) [HTTPContractKit]\nUser id is required [DummyJSON]"
        )
    }

    func test_message_clientErrorWithoutAPIMessage_tagsOnlyNetworkSource() {
        let error = NetworkError.clientError(statusCode: 404, data: Data())

        XCTAssertEqual(ErrorMessageFormatter.message(for: error), "Erro na requisição (HTTP 404) [HTTPContractKit]")
    }

    func test_message_serverErrorWithAPIMessage_tagsEachSource() {
        let error = NetworkError.serverError(statusCode: 500, data: Data(#"{"message":"Internal error"}"#.utf8))

        XCTAssertEqual(
            ErrorMessageFormatter.message(for: error),
            "Erro no servidor (HTTP 500) [HTTPContractKit]\nInternal error [DummyJSON]"
        )
    }

    func test_message_transportError_displaysNoConnection() {
        let error = NetworkError.transport(URLError(.notConnectedToInternet))

        XCTAssertEqual(
            ErrorMessageFormatter.message(for: error),
            "Sem conexão com a internet. Verifique sua rede e tente novamente."
        )
    }

    func test_message_localizedError_usesItsDescription() {
        XCTAssertEqual(
            ErrorMessageFormatter.message(for: PostActionError.notOwner),
            "Você só pode alterar os seus próprios posts."
        )
    }

    func test_message_unknownError_usesFallbackMessage() {
        struct UnknownError: Error {}

        XCTAssertEqual(ErrorMessageFormatter.message(for: UnknownError()), "Algo deu errado. Tente novamente.")
    }
}
