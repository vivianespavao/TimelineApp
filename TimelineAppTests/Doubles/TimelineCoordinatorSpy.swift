//
// TimelineCoordinatorSpy.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

@testable import TimelineApp

@MainActor
final class TimelineCoordinatorSpy: TimelineCoordinatorProtocol {
    private(set) var editorModes: [PostEditorMode] = []
    private(set) var loginCount = 0

    func showPostEditor(mode: PostEditorMode) {
        editorModes.append(mode)
    }

    func showLogin() {
        loginCount += 1
    }
}
