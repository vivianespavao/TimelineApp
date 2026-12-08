//
// TimelineViewControllerSpy.swift
//
// Created by Viviane Sevilha Pavão on 23/10/2026.
//

@testable import TimelineApp

@MainActor
final class TimelineViewControllerSpy: TimelineViewControllerProtocol {
    private(set) var contents: [TimelineContentViewData] = []
    private(set) var pagingStates: [Bool] = []
    private(set) var alerts: [AlertContent] = []
    private(set) var banners: [BannerContent] = []

    var loadingCount: Int {
        contents.filter { $0 == .loading }.count
    }

    var lastItems: [TimelinePostViewData] {
        guard case .list(let items) = contents.last else { return [] }
        return items
    }

    func displayContent(_ content: TimelineContentViewData) {
        contents.append(content)
    }

    func displayPaging(isLoading: Bool) {
        pagingStates.append(isLoading)
    }

    func displayAlert(_ alert: AlertContent) {
        alerts.append(alert)
    }

    func displayBanner(_ banner: BannerContent) {
        banners.append(banner)
    }
}
