//
// LoginViewController.swift
//
// Created by Viviane Sevilha Pavão on 12/10/2026.
//

import UIKit

final class LoginViewController: UIViewController {
    private let viewModel: LoginViewModelProtocol
    private let contentView = LoginView()

    init(viewModel: LoginViewModelProtocol) {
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
        contentView.setup(with: viewModel.viewData)
        setupActions()
    }

    private func setupActions() {
        contentView.usernameField.delegate = self
        contentView.passwordField.delegate = self
        contentView.loginButton.addAction(UIAction { [weak self] _ in self?.login() }, for: .touchUpInside)
        contentView.demoButton.addAction(UIAction { [weak self] _ in self?.viewModel.fillDemoCredentials() }, for: .touchUpInside)
        contentView.anonymousButton.addAction(UIAction { [weak self] _ in self?.loginAnonymously() }, for: .touchUpInside)
        view.addGestureRecognizer(UITapGestureRecognizer(target: view, action: #selector(UIView.endEditing(_:))))
    }

    private func loginAnonymously() {
        view.endEditing(true)
        Task { await viewModel.loginAnonymously() }
    }

    private func login() {
        view.endEditing(true)
        let username = contentView.usernameField.text ?? ""
        let password = contentView.passwordField.text ?? ""
        Task { await viewModel.login(username: username, password: password) }
    }
}

extension LoginViewController: LoginViewControllerProtocol {
    func displayCredentials(_ viewData: LoginCredentialsViewData) {
        contentView.usernameField.text = viewData.username
        contentView.passwordField.text = viewData.password
    }

    func displayState(_ state: LoginStateViewData) {
        switch state {
        case .loading(let buttonTitle):
            contentView.setLoading(true, title: buttonTitle)
        case let .failure(banner, buttonTitle):
            contentView.setLoading(false, title: buttonTitle)
            view.window?.showBanner(banner)
        }
    }
}

extension LoginViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === contentView.usernameField {
            contentView.passwordField.becomeFirstResponder()
        } else {
            login()
        }
        return true
    }
}
