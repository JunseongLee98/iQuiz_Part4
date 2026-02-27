//
//  QuizListViewController.swift
//  iQuiz
//
//  Displays a TableView of quiz topics with icon, title, and short description.
//  Supports pull-to-refresh, timed refresh, and network-fetched data.
//

import UIKit

final class QuizListViewController: UITableViewController {

    private let cellReuseId = "QuizCell"
    private var quizzes: [Quiz] = []
    private var refreshTimer: Timer?
    private var loadingIndicator: UIActivityIndicatorView?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "iQuiz"
        setupToolbar()
        setupPullToRefresh()
        startRefreshTimerIfNeeded()
        fetchQuizzes()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        startRefreshTimerIfNeeded()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    private func setupToolbar() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Settings",
            style: .plain,
            target: self,
            action: #selector(showSettings)
        )
    }

    private func setupPullToRefresh() {
        let refresh = UIRefreshControl()
        refresh.addTarget(self, action: #selector(pullToRefreshTriggered), for: .valueChanged)
        tableView.refreshControl = refresh
    }

    private func startRefreshTimerIfNeeded() {
        refreshTimer?.invalidate()
        let intervalMinutes = UserDefaults.standard.double(forKey: SettingsKeys.refreshIntervalMinutes)
        guard intervalMinutes > 0 else { return }
        let intervalSeconds = intervalMinutes * 60
        refreshTimer = Timer.scheduledTimer(withTimeInterval: intervalSeconds, repeats: true) { [weak self] _ in
            self?.fetchQuizzes(silent: true)
        }
    }

    @objc private func showSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }

    @objc private func pullToRefreshTriggered() {
        fetchQuizzes(silent: false)
    }

    func fetchQuizzes(silent: Bool = false) {
        let rawURL = UserDefaults.standard.string(forKey: SettingsKeys.questionsURL) ?? ""
        let url = rawURL.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? SettingsKeys.defaultURL
            : rawURL.trimmingCharacters(in: .whitespacesAndNewlines)

        if NetworkMonitor.shared.isConnected {
            QuizRepository.fetch(from: url) { [weak self] result in
                self?.tableView.refreshControl?.endRefreshing()
                switch result {
                case .success(let loaded):
                    self?.quizzes = loaded
                    self?.tableView.reloadData()
                case .failure:
                    self?.loadFromLocalStorageAndReload()
                    if !silent, let self = self {
                        NetworkMonitor.showNetworkError(from: self)
                    }
                }
            }
        } else {
            tableView.refreshControl?.endRefreshing()
            loadFromLocalStorageAndReload()
            if !silent && quizzes.isEmpty {
                _ = NetworkMonitor.shared.checkAndNotifyIfOffline(from: self)
            }
        }
    }

    private func loadFromLocalStorageAndReload() {
        let cached = QuizRepository.loadFromLocalStorage()
        if !cached.isEmpty {
            quizzes = cached
            QuizRepository.quizzes = cached
            tableView.reloadData()
        }
    }

    private func showLoadingIndicator(on containerView: UIView) {
        containerView.layoutIfNeeded()
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.center = CGPoint(
            x: max(containerView.bounds.midX, 50),
            y: max(containerView.bounds.midY, 50)
        )
        indicator.autoresizingMask = [.flexibleLeftMargin, .flexibleRightMargin, .flexibleTopMargin, .flexibleBottomMargin]
        indicator.startAnimating()
        containerView.addSubview(indicator)
        loadingIndicator = indicator
    }

    private func hideLoadingIndicator() {
        loadingIndicator?.stopAnimating()
        loadingIndicator?.removeFromSuperview()
        loadingIndicator = nil
    }

    // MARK: - Table view data source

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        quizzes.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellReuseId)
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: cellReuseId)
        let quiz = quizzes[indexPath.row]
        cell.textLabel?.text = String(quiz.title.prefix(30))
        cell.detailTextLabel?.text = quiz.description
        cell.imageView?.image = UIImage(systemName: quiz.iconName)
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        72
    }

    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let quiz = quizzes[indexPath.row]
        let startQuiz = { [weak self] in
            let questionVC = QuestionViewController(quiz: quiz, questionIndex: 0, correctCount: 0)
            self?.navigationController?.pushViewController(questionVC, animated: true)
        }
        if showSwipeHintIfNeeded(completion: startQuiz) {
            return
        }
        startQuiz()
    }

    private func showSwipeHintIfNeeded(completion: @escaping () -> Void) -> Bool {
        let key = "hasSeenSwipeHint"
        guard !UserDefaults.standard.bool(forKey: key) else { return false }
        UserDefaults.standard.set(true, forKey: key)
        let alert = UIAlertController(
            title: "Swipe Gestures",
            message: "Swipe right to submit or go to next. Swipe left to quit the quiz and return to topics.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Got it!", style: .default) { _ in completion() })
        present(alert, animated: true)
        return true
    }
}
