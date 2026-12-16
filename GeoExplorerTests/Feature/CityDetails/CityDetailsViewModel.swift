//
//  CityDetailsViewModel.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 16/12/26.
//

import XCTest
@testable import GeoExplorer

@MainActor
final class CityDetailsViewModelTests: XCTestCase {

    private func makeCity() -> City {
        City(
            id: 397,
            name: "Andorra la Vella",
            country: "Andorra",
            countryCode: "AD",
            region: "Andorra la Vella",
            latitude: 42.507,
            longitude: 1.522,
            population: 24042,
            elevationMeters: 1022,
            timezone: "Europe__Andorra",
            isDeleted: false
        )
    }

    func testLoadCityDetailsUpdatesViewModelState() async {
        // Arrange
        let repository = MockCityRepository()
        let city = makeCity()

        await repository.setCity(city, for: 397)

        let viewModel = CityDetailsViewModel(
            cityID: 397,
            repository: repository
        )

        // Act
        await viewModel.loadCityDetails()

        // Assert
        XCTAssertEqual(viewModel.city?.id, 397)
        XCTAssertEqual(viewModel.city?.name, "Andorra la Vella")
        XCTAssertEqual(viewModel.city?.country, "Andorra")
        XCTAssertEqual(viewModel.city?.population, 24042)

        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)

        let requestedIDs = await repository.requestedCityIDs
        XCTAssertEqual(requestedIDs, [397])
    }

    func testLoadCityDetailsHandlesError() async {
        // Arrange
        let repository = MockCityRepository()
        await repository.setError(true)

        let viewModel = CityDetailsViewModel(
            cityID: 397,
            repository: repository
        )

        // Act
        await viewModel.loadCityDetails()

        // Assert
        XCTAssertNil(viewModel.city)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)

        let requestedIDs = await repository.requestedCityIDs
        XCTAssertEqual(requestedIDs, [397])
    }
}
