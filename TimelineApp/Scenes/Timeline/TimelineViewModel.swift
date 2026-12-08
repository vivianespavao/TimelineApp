//
// TimelineViewModel.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

@MainActor
protocol TimelineViewControllerProtocol: AnyObject {
    func displayContent(_ content: TimelineContentViewData)
    func displayPaging(isLoading: Bool)
    func displayAlert(_ alert: AlertContent)
    func displayBanner(_ banner: BannerContent)
}

@MainActor
protocol TimelineViewModelProtocol: AnyObject {
    var view: TimelineViewControllerProtocol? { get set }
    var viewData: TimelineViewData { get }
    func loadPosts(isRefresh: Bool) async
    func loadNextPage(displayedIndex: Int) async
    func toggleLike(_ identifier: Post.Identifier) async
    func deletePost(_ identifier: Post.Identifier) async
    func compose()
    func edit(_ identifier: Post.Identifier)
    func logout() async
}

@MainActor
final class TimelineViewModel: TimelineViewModelProtocol {
    enum FailedAction {
        case refresh
        case nextPage
        case like
        case delete
    }

    static let pageSize = 20

    weak var view: TimelineViewControllerProtocol?
    weak var coordinator: TimelineCoordinatorProtocol?
    let currentUser: AuthenticatedUser?
    private(set) var posts: [Post] = []

    private var authors: [Int: Author] = [:]
    private var likedPosts: Set<Post.Identifier> = []
    private var pendingLikes: Set<Post.Identifier> = []
    private var nextSkip = 0
    private var hasMore = false
    private var isLoadingPage = false

    private let postsWorker: PostsWorkerProtocol
    private let usersWorker: UsersWorkerProtocol
    private let sessionStore: SessionStoreProtocol

    init(
        currentUser: AuthenticatedUser?,
        postsWorker: PostsWorkerProtocol,
        usersWorker: UsersWorkerProtocol,
        sessionStore: SessionStoreProtocol
    ) {
        self.currentUser = currentUser
        self.postsWorker = postsWorker
        self.usersWorker = usersWorker
        self.sessionStore = sessionStore
    }

    var viewData: TimelineViewData {
        TimelineViewData(
            title: "timeline.title".localized(),
            logoutButtonTitle: "timeline.logout".localized(),
            editActionTitle: "timeline.action.edit".localized(),
            deleteActionTitle: "timeline.action.delete".localized(),
            cancelActionTitle: "common.cancel".localized(),
            deleteConfirmation: AlertContent(
                title: "timeline.deleteConfirmation.title".localized(),
                message: "timeline.deleteConfirmation.message".localized()
            )
        )
    }

    func loadPosts(isRefresh: Bool) async {
        if !isRefresh {
            view?.displayContent(.loading)
        }

        let usersWorker = usersWorker
        let needsAuthors = authors.isEmpty
        async let fetchedAuthors = needsAuthors ? try? usersWorker.fetchAuthors() : nil

        do {
            let page = try await postsWorker.fetchPosts(limit: Self.pageSize, skip: 0)
            if let fetchedAuthors = await fetchedAuthors {
                authors = fetchedAuthors
            }
            posts = posts.filter(\.isLocal) + page.posts
            updatePagination(with: page)
            displayPosts()
        } catch {
            if posts.isEmpty {
                view?.displayContent(.failure(TimelineMessageViewData(
                    message: ErrorMessageFormatter.message(for: error),
                    systemImageName: "wifi.exclamationmark",
                    buttonTitle: Self.retryButtonTitle
                )))
            } else {
                displayFailure(.refresh, error: error)
            }
        }
    }

    func loadNextPage(displayedIndex: Int) async {
        guard hasMore, !isLoadingPage, !posts.isEmpty, displayedIndex >= posts.count - 4 else { return }
        isLoadingPage = true
        view?.displayPaging(isLoading: true)
        defer {
            isLoadingPage = false
            view?.displayPaging(isLoading: false)
        }

        do {
            let page = try await postsWorker.fetchPosts(limit: Self.pageSize, skip: nextSkip)
            let knownIdentifiers = Set(posts.map(\.identifier))
            posts += page.posts.filter { !knownIdentifiers.contains($0.identifier) }
            updatePagination(with: page)
            displayPosts()
        } catch {
            displayFailure(.nextPage, error: error)
        }
    }

