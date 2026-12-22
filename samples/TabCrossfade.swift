// Excerpt from fixin for iOS's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

// MARK: - Tab crossfade

/// Dissolves from the tab on screen to the next, in place of the hard cut a
/// `TabView` makes. Every page has the same black ground, so only the content
/// appears to change.
///
/// This is a Core Animation transition rather than a SwiftUI animation because
/// the render server runs it. A SwiftUI animation depends on the main thread,
/// which is at its busiest while the next tab is being built, and it would
/// animate every view inside that tab too.
///
/// It needs the `UITabBarController` that `TabView` is built on. If a future
/// system builds it some other way, none is found and tabs cut as they used to.
private enum TabCrossfade {
    static func run() {
        let window = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        guard let tabBarController = tabBarController(in: window?.rootViewController) else { return }

        let fade = CATransition()
        fade.type = .fade
        fade.duration = 0.16
        fade.timingFunction = CAMediaTimingFunction(name: .easeOut)
        tabBarController.view.layer.add(fade, forKey: "fixin.tabCrossfade")
    }

    private static func tabBarController(in controller: UIViewController?) -> UITabBarController? {
        guard let controller else { return nil }
        if let tabBarController = controller as? UITabBarController { return tabBarController }
        for child in controller.children {
            if let found = tabBarController(in: child) { return found }
        }
        return nil
    }
}
