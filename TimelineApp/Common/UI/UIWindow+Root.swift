//
// UIWindow+Root.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import UIKit

extension UIWindow {
    func setRoot(_ viewController: UIViewController) {
        rootViewController = viewController
        UIView.transition(with: self, duration: 0.3, options: .transitionCrossDissolve, animations: nil)
    }
}
