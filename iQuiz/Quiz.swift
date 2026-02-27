//
//  Quiz.swift
//  iQuiz
//
//  Quiz model with HTTP-fetched data from JSON.
//

import UIKit

// MARK: - App Model

struct Quiz: Codable {
    let title: String
    let description: String
    let iconName: String
    let questions: [QuizQuestion]
}

struct QuizQuestion: Codable {
    let text: String
    let answers: [String]
    let correctIndex: Int
}

// MARK: - JSON Codable (matches http://tednewardsandbox.site44.com/questions.json)

private struct QuizTopicJSON: Decodable {
    let title: String
    let desc: String
    let questions: [QuestionJSON]
}

private struct QuestionJSON: Decodable {
    let text: String
    let answer: String  // 1-based index as string
    let answers: [String]
}

// MARK: - Settings Keys

enum SettingsKeys {
    static let questionsURL = "questionsURL"
    static let refreshIntervalMinutes = "refreshIntervalMinutes"
    static let defaultURL = "http://tednewardsandbox.site44.com/questions.json"
}

// MARK: - Local Storage

private enum StorageKeys {
    static let quizzesFileName = "quizzes.json"
}

extension QuizRepository {
    /// File URL for persisted quizzes in app documents directory
    static var quizzesFileURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent(StorageKeys.quizzesFileName)
    }

    /// Save quizzes to local JSON file
    static func saveToLocalStorage(_ quizzes: [Quiz]) {
        do {
            let data = try JSONEncoder().encode(quizzes)
            try data.write(to: quizzesFileURL)
        } catch {
            #if DEBUG
            print("QuizRepository: Failed to save to local storage: \(error)")
            #endif
        }
    }

    /// Load quizzes from local JSON file. Returns empty array if file missing or invalid.
    static func loadFromLocalStorage() -> [Quiz] {
        let url = quizzesFileURL
        guard FileManager.default.fileExists(atPath: url.path) else { return [] }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([Quiz].self, from: data)
        } catch {
            #if DEBUG
            print("QuizRepository: Failed to load from local storage: \(error)")
            #endif
            return []
        }
    }
}

// MARK: - QuizRepository

enum QuizRepository {
    static var quizzes: [Quiz] = []  // Populated by fetch; empty until first load

    /// Map topic title to SF Symbol for icon
    private static func iconName(for title: String) -> String {
        let lower = title.lowercased()
        if lower.contains("science") { return "atom" }
        if lower.contains("marvel") || lower.contains("hero") { return "star.fill" }
        if lower.contains("math") { return "function" }
        return "book.fill"
    }

    /// Fetch quizzes from the given URL. Calls completion on main queue.
    static func fetch(from urlString: String, completion: @escaping (Result<[Quiz], Error>) -> Void) {
        guard let url = URL(string: urlString), !urlString.isEmpty else {
            let error = NSError(domain: "Quiz", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"])
            DispatchQueue.main.async { completion(.failure(error)) }
            return
        }

        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            guard let data = data else {
                let err = NSError(domain: "Quiz", code: -2, userInfo: [NSLocalizedDescriptionKey: "No data received"])
                DispatchQueue.main.async { completion(.failure(err)) }
                return
            }
            if let http = response as? HTTPURLResponse, http.statusCode != 200 {
                let err = NSError(domain: "Quiz", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: "Server returned status \(http.statusCode)"])
                DispatchQueue.main.async { completion(.failure(err)) }
                return
            }
            do {
                let topics = try JSONDecoder().decode([QuizTopicJSON].self, from: data)
                let quizzes: [Quiz] = topics.map { topic in
                    let questions: [QuizQuestion] = topic.questions.compactMap { q in
                        guard !q.answers.isEmpty else { return nil }
                        let idx = max(0, (Int(q.answer) ?? 1) - 1)  // 1-based -> 0-based
                        let safeIdx = min(idx, q.answers.count - 1)
                        return QuizQuestion(text: q.text, answers: q.answers, correctIndex: max(0, safeIdx))
                    }
                    return Quiz(
                        title: topic.title,
                        description: topic.desc,
                        iconName: iconName(for: topic.title),
                        questions: questions
                    )
                }
                self.quizzes = quizzes
                saveToLocalStorage(quizzes)
                DispatchQueue.main.async { completion(.success(quizzes)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }
        task.resume()
    }
}
