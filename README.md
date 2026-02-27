# iQuiz

A multiple-choice Q&A application for iOS.

## Part 1: App Scaffolding

- **Quiz List:** TableView showing quiz topics (Mathematics, Marvel Super Heroes, Science).
- **Cells:** Icon (left), title (up to 30 characters), short description.
- **Data:** In-memory array in `QuizRepository` (ready for HTTP in Part 2).
- **Settings:** Toolbar/nav bar button shows alert “Settings go here” with OK.

## How to Run

1. Open `iQuiz.xcodeproj` in Xcode.
2. Select an iOS Simulator (e.g. iPhone 16).
3. Press **Run** (⌘R).

## Project Structure

- `iQuiz/Quiz.swift` – Quiz model and `QuizRepository` (in-memory data).
- `iQuiz/QuizListViewController.swift` – TableView, cells, and Settings alert.
- `iQuiz/AppDelegate.swift`, `SceneDelegate.swift` – App and scene lifecycle.
