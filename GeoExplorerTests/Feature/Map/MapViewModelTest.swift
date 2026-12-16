//
//  MapViewModelTest.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 16/12/26.
//


import XCTest
import MapKit
@testable import GeoExplorer

@MainActor
final class MapViewModelTests: XCTestCase {

    private func makeCity(
        id: Int,
        name: String,
        latitude: Double,
        longitude: Double
    ) -> City {
        City(
            id: id,
            name: name,
            country: "Andorra",
            countryCode: "AD",
            region: "Andorra la Vella",
            latitude: latitude,
            longitude: longitude,
            population: 24042,
            elevationMeters: 1023,
            timezone: "Europe/Andorra",
            isDeleted: false
        )
    }

    private func makeRegion(
        latitude: Double = 42.5,
        longitude: Double = 1.5,
        latitudeDelta: Double = 1,
        longitudeDelta: Double = 1
    ) -> MKCoordinateRegion {
        MKCoordinateRegion(
            center: CLLocationCoordinate2D(
                latitude: latitude,
                longitude: longitude
            ),
            span: MKCoordinateSpan(
                latitudeDelta: latitudeDelta,
                longitudeDelta: longitudeDelta
            )
        )
    }

    private func waitForSearch() async throws {
        try await Task.sleep(for: .milliseconds(900))
    }

    func testLoadCitiesFiltersResultsAndFindsNearestCity() async throws {
        let repository = MockCityRepository()

        let nearestCity = makeCity(
            id: 1,
            name: "Andorra la Vella",
            latitude: 42.5063,
            longitude: 1.5218
        )

        let outsideCity = makeCity(
            id: 2,
            name: "Barcelona",
            latitude: 41.3874,
            longitude: 2.1686
        )

        let page = CitiesPage(
            cities: [nearestCity, outsideCity],
            currentOffset: 0,
            totalCount: 2,
            nextOffset: nil,
            previousOffset: nil
        )

        await repository.setPage(page, for: 0)

        let viewModel = MapViewModel(repository: repository)
        let region = makeRegion()

        viewModel.loadCities(in: region)

        try await waitForSearch()

        XCTAssertEqual(viewModel.cities.map(\.id), [1])
        XCTAssertEqual(viewModel.nearestCity?.id, 1)
        XCTAssertNotNil(viewModel.nearestCityDistance)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)

        let requestedCoordinates =
            await repository.requestedNearbyCoordinates

        XCTAssertEqual(requestedCoordinates.count, 1)
        XCTAssertEqual(
            requestedCoordinates.first?.latitude ?? 0,
            region.center.latitude,
            accuracy: 0.0001
        )
        XCTAssertEqual(
            requestedCoordinates.first?.longitude ?? 0,
            region.center.longitude,
            accuracy: 0.0001
        )

        let requestedRadii = await repository.requestedRadii
        XCTAssertEqual(requestedRadii.count, 1)
        XCTAssertLessThanOrEqual(requestedRadii[0], 100)
    }

    func testDoesNotSearchWhenMapIsTooZoomedOut() async throws {
        let repository = MockCityRepository()
        let viewModel = MapViewModel(repository: repository)

        let region = makeRegion(
            latitudeDelta: 10,
            longitudeDelta: 10
        )

        viewModel.loadCities(in: region)

        try await waitForSearch()

        let requestedCoordinates =
            await repository.requestedNearbyCoordinates

        XCTAssertTrue(requestedCoordinates.isEmpty)
        XCTAssertFalse(viewModel.isLoading)
    }

    func testLoadCitiesHandlesRepositoryError() async throws {
        let repository = MockCityRepository()
        await repository.setError(true)

        let viewModel = MapViewModel(repository: repository)

        viewModel.loadCities(in: makeRegion())

        try await waitForSearch()

        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)

        let requestedCoordinates =
            await repository.requestedNearbyCoordinates

        XCTAssertEqual(requestedCoordinates.count, 1)
    }
}
