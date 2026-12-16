//
//  GeoExplorerApp.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 11/12/26.
//

import SwiftUI

@main
struct GeoExplorerApp: App {

    @UIApplicationDelegateAdaptor(GeoExplorerAppDelegate.self)
    private var appDelegate

    private let dependencies = AppDependencies()

    @State private var selectedTab = 0

    var body: some Scene {
        WindowGroup {
            TabView(selection: $selectedTab) {

                ExploreView(
                    viewModel: dependencies.makeExploreViewModel(),
                    favoritesStore: dependencies.favoritesStore,
                    makeCityDetailsViewModel: { cityID in
                        dependencies.makeCityDetailsViewModel(cityID: cityID)
                    }
                )
                .tabItem {
                    Label("Explore", systemImage: "globe")
                }
                .tag(0)

                FavoritesView(
                    favoritesStore: dependencies.favoritesStore,
                    makeCityDetailsViewModel: { cityID in
                        dependencies.makeCityDetailsViewModel(cityID: cityID)
                    }
                )
                .tabItem {
                    Label("Favorites", systemImage: "heart")
                }
                .tag(1)

                MapView(
                    viewModel: dependencies.makeMapViewModel(),
                    favoritesStore: dependencies.favoritesStore,
                    makeCityDetailsViewModel: { cityID in
                        dependencies.makeCityDetailsViewModel(cityID: cityID)
                    }
                )
                .tabItem {
                    Label("Map", systemImage: "map")
                }
                .tag(2)

                ProfileView()
                    .tabItem {
                        Label("Profile", systemImage: "person.crop.circle")
                    }
                    .tag(3)
            }
            .onChange(of: selectedTab) { _, newTab in
                if newTab == 2 {
                    OrientationManager.shared.enableMapOrientations()
                } else {
                    OrientationManager.shared.enablePortraitOnly()
                }
            }
        }
    }
}
