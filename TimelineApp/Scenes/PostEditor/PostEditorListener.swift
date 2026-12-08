//
// PostEditorListener.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

@MainActor
protocol PostEditorListener: AnyObject {
    func postEditorDidCreate(_ post: Post)
    func postEditorDidUpdate(_ post: Post)
}
