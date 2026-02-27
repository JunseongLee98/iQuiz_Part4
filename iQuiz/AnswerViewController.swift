//
//  AnswerViewController.swift
//  iQuiz
//
//  Displays question text, correct answer, right/wrong indication, and Next button.
//  Swipe right = Next. Swipe left = abandon quiz.
//

import UIKit

final class AnswerViewController: UIViewController {

    private let quiz: Quiz
    private let questionIndex: Int
    private let selectedIndex: Int
    private var correctCount: Int

    private let questionLabel = UILabel()
    private let resultLabel = UILabel()
    private let correctAnswerLabel = UILabel()
    private let nextButton = UIButton(type: .system)
    private let swipeHintLabel = UILabel()

    init(quiz: Quiz, questionIndex: Int, selectedIndex: Int, correctCount: Int) {
        self.quiz = quiz
        self.questionIndex = questionIndex
        self.selectedIndex = selectedIndex
        self.correctCount = correctCount
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Answer"

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Back",
            style: .plain,
            target: self,
            action: #selector(backTapped)
        )

        let question = quiz.questions[questionIndex]
        let isCorrect = selectedIndex == question.correctIndex
        if isCorrect { correctCount += 1 }

        setupQuestionLabel(question.text)
        setupResultLabel(isCorrect: isCorrect)
        setupCorrectAnswerLabel(question.answers[question.correctIndex])
        setupNextButton()
        setupSwipeHint()
        setupSwipeGestures()
    }

    private func setupQuestionLabel(_ text: String) {
        questionLabel.translatesAutoresizingMaskIntoConstraints = false
        questionLabel.text = text
        questionLabel.font = .preferredFont(forTextStyle: .title2)
        questionLabel.numberOfLines = 0
        questionLabel.textAlignment = .center
        view.addSubview(questionLabel)

        NSLayoutConstraint.activate([
            questionLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            questionLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            questionLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])
    }

    private func setupResultLabel(isCorrect: Bool) {
        resultLabel.translatesAutoresizingMaskIntoConstraints = false
        resultLabel.text = isCorrect ? "Correct!" : "Incorrect"
        resultLabel.font = .preferredFont(forTextStyle: .title1)
        resultLabel.textColor = isCorrect ? .systemGreen : .systemRed
        resultLabel.textAlignment = .center
        view.addSubview(resultLabel)

        NSLayoutConstraint.activate([
            resultLabel.topAnchor.constraint(equalTo: questionLabel.bottomAnchor, constant: 24),
            resultLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            resultLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }

    private func setupCorrectAnswerLabel(_ answer: String) {
        correctAnswerLabel.translatesAutoresizingMaskIntoConstraints = false
        correctAnswerLabel.text = "The correct answer is: \(answer)"
        correctAnswerLabel.font = .preferredFont(forTextStyle: .body)
        correctAnswerLabel.numberOfLines = 0
        correctAnswerLabel.textAlignment = .center
        correctAnswerLabel.textColor = .secondaryLabel
        view.addSubview(correctAnswerLabel)

        NSLayoutConstraint.activate([
            correctAnswerLabel.topAnchor.constraint(equalTo: resultLabel.bottomAnchor, constant: 16),
            correctAnswerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            correctAnswerLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
        ])
    }

    private func setupNextButton() {
        nextButton.translatesAutoresizingMaskIntoConstraints = false
        nextButton.setTitle("Next", for: .normal)
        nextButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        view.addSubview(nextButton)

        NSLayoutConstraint.activate([
            nextButton.topAnchor.constraint(equalTo: correctAnswerLabel.bottomAnchor, constant: 32),
            nextButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }

    private func setupSwipeHint() {
        swipeHintLabel.translatesAutoresizingMaskIntoConstraints = false
        swipeHintLabel.text = "→ Swipe right for next • ← Swipe left to quit"
        swipeHintLabel.font = .preferredFont(forTextStyle: .caption1)
        swipeHintLabel.textColor = .secondaryLabel
        swipeHintLabel.textAlignment = .center
        swipeHintLabel.numberOfLines = 0
        view.addSubview(swipeHintLabel)

        NSLayoutConstraint.activate([
            swipeHintLabel.topAnchor.constraint(equalTo: nextButton.bottomAnchor, constant: 12),
            swipeHintLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            swipeHintLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
        ])
    }

    private func setupSwipeGestures() {
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(nextTapped))
        swipeRight.direction = .right
        view.addGestureRecognizer(swipeRight)

        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeLeft))
        swipeLeft.direction = .left
        view.addGestureRecognizer(swipeLeft)
    }

    @objc private func nextTapped() {
        let nextIndex = questionIndex + 1
        if nextIndex < quiz.questions.count {
            let questionVC = QuestionViewController(
                quiz: quiz,
                questionIndex: nextIndex,
                correctCount: correctCount
            )
            navigationController?.pushViewController(questionVC, animated: true)
        } else {
            let finishedVC = FinishedViewController(
                quiz: quiz,
                correctCount: correctCount
            )
            navigationController?.pushViewController(finishedVC, animated: true)
        }
    }

    @objc private func handleSwipeLeft() {
        abandonQuiz()
    }

    @objc private func backTapped() {
        navigationController?.popToRootViewController(animated: true)
    }

    private func abandonQuiz() {
        let alert = UIAlertController(
            title: "Quit Quiz?",
            message: "Your progress will be lost.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Quit", style: .destructive) { [weak self] _ in
            self?.navigationController?.popToRootViewController(animated: true)
        })
        present(alert, animated: true)
    }
}
