//
// PostEditorCoordinatorSpy.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

@testable import TimelineApp

@MainActor
final class PostEditorCoordinatorSpy: PostEditorCoordinatorProtocol {
    private(set) var savedPosts: [(post: Post, mode: PostEditorMode)] = []
    private(set) var cancelCount = 0

    func postEditorDidSave(_ post: Post, mode: PostEditorMode) {
        savedPosts.append((post, mode))
    }

    func postEditorDidCancel() {
        cancelCount += 1
    }
}
