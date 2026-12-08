//
// UIWindow+Banner.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import UIKit

extension UIWindow {
    func showBanner(_ content: BannerContent, duration: TimeInterval = 3) {
        subviews.compactMap { $0 as? BannerView }.forEach { $0.removeFromSuperview() }
        let banner = BannerView()
        banner.setup(with: content)
        banner.show(in: self, duration: duration)
    }
}
