//
// PostEditorViewController.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import UIKit

final class PostEditorViewController: UIViewController {
    private let viewModel: PostEditorViewModelProtocol
    private let contentView = PostEditorView()
    private let activityIndicator = UIActivityIndicatorView(style: .medium)
    private var submitItem: UIBarButtonItem?

    init(viewModel: PostEditorViewModelProtocol) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
        viewModel.view = self
    }

    required init?(coder: NSCoder) {
        nil
    }

    override func loadView() {
        view = contentView
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.largeTitleDisplayMode = .never
        isModalInPresentation = true
        contentView.titleField.delegate = self
        contentView.bodyTextView.delegate = self
        contentView.onContentChanged = { [weak self] in self?.updateSubmitAvailability() }
        setup(with: viewModel.viewData)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if contentView.titleField.text?.isEmpty ?? true {
            contentView.titleField.becomeFirstResponder()
        }
    }

    private func setup(with viewData: PostEditorViewData) {
        title = viewData.screenTitle
        contentView.setup(with: viewData)

        let submitItem = UIBarButtonItem(
            title: viewData.submitButtonTitle,
            primaryAction: UIAction { [weak self] _ in self?.submit() }
        )
        submitItem.style = .done
        self.submitItem = submitItem
        navigationItem.rightBarButtonItem = submitItem
        updateSubmitAvailability()
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: viewData.cancelButtonTitle,
            primaryAction: UIAction { [weak self] _ in self?.viewModel.cancel() }
        )
    }

    private func setSubmitting(_ isSubmitting: Bool) {
        contentView.setEditingEnabled(!isSubmitting)
        navigationItem.leftBarButtonItem?.isEnabled = !isSubmitting
        if isSubmitting {
            activityIndicator.startAnimating()
            navigationItem.rightBarButtonItem = UIBarButtonItem(customView: activityIndicator)
        } else {
            activityIndicator.stopAnimating()
            navigationItem.rightBarButtonItem = submitItem
        }
    }

    private func updateSubmitAvailability() {
        submitItem?.isEnabled = contentView.hasContent
    }

    private func submit() {
        view.endEditing(true)
        let title = contentView.titleField.text ?? ""
        let body = contentView.bodyTextView.text ?? ""
        Task { await viewModel.submit(title: title, body: body) }
    }
}

extension PostEditorViewController: PostEditorViewControllerProtocol {
    func displaySubmit(_ viewData: PostEditorSubmitViewData) {
        switch viewData {
        case .submitting:
            setSubmitting(true)
        case .success(let banner):
            view.window?.showBanner(banner)
        case .failure(let banner):
            setSubmitting(false)
            view.window?.showBanner(banner)
        }
    }
}

extension PostEditorViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        contentView.bodyTextView.becomeFirstResponder()
        return true
    }
}

extension PostEditorViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        contentView.bodyTextDidChange()
    }
}
