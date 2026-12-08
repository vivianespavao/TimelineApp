//
// UIViewController+Alert.swift
//
// Created by Viviane Sevilha Pavão on 18/10/2026.
//

import UIKit

extension UIViewController {
    func showAlert(_ content: AlertContent) {
        let alert = UIAlertController(title: content.title, message: content.message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "common.ok".localized(), style: .default))
        present(alert, animated: true)
    }
}