    func toggleLike(_ identifier: Post.Identifier) async {
        guard let post = post(for: identifier), !pendingLikes.contains(identifier) else { return }
        pendingLikes.insert(identifier)
        defer { pendingLikes.remove(identifier) }

        let liked = !likedPosts.contains(identifier)
        var reactions = post.reactions
        reactions.likes = liked ? reactions.likes + 1 : max(reactions.likes - 1, 0)

        do {
            try await sessionStore.ensureAuthenticated()
            var updated = post
            updated.reactions = post.isLocal
                ? reactions
                : try await postsWorker.updateReactions(reactions, forPostWithID: post.id)
            if liked {
                likedPosts.insert(identifier)
            } else {
                likedPosts.remove(identifier)
            }
            replace(updated)
        } catch {
            displayFailure(.like, error: error)
        }
    }

    func deletePost(_ identifier: Post.Identifier) async {
        guard let post = post(for: identifier) else { return }
        do {
            try await sessionStore.ensureOwnership(of: post)
            if !post.isLocal {
                guard try await postsWorker.deletePost(id: post.id) else { throw PostActionError.notDeleted }
            }
            posts.removeAll { $0.identifier == post.identifier }
            likedPosts.remove(post.identifier)
            displayPosts()
            view?.displayAlert(AlertContent(
                title: "timeline.deleted.title".localized(),
                message: "timeline.deleted.message".localized()
            ))
        } catch {
            displayFailure(.delete, error: error)
        }
    }

    func compose() {
        coordinator?.showPostEditor(mode: .create)
    }

    func edit(_ identifier: Post.Identifier) {
        guard let post = post(for: identifier) else { return }
        coordinator?.showPostEditor(mode: .edit(post))
    }

    func logout() async {
        await sessionStore.end()
        coordinator?.showLogin()
    }

    private func updatePagination(with page: TimelinePage) {
        nextSkip = page.nextSkip
        hasMore = page.hasMore
    }

    private func post(for identifier: Post.Identifier) -> Post? {
        posts.first { $0.identifier == identifier }
    }

    private func replace(_ post: Post) {
        guard let index = posts.firstIndex(where: { $0.identifier == post.identifier }) else { return }
        posts[index] = post
        displayPosts()
    }
}

extension TimelineViewModel: PostEditorListener {
    func postEditorDidCreate(_ post: Post) {
        posts.insert(post, at: 0)
        displayPosts()
    }

    func postEditorDidUpdate(_ post: Post) {
        replace(post)
    }
}

// MARK: - Presentation

private extension TimelineViewModel {
    static let retryButtonTitle = "common.retry".localized()

    func displayPosts() {
        guard !posts.isEmpty else {
            view?.displayContent(.empty(TimelineMessageViewData(
                message: "timeline.empty".localized(),
                systemImageName: "tray",
                buttonTitle: Self.retryButtonTitle
            )))
            return
        }
        view?.displayContent(.list(posts.map(makePostViewData)))
    }

    func displayFailure(_ action: FailedAction, error: Error) {
        let title = failureTitle(for: action)
        let message = ErrorMessageFormatter.message(for: error)
        switch action {
        case .like:
            view?.displayBanner(BannerContent(style: .error, title: title, message: message))
        case .refresh, .nextPage, .delete:
            view?.displayAlert(AlertContent(title: title, message: message))
        }
    }

    func failureTitle(for action: FailedAction) -> String {
        switch action {
        case .refresh: return "timeline.error.refresh".localized()
        case .nextPage: return "timeline.error.nextPage".localized()
        case .like: return "timeline.error.like".localized()
        case .delete: return "timeline.error.delete".localized()
        }
    }

    func makePostViewData(for post: Post) -> TimelinePostViewData {
        let owner = currentUser.flatMap { $0.id == post.userId ? $0 : nil }
        let isOwner = owner != nil
        let author = authors[post.userId]

        return TimelinePostViewData(
            identifier: post.identifier,
            authorName: owner?.fullName ?? author?.name ?? "timeline.unknownAuthor".localized(post.userId),
            avatarURL: owner?.avatarURL ?? author?.avatarURL,
            badgeText: isOwner ? "timeline.badge.own".localized() : nil,
            title: post.title,
            body: post.body,
            tagsText: post.tags.isEmpty ? nil : post.tags.map { "#\($0)" }.joined(separator: " "),
            likesText: "\(post.reactions.likes)",
            viewsText: "timeline.views".localized(post.views),
            isLiked: likedPosts.contains(post.identifier),
            canModify: isOwner
        )
    }
}
