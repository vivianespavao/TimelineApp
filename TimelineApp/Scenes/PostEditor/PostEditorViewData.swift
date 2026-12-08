//
// PostEditorViewData.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

enum PostEditorMode: Equatable {
    case create
    case edit(Post)
}

struct PostEditorViewData: Equatable {
    let screenTitle: String
    let submitButtonTitle: String
    let cancelButtonTitle: String
    let titlePlaceholder: String
    let bodyPlaceholder: String
    let initialTitle: String
    let initialBody: String
}

enum PostEditorSubmitViewData: Equatable {
    case submitting
    case success(BannerContent)
    case failure(BannerContent)
}
