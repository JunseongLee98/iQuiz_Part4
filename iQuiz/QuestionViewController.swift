//
//  QuestionViewController.swift
//  iQuiz
//
//  Displays question text, answer options (single select), and Submit button.
//  Swipe right = Submit. Swipe left = abandon quiz.
//

import UIKit

final class QuestionViewController: UIViewController {

    private let quiz: Quiz
    private let questionIndex: Int
    private var selectedAnswerIndex: Int?
    private var correctCount: Int

    private let questionLabel = UILabel()
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let submitButton = UIButton(type: .system)
    private let swipeHintLabel = UILabel()

    private let cellReuseId = "AnswerCell"

    init(quiz: Quiz, questionIndex: Int, correctCount: Int = 0) {
        self.quiz = quiz
        self.questionIndex = questionIndex
        self.correctCount = correctCount
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = "Question \(questionIndex + 1) of \(quiz.questions.count)"

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: "Back",
            style: .plain,
            target: self,
            action: #selector(backTapped)
        )

        setupQuestionLabel()
        setupTableView()
        setupSubmitButton()
        setupSwipeHint()
        setupSwipeGestures()
    }

    private func setupQuestionLabel() {
        questionLabel.translatesAutoresizingMaskIntoConstraints = false
        questionLabel.text = quiz.questions[questionIndex].text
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

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: cellReuseId)
        tableView.allowsMultipleSelection = false
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: questionLabel.bottomAnchor, constant: 20),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.heightAnchor.constraint(greaterThanOrEqualToConstant: 200),
        ])
    }

    private func setupSubmitButton() {
        submitButton.translatesAutoresizingMaskIntoConstraints = false
        submitButton.setTitle("Submit", for: .normal)
        submitButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        submitButton.addTarget(self, action: #selector(submitTapped), for: .touchUpInside)
        submitButton.isEnabled = false
        submitButton.alpha = 0.6
        view.addSubview(submitButton)

        NSLayoutConstraint.activate([
            submitButton.topAnchor.constraint(equalTo: tableView.bottomAnchor, constant: 24),
            submitButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
        ])
    }

    private func setupSwipeHint() {
        swipeHintLabel.translatesAutoresizingMaskIntoConstraints = false
        swipeHintLabel.text = "→ Swipe right to submit • ← Swipe left to quit"
        swipeHintLabel.font = .preferredFont(forTextStyle: .caption1)
        swipeHintLabel.textColor = .secondaryLabel
        swipeHintLabel.textAlignment = .center
        swipeHintLabel.numberOfLines = 0
        view.addSubview(swipeHintLabel)

        NSLayoutConstraint.activate([
            swipeHintLabel.topAnchor.constraint(equalTo: submitButton.bottomAnchor, constant: 12),
            swipeHintLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            swipeHintLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
        ])
    }

    private func setupSwipeGestures() {
        let swipeRight = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeRight))
        swipeRight.direction = .right
        view.addGestureRecognizer(swipeRight)

        let swipeLeft = UISwipeGestureRecognizer(target: self, action: #selector(handleSwipeLeft))
        swipeLeft.direction = .left
        view.addGestureRecognizer(swipeLeft)
    }

    @objc private func submitTapped() {
        guard selectedAnswerIndex != nil else { return }
        performSubmit()
    }

    @objc private func handleSwipeRight() {
        guard selectedAnswerIndex != nil else { return }
        performSubmit()
    }

    @objc private func handleSwipeLeft() {
        abandonQuiz()
    }

    @objc private func backTapped() {
        navigationController?.popToRootViewController(animated: true)
    }

    private func performSubmit() {
        guard let idx = selectedAnswerIndex else { return }
        let answerVC = AnswerViewController(
            quiz: quiz,
            questionIndex: questionIndex,
            selectedIndex: idx,
            correctCount: correctCount
        )
        navigationController?.pushViewController(answerVC, animated: true)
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

extension QuestionViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        quiz.questions[questionIndex].answers.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: cellReuseId, for: indexPath)
        cell.textLabel?.text = quiz.questions[questionIndex].answers[indexPath.row]
        cell.accessoryType = indexPath.row == selectedAnswerIndex ? .checkmark : .none
        cell.selectionStyle = .default
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedAnswerIndex = indexPath.row
        submitButton.isEnabled = true
        submitButton.alpha = 1.0
        tableView.reloadData()
    }
}
