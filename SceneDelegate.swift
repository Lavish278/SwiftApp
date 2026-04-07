// SceneDelegate.swift
// ProfileManagerApp
// Builds the entire navigation hierarchy programmatically

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {

        guard let windowScene = (scene as? UIWindowScene) else { return }

        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = buildRootViewController()
        window?.makeKeyAndVisible()
    }

    // MARK: - Root View Controller Construction

    private func buildRootViewController() -> UITabBarController {
        let tabBar = UITabBarController()
        tabBar.viewControllers = [
            makeProfilesTab(),
            makeSettingsTab(),
        ]
        styleTabBar(tabBar)
        return tabBar
    }

    // MARK: - Tab 1: Profiles

    private func makeProfilesTab() -> UINavigationController {
        let vc  = ProfileListViewController()
        let nav = UINavigationController(rootViewController: vc)
        nav.tabBarItem = UITabBarItem(
            title: "Profiles",
            image: UIImage(systemName: "person.2"),
            selectedImage: UIImage(systemName: "person.2.fill")
        )
        return nav
    }

    // MARK: - Tab 2: Settings

    private func makeSettingsTab() -> UINavigationController {
        let vc  = SettingsViewController()
        let nav = UINavigationController(rootViewController: vc)
        nav.tabBarItem = UITabBarItem(
            title: "Settings",
            image: UIImage(systemName: "gearshape"),
            selectedImage: UIImage(systemName: "gearshape.fill")
        )
        return nav
    }

    // MARK: - Tab Bar Styling

    private func styleTabBar(_ tabBar: UITabBarController) {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white

        let normal   = appearance.stackedLayoutAppearance.normal
        let selected = appearance.stackedLayoutAppearance.selected

        normal.iconColor       = AppTheme.Colors.secondaryText
        normal.titleTextAttributes   = [.foregroundColor: AppTheme.Colors.secondaryText,
                                         .font: AppTheme.Fonts.caption(size: 10)]

        selected.iconColor     = AppTheme.Colors.gradientStart
        selected.titleTextAttributes = [.foregroundColor: AppTheme.Colors.gradientStart,
                                         .font: AppTheme.Fonts.caption(size: 10)]

        tabBar.tabBar.standardAppearance   = appearance
        tabBar.tabBar.scrollEdgeAppearance = appearance
        tabBar.tabBar.tintColor            = AppTheme.Colors.gradientStart

        // Subtle top shadow on tab bar
        tabBar.tabBar.layer.shadowColor   = UIColor.black.withAlphaComponent(0.08).cgColor
        tabBar.tabBar.layer.shadowOpacity = 1
        tabBar.tabBar.layer.shadowRadius  = 8
        tabBar.tabBar.layer.shadowOffset  = CGSize(width: 0, height: -2)
    }
}
