//
// TimelineViewModelTests.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

import XCTest
@testable import TimelineApp

@MainActor
final class TimelineViewModelTests: XCTestCase {
    func test_loadPosts_displaysLoadingThenFormattedPosts() async {
        let worker = PostsWorkerSpy()
        let own = Fixtures.post(id: 1, userId: 1, likes: 10)
        let other = Fixtures.post(id: 2, userId: 2, likes: 3)
        worker.fetchPostsResults = [.success(Fixtures.page([own, other]))]
        let (sut, view, _) = await makeSUT(worker: worker)

        await sut.loadPosts(isRefresh: false)

        XCTAssertEqual(view.contents.first, .loading)
        XCTAssertEqual(worker.messages, [.fetchPosts(limit: 20, skip: 0)])
        let items = view.lastItems
        XCTAssertEqual(items.count, 2)
        XCTAssertEqual(items[0].authorName, "Emily Johnson")
        XCTAssertEqual(items[0].badgeText, "Seu post")
        XCTAssertTrue(items[0].canModify)
        XCTAssertEqual(items[0].tagsText, "#swift")
        XCTAssertEqual(items[0].viewsText, "100 visualizações")
        XCTAssertEqual(items[1].authorName, "Michael Williams")
        XCTAssertNil(items[1].badgeText)
        XCTAssertFalse(items[1].canModify)
        XCTAssertEqual(items[1].likesText, "3")
    }

