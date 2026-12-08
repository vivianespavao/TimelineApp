//
// BannerContent.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

struct BannerContent: Equatable {
    enum Style: Equatable {
        case success
        case error
    }

    let style: Style
    let title: String
    let message: String
}
