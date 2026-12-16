//
//  OrientationManager.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 16/12/26.
//


import UIKit

@MainActor
final class OrientationManager {

    static let shared = OrientationManager()

    private(set) var supportedOrientations: UIInterfaceOrientationMask = .portrait

    func enableMapOrientations() {
        updateOrientation(
            .portrait
                .union(.landscapeLeft)
                .union(.landscapeRight)
        )
    }

    func enablePortraitOnly() {
        updateOrientation(.portrait)
    }

    
    private func updateOrientation(_ mask: UIInterfaceOrientationMask) {
        supportedOrientations = mask

        guard let windowScene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first,
            let window = windowScene.windows.first(where: { $0.isKeyWindow }),
            let rootViewController = window.rootViewController else {
            return
        }

        rootViewController.setNeedsUpdateOfSupportedInterfaceOrientations()

        windowScene.requestGeometryUpdate(
            .iOS(interfaceOrientations: mask)
        ) { error in
            // UIKit may reject a geometry
        }
    }

}

@MainActor
final class GeoExplorerAppDelegate: NSObject, UIApplicationDelegate {

    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        OrientationManager.shared.supportedOrientations
    }
}
