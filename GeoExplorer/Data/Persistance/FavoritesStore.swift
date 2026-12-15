//
//  FavoritesStore.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 15/12/26.
//

import Foundation
import Observation

@Observable
@MainActor
final class FavoritesStore {
    
    private(set) var favorites: [City] = []
    
    private let userDefaults: UserDefaults
    private let storageKey = "favoriteCities"
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        loadFavorites()
    }
    
    func isFavorite(_ city: City) -> Bool {
        favorites.contains {$0.id == city.id}
    }
    
    func toggleFavorites(_ city: City) {
        if isFavorite(city) {
            favorites.removeAll {$0.id == city.id}
        } else {
            favorites.append(city)
        }
        
        saveFavorites()
    }
    
    func removeFavorites(_ city: City) {
        favorites.removeAll { $0.id == city.id }
        saveFavorites()
    }
    
    private func loadFavorites() {
        guard let data = userDefaults.data(forKey: storageKey) else { return }
        
        do {
            favorites = try JSONDecoder().decode(
                [City].self,
                from: data
            )
        } catch {
            favorites = []
        }
    }
    
    func saveFavorites() {
        do {
            let data = try JSONEncoder().encode(favorites)
            userDefaults.set(data, forKey: storageKey)
        } catch {
            assertionFailure("Failed ot save favorite cities: \(error)")
        }
    }
}
