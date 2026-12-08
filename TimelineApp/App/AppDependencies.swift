//
// AppDependencies.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import HTTPContractKit

@MainActor
final class AppDependencies {
    let sessionStore: SessionStoreProtocol
    let imageLoader: ImageLoaderProtocol
    let authWorker: AuthWorkerProtocol
    let postsWorker: PostsWorkerProtocol
    let usersWorker: UsersWorkerProtocol

    init(sessionStore: SessionStoreProtocol = SessionStore()) {
        self.sessionStore = sessionStore
        let configuration = NetworkConfiguration(
            interceptors: [BearerTokenInterceptor { await sessionStore.accessToken() }],
            isLoggingEnabled: true
        )
        let network = HTTPContractKitFactory.makeService(configuration: configuration)
        authWorker = AuthWorker(network: network)
        postsWorker = PostsWorker(network: network)
        usersWorker = UsersWorker(network: network)
        imageLoader = ImageLoader(network: HTTPContractKitFactory.makeService())
    }
}
