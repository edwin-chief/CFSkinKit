import CFSkinKit
import UIKit

extension SkinLanguage {
    static let english = SkinLanguage(code: "en", displayName: "English")
    static let simplifiedChinese = SkinLanguage(code: "zh-Hans", displayName: "简体中文")
}

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Configure once, before any view binds to CFSkinKit.
        Skin.configure(SkinConfiguration(
            languages: [.english, .simplifiedChinese],
            defaultLanguage: .english,
            languageAliases: ["zh-CN": "zh-Hans", "zh-SG": "zh-Hans"]
        ))
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}
