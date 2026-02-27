//
//  AppDelegate.swift
//  iQuiz
//

import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        registerSettingsDefaults()
        return true
    }

    private func registerSettingsDefaults() {
        let defaults: [String: Any] = [
            SettingsKeys.questionsURL: SettingsKeys.defaultURL,
            SettingsKeys.refreshIntervalMinutes: 0.0,
        ]
        UserDefaults.standard.register(defaults: defaults)
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
}
