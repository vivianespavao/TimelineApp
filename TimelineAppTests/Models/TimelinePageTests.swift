//
// TimelinePageTests.swift
//
// Created by Viviane Sevilha Pavão on 08/12/2026.
//

import XCTest
@testable import TimelineApp

final class TimelinePageTests: XCTestCase {
    func test_nextSkip_isSkipPlusReceivedPosts() {
        let page = Fixtures.page([Fixtures.post(id: 21), Fixtures.post(id: 22)], total: 251, skip: 20)

        XCTAssertEqual(page.nextSkip, 22)
    }

    func test_hasMore_whenNextSkipIsBelowTotal_isTrue() {
        let page = Fixtures.page([Fixtures.post(id: 1)], total: 251, skip: 0)

        XCTAssertTrue(page.hasMore)
    }

    func test_hasMore_onLastPage_isFalse() {
        let page = Fixtures.page([Fixtures.post(id: 250), Fixtures.post(id: 251)], total: 251, skip: 249)

        XCTAssertFalse(page.hasMore)
    }

    func test_hasMore_withEmptyPage_isFalse() {
        XCTAssertFalse(Fixtures.page([], total: 0).hasMore)
    }
}
