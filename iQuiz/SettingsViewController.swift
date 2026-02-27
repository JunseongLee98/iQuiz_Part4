//
//  SettingsViewController.swift
//  iQuiz
//
//  Settings screen with URL field, Check Now button, and refresh interval.
//

import UIKit

final class SettingsViewController: UIViewController {

    private let urlTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Questions JSON URL"
        tf.borderStyle = .roundedRect
        tf.autocapitalizationType = .none
        tf.autocorrectionType = .no
        tf.keyboardType = .URL
        tf.returnKeyType = .done
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()

    private let checkNowButton: UIButton = {
        let b = UIButton(type: .system)
        b.setTitle("Check Now", for: .normal)
        b.translatesAutoresizingMaskIntoConstraints = false
        return b
    }()

    private let refreshIntervalLabel = UILabel()
    private let refreshIntervalStepper: UIStepper = {
        let s = UIStepper()
        s.minimumValue = 0
        s.maximumValue = 60
        s.stepValue = 1
        s.translatesAutoresizingMaskIntoConstraints = false
        return s
    }()

    private var onCheckNow: (() -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Settings"
        navigationItem.largeTitleDisplayMode = .never

        loadSavedSettings()
        setupUI()
    }

    func setOnCheckNow(_ block: @escaping () -> Void) {
        onCheckNow = block
    }

    private func loadSavedSettings() {
        var url = UserDefaults.standard.string(forKey: SettingsKeys.questionsURL)
        if url == nil || url?.isEmpty == true {
            url = SettingsKeys.defaultURL
            UserDefaults.standard.set(url, forKey: SettingsKeys.questionsURL)
        }
        urlTextField.text = url

        let interval = UserDefaults.standard.double(forKey: SettingsKeys.refreshIntervalMinutes)
        refreshIntervalStepper.value = interval > 0 ? interval : 0
        updateIntervalLabel()
    }

    private func saveSettings() {
        UserDefaults.standard.set(urlTextField.text ?? SettingsKeys.defaultURL, forKey: SettingsKeys.questionsURL)
        UserDefaults.standard.set(refreshIntervalStepper.value, forKey: SettingsKeys.refreshIntervalMinutes)
    }

    private func setupUI() {
        let urlLabel = UILabel()
        urlLabel.text = "Questions URL"
        urlLabel.font = .preferredFont(forTextStyle: .headline)
        urlLabel.translatesAutoresizingMaskIntoConstraints = false

        refreshIntervalLabel.font = .preferredFont(forTextStyle: .body)
        refreshIntervalLabel.translatesAutoresizingMaskIntoConstraints = false

        let intervalTitle = UILabel()
        intervalTitle.text = "Auto-refresh interval (minutes)"
        intervalTitle.font = .preferredFont(forTextStyle: .headline)
        intervalTitle.translatesAutoresizingMaskIntoConstraints = false

        checkNowButton.addTarget(self, action: #selector(checkNowTapped), for: .touchUpInside)
        refreshIntervalStepper.addTarget(self, action: #selector(intervalChanged), for: .valueChanged)

        urlTextField.delegate = self

        let stack = UIStackView(arrangedSubviews: [
            urlLabel,
            urlTextField,
            checkNowButton,
            UIView(),
            intervalTitle,
            UIStackView(arrangedSubviews: [refreshIntervalLabel, refreshIntervalStepper]).configure {
                $0.axis = .horizontal
                $0.spacing = 16
                $0.alignment = .center
            }
        ])
        stack.axis = .vertical
        stack.spacing = 12
        stack.alignment = .leading
        stack.translatesAutoresizingMaskIntoConstraints = false

        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)
        view.addSubview(scrollView)

        NSLayoutConstraint.activate([
            urlTextField.widthAnchor.constraint(equalTo: view.safeAreaLayoutGuide.widthAnchor, constant: -48),
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor, constant: -24),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
            stack.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor, constant: -48),
        ])
    }

    @objc private func checkNowTapped() {
        guard NetworkMonitor.shared.checkAndNotifyIfOffline(from: self) else { return }
        saveSettings()
        onCheckNow?()
    }

    @objc private func intervalChanged() {
        saveSettings()
        updateIntervalLabel()
    }

    private func updateIntervalLabel() {
        let v = refreshIntervalStepper.value
        refreshIntervalLabel.text = v == 0 ? "Off" : "\(Int(v)) min"
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        saveSettings()
    }
}

extension SettingsViewController: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        saveSettings()
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
}

extension UIStackView {
    func configure(_ block: (UIStackView) -> Void) -> UIStackView {
        block(self)
        return self
    }
}
