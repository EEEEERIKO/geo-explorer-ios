//
//  FavoritesView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import SwiftUI

struct FavoritesView: View {
    
    //dependencies
    
    @State private var favoritesStore: FavoritesStore
    
    private let makeCityDetailsViewModel: (Int) -> CityDetailsViewModel
    
    init(
        favoritesStore: FavoritesStore,
        makeCityDetailsViewModel: @escaping (Int) -> CityDetailsViewModel
    ) {
        _favoritesStore = State(initialValue: favoritesStore)
        self.makeCityDetailsViewModel = makeCityDetailsViewModel
    }
    
    
    var body: some View {
        
        NavigationStack {
            Group {
                if favoritesStore.favorites.isEmpty {
                    emptyView
                } else {
                    favoritesList
                }
            }
            .navigationTitle("Favorites")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var favoritesList: some View {
        List {
            Section {
                ForEach(favoritesStore.favorites) { city in
                    NavigationLink {
                        CityDetailsView(
                            viewModel: makeCityDetailsViewModel(city.id),
                            favoritesStore: favoritesStore
                        )
                    } label: {
                        CityRowView(
                            city: city,
                            number: favoritesStore.favorites.firstIndex(where: { $0.id == city.id })! + 1
                        )
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            favoritesStore.removeFavorite(city)
                        } label: {
                            Label("Remove", systemImage: "heart.slash")
                        }
                    }
                }
            } header: {
                HStack {
                    Text("Saved cities")
                    Spacer()
                    Text("\(favoritesStore.favorites.count)")
                }
            }
        }
        .listStyle(.insetGrouped)
        
    }
    
    private var emptyView: some View {
       ContentUnavailableView(
        "No favorites yet",
        systemImage: "heart",
        description: Text(
            "Save cities while exploring the world and they will apear here."
            )
       )
    }
}
