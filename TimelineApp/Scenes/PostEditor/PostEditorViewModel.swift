//
// PostEditorViewModel.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import Foundation

@MainActor
protocol PostEditorViewControllerProtocol: AnyObject {
    func displaySubmit(_ viewData: PostEditorSubmitViewData)
}

@MainActor
protocol PostEditorViewModelProtocol: AnyObject {
    var view: PostEditorViewControllerProtocol? { get set }
    var viewData: PostEditorViewData { get }
    func submit(title: String, body: String) async
    func cancel()
}

@MainActor
final class PostEditorViewModel: PostEditorViewModelProtocol {
    weak var view: PostEditorViewControllerProtocol?
    weak var coordinator: PostEditorCoordinatorProtocol?
    let mode: PostEditorMode
    private(set) var savedPost: Post?
    private var isSubmitting = false

    private let worker: PostsWorkerProtocol
    private let sessionStore: SessionStoreProtocol

    init(mode: PostEditorMode, worker: PostsWorkerProtocol, sessionStore: SessionStoreProtocol) {
        self.mode = mode
        self.worker = worker
        self.sessionStore = sessionStore
    }

    var viewData: PostEditorViewData {
        let isEditing: Bool
        let initialTitle: String
        let initialBody: String
        switch mode {
        case .create:
            isEditing = false
            initialTitle = ""
            initialBody = ""
        case .edit(let post):
            isEditing = true
            initialTitle = post.title
            initialBody = post.body
        }

        return PostEditorViewData(
            screenTitle: isEditing ? "postEditor.title.edit".localized() : "postEditor.title.create".localized(),
            submitButtonTitle: isEditing ? "postEditor.button.save".localized() : "postEditor.button.publish".localized(),
            cancelButtonTitle: "common.cancel".localized(),
            titlePlaceholder: "postEditor.placeholder.title".localized(),
            bodyPlaceholder: "postEditor.placeholder.body".localized(),
            initialTitle: initialTitle,
            initialBody: initialBody
        )
    }

    func submit(title: String, body: String) async {
        guard !isSubmitting else { return }
        isSubmitting = true
        defer { isSubmitting = false }
        view?.displaySubmit(.submitting)

        let draft = PostDraft(title: title, body: body)
        do {
            let userID = try await authorizedUserID()
            let post: Post
            switch mode {
            case .create:
                post = try await create(draft, userID: userID)
            case .edit(let original):
                post = try await update(original, with: draft)
            }
            savedPost = post
            view?.displaySubmit(.success(successBanner))
            coordinator?.postEditorDidSave(post, mode: mode)
        } catch {
            let banner = BannerContent(style: .error, title: "common.error".localized(), message: ErrorMessageFormatter.message(for: error))
            view?.displaySubmit(.failure(banner))
        }
    }

    func cancel() {
        coordinator?.postEditorDidCancel()
    }

    private var successBanner: BannerContent {
        let message = mode == .create ? "postEditor.success.create".localized() : "postEditor.success.edit".localized()
        return BannerContent(style: .success, title: "common.success".localized(), message: message)
    }

    private func authorizedUserID() async throws -> Int? {
        switch mode {
        case .create:
            return await sessionStore.currentUser()?.id
        case .edit(let post):
            try await sessionStore.ensureOwnership(of: post)
            return post.userId
        }
    }

    private func create(_ draft: PostDraft, userID: Int?) async throws -> Post {
        var post = try await worker.createPost(draft, userId: userID)
        post.origin = .local(UUID())
        return post
    }

    private func update(_ post: Post, with draft: PostDraft) async throws -> Post {
        var updated = post
        if post.isLocal {
            updated.title = draft.title
            updated.body = draft.body
        } else {
            let response = try await worker.updatePost(id: post.id, with: draft)
            updated.title = response.title
            updated.body = response.body
        }
        return updated
    }
}
