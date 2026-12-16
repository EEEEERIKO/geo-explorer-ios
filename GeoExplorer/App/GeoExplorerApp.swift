//
//  GeoExplorerApp.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 11/12/26.
//

import SwiftUI

@main
struct GeoExplorerApp: App {
    
    private let dependencies = AppDependencies()
    
    var body: some Scene {
        WindowGroup {
            TabView {
                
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
                
                FavoritesView(
                    favoritesStore: dependencies.favoritesStore,
                    makeCityDetailsViewModel: { cityID in
                        dependencies.makeCityDetailsViewModel(cityID: cityID)
                    }
                )
                    .tabItem {
                        Label("Favorites", systemImage: "heart")
                    }
                
                MapView(
                    viewModel: dependencies.makeMapViewModel(),
                    favoritesStore: dependencies.favoritesStore,
                    makeCityDetailsViewModel: { cityID in
                        dependencies.makeCityDetailsViewModel(cityID: cityID)}
                )
                    .tabItem {
                        Label("Map", systemImage: "map")
                    }
                
                ProfileView()
                    .tabItem {
                        Label("Profile", systemImage: "person.crop.circle")
                    }
                
            }
            
        }
    }
}
