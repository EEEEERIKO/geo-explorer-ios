//
//  FavoritesStoreTests.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 16/12/26.
//


import XCTest
@testable import GeoExplorer

@MainActor
final class FavoritesStoreTests: XCTestCase {

    private func makeCity(
        id: Int,
        name: String
    ) -> City {
        City(
            id: id,
            name: name,
            country: "Andorra",
            countryCode: "AD",
            region: "Andorra la Vella",
            latitude: 42.507,
            longitude: 1.522,
            population: 24042,
            elevationMeters: nil,
            timezone: nil,
            isDeleted: false
        )
    }

    private func makeFavoritesStore() -> (
        store: FavoritesStore,
        defaults: UserDefaults,
        suiteName: String
    ) {
        let suiteName = UUID().uuidString
        let defaults = UserDefaults(suiteName: suiteName)!

        let store = FavoritesStore(userDefaults: defaults)

        return (store, defaults, suiteName)
    }

    func testAddFavorite() {
        // Arrange
        let context = makeFavoritesStore()
        defer {
            context.defaults.removePersistentDomain(
                forName: context.suiteName
            )
        }

        let city = makeCity(
            id: 397,
            name: "Andorra la Vella"
        )

        // Act
        context.store.toggleFavorites(city)

        // Assert
        XCTAssertEqual(context.store.favorites.count, 1)
        XCTAssertTrue(context.store.isFavorite(city))
    }

    func testRemoveFavorite() {
        // Arrange
        let context = makeFavoritesStore()
        defer {
            context.defaults.removePersistentDomain(
                forName: context.suiteName
            )
        }

        let city = makeCity(
            id: 397,
            name: "Andorra la Vella"
        )

        context.store.toggleFavorites(city)

        // Act
        context.store.removeFavorite(city)

        // Assert
        XCTAssertTrue(context.store.favorites.isEmpty)
        XCTAssertFalse(context.store.isFavorite(city))
    }

    func testFavoritesPersistAfterStoreRecreation() {
        // Arrange
        let context = makeFavoritesStore()
        defer {
            context.defaults.removePersistentDomain(
                forName: context.suiteName
            )
        }

        let city = makeCity(
            id: 397,
            name: "Andorra la Vella"
        )

        context.store.toggleFavorites(city)

        // Act
        let recreatedStore = FavoritesStore(
            userDefaults: context.defaults
        )

        // Assert
        XCTAssertEqual(recreatedStore.favorites.count, 1)
        XCTAssertTrue(recreatedStore.isFavorite(city))
    }
}
