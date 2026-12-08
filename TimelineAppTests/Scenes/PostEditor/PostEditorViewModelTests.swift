//
// PostEditorViewModelTests.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import HTTPContractKit
import XCTest
@testable import TimelineApp

@MainActor
final class PostEditorViewModelTests: XCTestCase {
    func test_viewData_inEditMode_prefillsContent() async {
        let (sut, _, _) = await makeSUT(mode: .edit(Fixtures.post()), worker: PostsWorkerSpy())

        let viewData = sut.viewData

        XCTAssertEqual(viewData.screenTitle, "Editar post")
        XCTAssertEqual(viewData.submitButtonTitle, "Salvar")
        XCTAssertEqual(viewData.initialTitle, "Título")
        XCTAssertEqual(viewData.initialBody, "Conteúdo")
    }

    func test_submit_create_sendsDraftDisplaysSuccessAndNotifiesCoordinator() async throws {
        let worker = PostsWorkerSpy()
        let (sut, view, coordinator) = await makeSUT(mode: .create, worker: worker)

        await sut.submit(title: "Olá", body: "Mundo")

        XCTAssertEqual(worker.messages, [.createPost(PostDraft(title: "Olá", body: "Mundo"), userId: 1)])
        let saved = try XCTUnwrap(sut.savedPost)
        XCTAssertEqual(saved.id, 252)
        XCTAssertTrue(saved.isLocal)
        XCTAssertEqual(view.submitViewData, [
            .submitting,
            .success(BannerContent(style: .success, title: "Sucesso", message: "Seu post foi publicado."))
        ])
        XCTAssertEqual(coordinator.savedPosts.map(\.post.identifier), [saved.identifier])
        XCTAssertEqual(coordinator.savedPosts.first?.mode, .create)
    }

    func test_submit_create_withoutSession_sendsPostWithoutUserAndDisplaysServerError() async {
        let worker = PostsWorkerSpy()
        let serverError = NetworkError.clientError(statusCode: 400, data: Data(#"{"message":"User id is required"}"#.utf8))
        worker.createPostResult = .failure(serverError)
        let (sut, view, coordinator) = await makeSUT(mode: .create, worker: worker, sessionStore: SessionStore())

        await sut.submit(title: "Título", body: "Conteúdo")

        XCTAssertEqual(worker.messages, [.createPost(PostDraft(title: "Título", body: "Conteúdo"), userId: nil)])
        XCTAssertEqual(errorMessage(in: view), ErrorMessageFormatter.message(for: serverError))
        XCTAssertNil(sut.savedPost)
        XCTAssertTrue(coordinator.savedPosts.isEmpty)
    }

    func test_submit_create_whenServerFails_displaysErrorBannerAfterSubmitting() async {
        let worker = PostsWorkerSpy()
        worker.createPostResult = .failure(NetworkError.serverError(statusCode: 500, data: Data()))
        let (sut, view, _) = await makeSUT(mode: .create, worker: worker)

        await sut.submit(title: "Título", body: "Conteúdo")

        XCTAssertEqual(view.submitViewData, [
            .submitting,
            .failure(BannerContent(style: .error, title: "Erro", message: "Erro no servidor (HTTP 500) [HTTPContractKit]"))
        ])
        XCTAssertNil(sut.savedPost)
    }

    func test_submit_edit_onPostFromAnotherUser_displaysNotOwner() async {
        let worker = PostsWorkerSpy()
        let (sut, view, _) = await makeSUT(mode: .edit(Fixtures.post(userId: 2)), worker: worker)

        await sut.submit(title: "Novo", body: "Texto")

        XCTAssertTrue(worker.messages.isEmpty)
        XCTAssertEqual(errorMessage(in: view), ErrorMessageFormatter.message(for: PostActionError.notOwner))
    }

    func test_submit_edit_withoutSession_displaysNotAuthenticatedWithoutCallingWorker() async {
        let worker = PostsWorkerSpy()
        let (sut, view, coordinator) = await makeSUT(mode: .edit(Fixtures.post()), worker: worker, sessionStore: SessionStore())

        await sut.submit(title: "Novo", body: "Texto")

        XCTAssertTrue(worker.messages.isEmpty)
        XCTAssertEqual(errorMessage(in: view), "Você precisa entrar com uma conta para fazer isso.")
        XCTAssertTrue(coordinator.savedPosts.isEmpty)
    }

    func test_submit_edit_onRemotePost_sendsUpdateKeepsLocalFieldsAndDisplaysSavedMessage() async throws {
        let worker = PostsWorkerSpy()
        var response = Fixtures.post(likes: 0)
        response.title = "Novo"
        response.body = "Texto"
        worker.updatePostResult = .success(response)
        let original = Fixtures.post(likes: 10)
        let (sut, view, coordinator) = await makeSUT(mode: .edit(original), worker: worker)

        await sut.submit(title: "Novo", body: "Texto")

        XCTAssertEqual(worker.messages, [.updatePost(id: 15, PostDraft(title: "Novo", body: "Texto"))])
        let saved = try XCTUnwrap(sut.savedPost)
        XCTAssertEqual(saved.title, "Novo")
        XCTAssertEqual(saved.reactions.likes, 10)
        XCTAssertEqual(view.submitViewData.last, .success(BannerContent(
            style: .success,
            title: "Sucesso",
            message: "Suas alterações foram salvas."
        )))
        XCTAssertEqual(coordinator.savedPosts.first?.mode, .edit(original))
    }

    func test_submit_edit_onLocalPost_updatesWithoutCallingWorker() async throws {
        let worker = PostsWorkerSpy()
        let local = Fixtures.post(id: 252, origin: .local(UUID()))
        let (sut, _, _) = await makeSUT(mode: .edit(local), worker: worker)

        await sut.submit(title: "Novo", body: "Texto")

        XCTAssertTrue(worker.messages.isEmpty)
        let saved = try XCTUnwrap(sut.savedPost)
        XCTAssertEqual(saved.title, "Novo")
        XCTAssertEqual(saved.identifier, local.identifier)
    }

    func test_cancel_notifiesCoordinator() async {
        let (sut, _, coordinator) = await makeSUT(mode: .create, worker: PostsWorkerSpy())

        sut.cancel()

        XCTAssertEqual(coordinator.cancelCount, 1)
    }

    private func errorMessage(in view: PostEditorViewControllerSpy) -> String? {
        guard case .failure(let banner) = view.submitViewData.last else { return nil }
        return banner.message
    }

    private func makeSUT(
        mode: PostEditorMode,
        worker: PostsWorkerSpy,
        sessionStore: SessionStore? = nil
    ) async -> (PostEditorViewModel, PostEditorViewControllerSpy, PostEditorCoordinatorSpy) {
        let store: SessionStore
        if let sessionStore {
            store = sessionStore
        } else {
            store = await Fixtures.loggedInSessionStore()
        }
        let view = PostEditorViewControllerSpy()
        let coordinator = PostEditorCoordinatorSpy()
        let sut = PostEditorViewModel(mode: mode, worker: worker, sessionStore: store)
        sut.view = view
        sut.coordinator = coordinator
        return (sut, view, coordinator)
    }
}
