//
// String+Localized.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import Foundation

extension String {
    func localized(_ arguments: CVarArg...) -> String {
        let format = NSLocalizedString(self, comment: "")
        return arguments.isEmpty ? format : String(format: format, arguments: arguments)
    }
}
