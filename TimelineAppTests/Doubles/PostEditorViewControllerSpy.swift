//
// PostEditorViewControllerSpy.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

@testable import TimelineApp

@MainActor
final class PostEditorViewControllerSpy: PostEditorViewControllerProtocol {
    private(set) var submitViewData: [PostEditorSubmitViewData] = []

    func displaySubmit(_ viewData: PostEditorSubmitViewData) {
        submitViewData.append(viewData)
    }
}
