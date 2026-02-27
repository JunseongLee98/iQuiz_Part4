//
//  FinishedViewController.swift
//  iQuiz
//
//  Displays descriptive text based on performance, score, and Next button
//  to return to the quiz list.
//

import UIKit

final class FinishedViewController: UIViewController {

    private let quiz: Quiz
    private let correctCount: Int

    private let performanceLabel = UILabel()
    private let scoreLabel = UILabel()
    private let nextButton = UIButton(type: .system)

    init(quiz: Quiz, correctCount: Int) {
        self.quiz = quiz
        self.correctCount = correctCount
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Finished"

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Back",
            style: .plain,
            target: self,
            action: #selector(backTapped)
        )

        let total = quiz.questions.count
        let message = performanceMessage(correct: correctCount, total: total)

        setupPerformanceLabel(message)
        setupScoreLabel(correct: correctCount, total: total)
        setupNextButton()
    }

    private func performanceMessage(correct: Int, total: Int) -> String {
        let pct = total > 0 ? Double(correct) / Double(total) : 0
        switch pct {
        case 1.0: return "Perfect!"
        case 0.8..<1.0: return "Almost!"
        case 0.6..<0.8: return "Good job!"
        case 0.4..<0.6: return "Keep practicing!"
        default: return "You can do better!"
        }
    }

    private func setupPerformanceLabel(_ text: String) {
        performanceLabel.translatesAutoresizingMaskIntoConstraints = false
        performanceLabel.text = text
        performanceLabel.font = .preferredFont(forTextStyle: .largeTitle)
        performanceLabel.textAlignment = .center
        performanceLabel.textColor = .label
        view.addSubview(performanceLabel)

        NSLayoutConstraint.activate([
            performanceLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -60),
            performanceLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            performanceLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])
    }

    private func setupScoreLabel(correct: Int, total: Int) {
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false
        scoreLabel.text = "\(correct) of \(total) correct"
        scoreLabel.font = .preferredFont(forTextStyle: .title2)
        scoreLabel.textAlignment = .center
        scoreLabel.textColor = .secondaryLabel
        view.addSubview(scoreLabel)

        NSLayoutConstraint.activate([
            scoreLabel.topAnchor.constraint(equalTo: performanceLabel.bottomAnchor, constant: 16),
            scoreLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scoreLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }

    private func setupNextButton() {
        nextButton.translatesAutoresizingMaskIntoConstraints = false
        nextButton.setTitle("Next", for: .normal)
        nextButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        view.addSubview(nextButton)

        NSLayoutConstraint.activate([
            nextButton.topAnchor.constraint(equalTo: scoreLabel.bottomAnchor, constant: 32),
            nextButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }

    @objc private func nextTapped() {
        navigationController?.popToRootViewController(animated: true)
    }

    @objc private func backTapped() {
        navigationController?.popToRootViewController(animated: true)
    }
}
