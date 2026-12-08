//
// LoginCoordinatorSpy.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

@testable import TimelineApp

@MainActor
final class LoginCoordinatorSpy: LoginCoordinatorProtocol {
    private(set) var shownTimelineUsers: [AuthenticatedUser?] = []

    func showTimeline(for user: AuthenticatedUser?) {
        shownTimelineUsers.append(user)
    }
}
