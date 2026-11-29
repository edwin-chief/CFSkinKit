import CFSkinKit
import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        let navigation = UINavigationController(rootViewController: DemoViewController())
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        navigation.navigationBar.standardAppearance = appearance
        navigation.navigationBar.scrollEdgeAppearance = appearance
        navigation.navigationBar.skin
            .barBackgroundColor(.surface)
            .barShadowColor(.border)
            .titleColor(.textPrimary)
            .titleFont(.body16M)
            .tintColor(.accent)
        window.rootViewController = navigation
        window.makeKeyAndVisible()
        self.window = window
    }
}
