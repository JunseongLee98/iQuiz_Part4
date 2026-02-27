//
//  NetworkMonitor.swift
//  iQuiz
//
//  Monitors network availability and notifies when offline.
//

import Network
import UIKit

final class NetworkMonitor {
    static let shared = NetworkMonitor()
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "NetworkMonitor")
    private var _isConnected: Bool = true  // Assume online until we know otherwise

    var isConnected: Bool { _isConnected }

    private init() {
        monitor.pathUpdateHandler = { [weak self] path in
            let connected = (path.status == .satisfied)
            DispatchQueue.main.async { self?._isConnected = connected }
        }
        monitor.start(queue: queue)
    }

    deinit {
        monitor.cancel()
    }

    /// Check connectivity. If offline, presents alert and returns false.
    func checkAndNotifyIfOffline(from presenter: UIViewController) -> Bool {
        guard isConnected else {
            let alert = UIAlertController(
                title: "Network Unavailable",
                message: "Please check your internet connection and try again.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            presenter.present(alert, animated: true)
            return false
        }
        return true
    }

    /// Show a generic network error alert.
    static func showNetworkError(from presenter: UIViewController, message: String = "Could not load quizzes. Please check your connection and try again.") {
        let alert = UIAlertController(
            title: "Network Error",
            message: message,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        presenter.present(alert, animated: true)
    }
}
