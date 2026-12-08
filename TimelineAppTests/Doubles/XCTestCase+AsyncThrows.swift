//
// XCTestCase+AsyncThrows.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import XCTest

extension XCTestCase {
    func XCTAssertThrowsError<E: Error & Equatable>(
        _ expected: E,
        file: StaticString = #filePath,
        line: UInt = #line,
        _ operation: () async throws -> Void
    ) async {
        do {
            try await operation()
            XCTFail("Expected \(expected) to be thrown", file: file, line: line)
        } catch let error as E {
            XCTAssertEqual(error, expected, file: file, line: line)
        } catch {
            XCTFail("Unexpected error: \(error)", file: file, line: line)
        }
    }
}
