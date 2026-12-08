//
// BannerViewTests.swift
//
// Created by Viviane Sevilha Pavão on 08/12/2026.
//

import UIKit
import XCTest
@testable import TimelineApp

@MainActor
final class BannerViewTests: XCTestCase {
    func test_showBanner_onNarrowScreen_wrapsLongTitleInsteadOfTruncating() throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 568))
        window.makeKeyAndVisible()

        window.showBanner(BannerContent(
            style: .error,
            title: "Não foi possível curtir o post",
            message: "Você precisa entrar com uma conta para fazer isso."
        ))

        let banner = try XCTUnwrap(window.subviews.compactMap { $0 as? BannerView }.first)
        let labels = allLabels(in: banner)
        XCTAssertEqual(labels.count, 2)
        for label in labels {
            let needed = label.sizeThatFits(CGSize(width: label.bounds.width, height: .greatestFiniteMagnitude))
            XCTAssertGreaterThanOrEqual(label.bounds.height, needed.height.rounded(.down), "\(label.text ?? "") is truncated")
        }
    }

    private func allLabels(in view: UIView) -> [UILabel] {
        view.subviews.flatMap { subview in
            (subview as? UILabel).map { [$0] } ?? allLabels(in: subview)
        }
    }
}
