//
// TimelineViewData.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import Foundation

struct TimelineViewData: Equatable {
    let title: String
    let logoutButtonTitle: String
    let editActionTitle: String
    let deleteActionTitle: String
    let cancelActionTitle: String
    let deleteConfirmation: AlertContent
}

struct TimelinePostViewData: Equatable {
    let identifier: Post.Identifier
    let authorName: String
    let avatarURL: URL?
    let badgeText: String?
    let title: String
    let body: String
    let tagsText: String?
    let likesText: String
    let viewsText: String
    let isLiked: Bool
    let canModify: Bool
}

struct TimelineMessageViewData: Equatable {
    let message: String
    let systemImageName: String
    let buttonTitle: String
}

enum TimelineContentViewData: Equatable {
    case loading
    case list([TimelinePostViewData])
    case empty(TimelineMessageViewData)
    case failure(TimelineMessageViewData)
}