    func test_loadPosts_anonymous_showsAuthorsAndNoOwnership() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post(id: 1, userId: 2)]))]
        let (sut, view, _) = await makeSUT(worker: worker, currentUser: nil)

        await sut.loadPosts(isRefresh: false)

        XCTAssertEqual(view.lastItems.first?.authorName, "Michael Williams")
        XCTAssertNil(view.lastItems.first?.badgeText)
        XCTAssertEqual(view.lastItems.first?.canModify, false)
    }

    func test_loadPosts_withNoPosts_displaysEmptyState() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([]))]
        let (sut, view, _) = await makeSUT(worker: worker)

        await sut.loadPosts(isRefresh: false)

        XCTAssertEqual(view.contents.last, .empty(.init(
            message: "Nenhum post por aqui ainda.",
            systemImageName: "tray",
            buttonTitle: "Tentar novamente"
        )))
    }

    func test_loadPosts_onFailureWithoutContent_displaysFailureMessage() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.failure(PostActionError.notAuthenticated)]
        let (sut, view, _) = await makeSUT(worker: worker)

        await sut.loadPosts(isRefresh: false)

        XCTAssertEqual(view.contents.last, .failure(.init(
            message: "Você precisa entrar com uma conta para fazer isso.",
            systemImageName: "wifi.exclamationmark",
            buttonTitle: "Tentar novamente"
        )))
        XCTAssertTrue(view.alerts.isEmpty)
    }

    func test_refresh_onFailureWithContent_displaysAlertAndKeepsPosts() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post()])), .failure(PostActionError.notAuthenticated)]
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        await sut.loadPosts(isRefresh: true)

        XCTAssertEqual(view.loadingCount, 1)
        XCTAssertEqual(view.alerts.map(\.title), ["Não foi possível atualizar a timeline"])
        XCTAssertEqual(sut.posts.count, 1)
    }

    func test_loadNextPage_nearTheEnd_appendsNextPage() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [
            .success(Fixtures.page([Fixtures.post(id: 1)], total: 2)),
            .success(Fixtures.page([Fixtures.post(id: 2)], total: 2, skip: 1))
        ]
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        await sut.loadNextPage(displayedIndex: 0)

        XCTAssertEqual(sut.posts.map(\.id), [1, 2])
        XCTAssertEqual(worker.messages.last, .fetchPosts(limit: 20, skip: 1))
        XCTAssertEqual(view.pagingStates, [true, false])
    }

    func test_toggleLike_onRemotePost_sendsIncrementedLikes() async throws {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post(likes: 10)]))]
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)
        let identifier = try XCTUnwrap(sut.posts.first?.identifier)

        await sut.toggleLike(identifier)

        XCTAssertEqual(worker.messages.last, .updateReactions(Reactions(likes: 11, dislikes: 1), id: 15))
        XCTAssertEqual(view.lastItems.first?.likesText, "11")
        XCTAssertEqual(view.lastItems.first?.isLiked, true)
    }

    func test_loadPosts_whenAuthorsFail_stillDisplaysPostsWithFallbackName() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post(id: 1, userId: 2)]))]
        let usersWorker = UsersWorkerStub(result: .failure(PostActionError.notDeleted))
        let (sut, view, _) = await makeSUT(worker: worker, usersWorker: usersWorker)

        await sut.loadPosts(isRefresh: false)

        XCTAssertEqual(view.lastItems.map(\.authorName), ["Usuário #2"])
        XCTAssertTrue(view.alerts.isEmpty)
    }

    func test_refresh_onSuccess_keepsLocalPostsOnTop() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [
            .success(Fixtures.page([Fixtures.post(id: 1)])),
            .success(Fixtures.page([Fixtures.post(id: 1), Fixtures.post(id: 2)]))
        ]
        let (sut, _, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)
        sut.postEditorDidCreate(Fixtures.post(id: 252, origin: .local(UUID())))

        await sut.loadPosts(isRefresh: true)

        XCTAssertEqual(sut.posts.map(\.id), [252, 1, 2])
    }

    func test_loadNextPage_whenThereAreNoMorePages_doesNotFetch() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post(id: 1)], total: 1))]
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        await sut.loadNextPage(displayedIndex: 0)

        XCTAssertEqual(worker.messages, [.fetchPosts(limit: 20, skip: 0)])
        XCTAssertTrue(view.pagingStates.isEmpty)
    }

    func test_loadNextPage_farFromTheEnd_doesNotFetch() async {
        let worker = PostsWorkerSpy()
        let posts = (1...10).map { Fixtures.post(id: $0) }
        worker.fetchPostsResults = [.success(Fixtures.page(posts, total: 50))]
        let (sut, _, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        await sut.loadNextPage(displayedIndex: 5)

        XCTAssertEqual(worker.messages, [.fetchPosts(limit: 20, skip: 0)])
    }

    func test_loadNextPage_ignoresPostsAlreadyDisplayed() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [
            .success(Fixtures.page([Fixtures.post(id: 1)], total: 3)),
            .success(Fixtures.page([Fixtures.post(id: 1), Fixtures.post(id: 2)], total: 3, skip: 1))
        ]
        let (sut, _, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        await sut.loadNextPage(displayedIndex: 0)

        XCTAssertEqual(sut.posts.map(\.id), [1, 2])
    }

    func test_loadNextPage_onFailure_displaysAlertAndKeepsPosts() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [
            .success(Fixtures.page([Fixtures.post(id: 1)], total: 2)),
            .failure(PostActionError.notAuthenticated)
        ]
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        await sut.loadNextPage(displayedIndex: 0)

        XCTAssertEqual(view.alerts.map(\.title), ["Não foi possível carregar mais posts"])
        XCTAssertEqual(view.pagingStates, [true, false])
        XCTAssertEqual(sut.posts.map(\.id), [1])
    }

    func test_toggleLike_twice_unlikesAndSendsDecrementedLikes() async throws {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post(likes: 10)]))]
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)
        let identifier = try XCTUnwrap(sut.posts.first?.identifier)

        await sut.toggleLike(identifier)
        await sut.toggleLike(identifier)

        XCTAssertEqual(worker.messages.last, .updateReactions(Reactions(likes: 10, dislikes: 1), id: 15))
        XCTAssertEqual(view.lastItems.first?.likesText, "10")
        XCTAssertEqual(view.lastItems.first?.isLiked, false)
    }

    func test_toggleLike_onFailure_displaysErrorBannerWithActionTitle() async throws {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post()]))]
        worker.updateReactionsError = PostActionError.notAuthenticated
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        await sut.toggleLike(try XCTUnwrap(sut.posts.first?.identifier))

        XCTAssertEqual(view.banners.first?.title, "Não foi possível curtir o post")
        XCTAssertEqual(view.banners.first?.style, .error)
        XCTAssertTrue(view.alerts.isEmpty)
    }

    func test_toggleLike_withoutSession_doesNotCallWorkerAndDisplaysNotAuthenticatedBanner() async throws {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post(likes: 10)]))]
        let (sut, view, _) = await makeSUT(worker: worker, currentUser: nil, sessionStore: SessionStore())
        await sut.loadPosts(isRefresh: false)

        await sut.toggleLike(try XCTUnwrap(sut.posts.first?.identifier))

        XCTAssertFalse(worker.messages.contains { if case .updateReactions = $0 { true } else { false } })
        XCTAssertEqual(sut.posts.first?.reactions.likes, 10)
        XCTAssertEqual(view.banners.first?.title, "Não foi possível curtir o post")
        XCTAssertEqual(view.banners.first?.message, "Você precisa entrar com uma conta para fazer isso.")
    }

    func test_toggleLike_onLocalPostWithoutSession_doesNotLike() async {
        let worker = PostsWorkerSpy()
        let (sut, view, _) = await makeSUT(worker: worker, currentUser: nil, sessionStore: SessionStore())
        let local = Fixtures.post(likes: 0, origin: .local(UUID()))
        sut.postEditorDidCreate(local)

        await sut.toggleLike(local.identifier)

        XCTAssertEqual(sut.posts.first?.reactions.likes, 0)
        XCTAssertEqual(view.banners.count, 1)
    }

    func test_toggleLike_onLocalPost_doesNotCallWorker() async {
        let worker = PostsWorkerSpy()
        let (sut, _, _) = await makeSUT(worker: worker)
        let local = Fixtures.post(likes: 0, origin: .local(UUID()))
        sut.postEditorDidCreate(local)

        await sut.toggleLike(local.identifier)

        XCTAssertTrue(worker.messages.isEmpty)
        XCTAssertEqual(sut.posts.first?.reactions.likes, 1)
    }

    func test_deletePost_onOwnRemotePost_deletesAndDisplaysSuccess() async throws {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post(id: 1), Fixtures.post(id: 2)]))]
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        await sut.deletePost(try XCTUnwrap(sut.posts.first?.identifier))

        XCTAssertEqual(worker.messages.last, .deletePost(id: 1))
        XCTAssertEqual(sut.posts.map(\.id), [2])
        XCTAssertEqual(view.alerts.count, 1)
    }

    func test_deletePost_fromAnotherUser_displaysFailureWithoutCallingWorker() async throws {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post(userId: 2)]))]
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        await sut.deletePost(try XCTUnwrap(sut.posts.first?.identifier))

        XCTAssertEqual(worker.messages, [.fetchPosts(limit: 20, skip: 0)])
        XCTAssertEqual(view.alerts.first?.message, ErrorMessageFormatter.message(for: PostActionError.notOwner))
    }

    func test_deletePost_whenServerDoesNotConfirm_displaysFailure() async throws {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post()]))]
        worker.deletePostResult = .success(false)
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        await sut.deletePost(try XCTUnwrap(sut.posts.first?.identifier))

        XCTAssertEqual(view.alerts.first?.message, ErrorMessageFormatter.message(for: PostActionError.notDeleted))
        XCTAssertEqual(sut.posts.count, 1)
    }

    func test_deletePost_onLocalPost_removesWithoutCallingWorker() async {
        let worker = PostsWorkerSpy()
        let (sut, view, _) = await makeSUT(worker: worker)
        let local = Fixtures.post(id: 252, origin: .local(UUID()))
        sut.postEditorDidCreate(local)

        await sut.deletePost(local.identifier)

        XCTAssertTrue(worker.messages.isEmpty)
        XCTAssertTrue(sut.posts.isEmpty)
        XCTAssertEqual(view.alerts.count, 1)
    }

    func test_deletePost_withoutSession_displaysNotAuthenticatedWithoutCallingWorker() async throws {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post()]))]
        let (sut, view, _) = await makeSUT(worker: worker, currentUser: nil, sessionStore: SessionStore())
        await sut.loadPosts(isRefresh: false)

        await sut.deletePost(try XCTUnwrap(sut.posts.first?.identifier))

        XCTAssertEqual(worker.messages, [.fetchPosts(limit: 20, skip: 0)])
        XCTAssertEqual(view.alerts.first?.title, "Não foi possível apagar o post")
        XCTAssertEqual(view.alerts.first?.message, "Você precisa entrar com uma conta para fazer isso.")
        XCTAssertEqual(sut.posts.count, 1)
    }

    func test_postEditorDidUpdate_replacesThePostInPlace() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post(id: 1), Fixtures.post(id: 2)]))]
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)
        var edited = Fixtures.post(id: 2)
        edited.title = "Editado"

        sut.postEditorDidUpdate(edited)

        XCTAssertEqual(sut.posts.map(\.id), [1, 2])
        XCTAssertEqual(view.lastItems.map(\.title), ["Título", "Editado"])
    }

    func test_postEditorDidCreate_insertsLocalPostAtTheTopWithBadge() async {
        let worker = PostsWorkerSpy()
        worker.fetchPostsResults = [.success(Fixtures.page([Fixtures.post(id: 1)]))]
        let (sut, view, _) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        sut.postEditorDidCreate(Fixtures.post(id: 252, origin: .local(UUID())))

        XCTAssertEqual(sut.posts.map(\.id), [252, 1])
        XCTAssertEqual(view.lastItems.first?.badgeText, "Seu post")
    }

    func test_compose_asksCoordinatorForCreateEditor() async {
        let (sut, _, coordinator) = await makeSUT(worker: PostsWorkerSpy())

        sut.compose()

        XCTAssertEqual(coordinator.editorModes, [.create])
    }

    func test_edit_asksCoordinatorForEditorWithThePost() async throws {
        let worker = PostsWorkerSpy()
        let post = Fixtures.post()
        worker.fetchPostsResults = [.success(Fixtures.page([post]))]
        let (sut, _, coordinator) = await makeSUT(worker: worker)
        await sut.loadPosts(isRefresh: false)

        sut.edit(post.identifier)

        XCTAssertEqual(coordinator.editorModes, [.edit(post)])
    }

    func test_logout_endsSessionAndShowsLogin() async {
        let sessionStore = await Fixtures.loggedInSessionStore()
        let (sut, _, coordinator) = await makeSUT(worker: PostsWorkerSpy(), sessionStore: sessionStore)

        await sut.logout()

        let token = await sessionStore.accessToken()
        XCTAssertNil(token)
        XCTAssertEqual(coordinator.loginCount, 1)
    }

    private func makeSUT(
        worker: PostsWorkerSpy,
        currentUser: AuthenticatedUser? = Fixtures.currentUser,
        sessionStore: SessionStore? = nil,
        usersWorker: UsersWorkerStub = UsersWorkerStub()
    ) async -> (TimelineViewModel, TimelineViewControllerSpy, TimelineCoordinatorSpy) {
        let store: SessionStore
        if let sessionStore {
            store = sessionStore
        } else {
            store = await Fixtures.loggedInSessionStore()
        }
        let view = TimelineViewControllerSpy()
        let coordinator = TimelineCoordinatorSpy()
        let sut = TimelineViewModel(
            currentUser: currentUser,
            postsWorker: worker,
            usersWorker: usersWorker,
            sessionStore: store
        )
        sut.view = view
        sut.coordinator = coordinator
        return (sut, view, coordinator)
    }
}
