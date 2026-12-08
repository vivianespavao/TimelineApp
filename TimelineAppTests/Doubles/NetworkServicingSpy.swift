//
// NetworkServicingSpy.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import Foundation
import HTTPContractKit

final class NetworkServicingSpy: NetworkServicing, @unchecked Sendable {
    private(set) var endpoints: [any Endpoint] = []
    private let result: Result<Data, Error>

    init(json: String) {
        result = .success(Data(json.utf8))
    }

    init(error: Error) {
        result = .failure(error)
    }

    func request<T: Decodable>(_ endpoint: any Endpoint, as type: T.Type) async throws -> T {
        endpoints.append(endpoint)
        return try JSONDecoder().decode(type, from: result.get())
    }

    func requestData(_ endpoint: any Endpoint) async throws -> Data {
        endpoints.append(endpoint)
        return try result.get()
    }

    func request<T: Decodable>(url: String, as type: T.Type) async throws -> T {
        try JSONDecoder().decode(type, from: result.get())
    }

    func requestData(url: String) async throws -> Data {
        try result.get()
    }
}
