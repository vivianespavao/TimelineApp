//
// LoginViewData.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

struct LoginViewData: Equatable {
    let title: String
    let subtitle: String
    let usernamePlaceholder: String
    let passwordPlaceholder: String
    let loginButtonTitle: String
    let demoButtonTitle: String
    let anonymousButtonTitle: String
}

struct LoginCredentialsViewData: Equatable {
    let username: String
    let password: String
}

enum LoginStateViewData: Equatable {
    case loading(buttonTitle: String)
    case failure(BannerContent, buttonTitle: String)
}
