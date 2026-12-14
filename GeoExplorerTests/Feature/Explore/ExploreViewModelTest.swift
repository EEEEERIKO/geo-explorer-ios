//
//  ExploreViewModelTest.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import XCTest
@testable import GeoExplorer

@MainActor
final class ExploreViewModelTest: XCTestCase {
    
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
    
    private func makePage(
            cities: [City],
            offset: Int,
            totalCount: Int,
            nextOffset: Int?
        ) -> CitiesPage {
            CitiesPage(
                cities: cities,
                currentOffset: offset,
                totalCount: totalCount,
                nextOffset: nextOffset,
                previousOffset: offset > 0 ? offset - 20 : nil
            )
        }
    
    
    func testLoadInitialCitiesUpdatesViewModelState() async {
        
        //arrange
        let repository = MockCityRepository()
        
        let city = makeCity(
            id: 397,
            name: "Andorra la Vella"
        )
        
        await repository.setPage(
            makePage(
                cities: [city],
                offset: 0,
                totalCount: 100,
                nextOffset: 20
            ),
            for: 0
        )
        
        let viewModel = ExploreViewModel(
            repository: repository
        )
        
        // Act
        await viewModel.loadInitialCities()
        
        
        //Assert
        
        XCTAssertEqual(viewModel.cities.count, 1)
        XCTAssertEqual(viewModel.cities.first?.id, 397)
        XCTAssertEqual(viewModel.cities.first?.name, "Andorra la Vella")
        XCTAssertEqual(viewModel.totalCount, 100)
        XCTAssertEqual(viewModel.currentOffset, 0)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        
        let requestedOffsets = await repository.requestedOffsets
        XCTAssertEqual(requestedOffsets, [0])
    }
    
    func testLoadNextPageRequestsNextOffset() async {
        //arrange
        
        let repository = MockCityRepository()
        
        let firstCity = makeCity(
            id: 397,
            name: "Andorra la Vella"
        )
        
        let secondCity = makeCity(
            id: 398,
            name: "Barcelona"
        )
        
        await repository.setPage(
            makePage(
                cities: [firstCity],
                offset: 0,
                totalCount: 100,
                nextOffset: 20
            ),
            for: 0
            
        )
        
        await repository.setPage(
                makePage(
                    cities: [secondCity],
                    offset: 20,
                    totalCount: 100,
                    nextOffset: 40
                ),
                for: 20
            )
        
        let viewModel = ExploreViewModel(
            repository: repository
        )
        
        // act
        
        await viewModel.loadInitialCities()
        await viewModel.loadNextPage()
        
        //assert
        XCTAssertEqual(viewModel.currentOffset, 20)
        XCTAssertEqual(viewModel.cities.first?.id, 398)
        XCTAssertTrue(viewModel.canGoNext)
        
        let requestedOffsets = await repository.requestedOffsets
        XCTAssertEqual(requestedOffsets, [0, 20])
    }
    
    func testLoadPreviousPageRequestsPreviousOffset() async {
        
        //arrange
        
        let repository = MockCityRepository()
        
        let firstCity = makeCity(
            id: 397,
            name: "Andorra la Vella"
        )
        
        let secondCity = makeCity(
            id: 398,
            name: "Barcelona"
        )
        
        await repository.setPage(
            makePage(
                cities: [firstCity],
                offset: 0,
                totalCount: 100,
                nextOffset: 20
            ),
            for: 0
        )
        
        await repository.setPage(
            makePage(
                cities: [secondCity],
                offset: 20,
                totalCount: 100,
                nextOffset: 40
            ),
            for: 20
        )
        
        let viewModel = ExploreViewModel(
            repository: repository
        )
        
        // Act
        await viewModel.loadInitialCities()
        await viewModel.loadNextPage()
        await viewModel.loadPreviousPage()
        
        //Asert
        XCTAssertEqual(viewModel.currentOffset, 0)
        XCTAssertEqual(viewModel.cities.first?.id, 397)
        
        let requestedOffsets = await repository.requestedOffsets
        XCTAssertEqual(requestedOffsets, [0,20,0])
    }
    
    
    func testLoadInitialCitiesHandlesError() async {
        
        // arrange
        let repository = MockCityRepository()
    
        await repository.setError(true)
        
        let viewModel = ExploreViewModel(
            repository: repository
        )
        
        //act
        
        await viewModel.loadInitialCities()
        
        //Assert
        XCTAssertTrue(viewModel.cities.isEmpty)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    func testLoadNextPageDOesNothingWhenThereIsNoNextPage() async {
        
        //arrange
        
        let repository = MockCityRepository()
        
        let city = makeCity(
            id: 397,
            name: "Andorra la Vella"
        )
        
        await repository.setPage(
            makePage(
                cities: [city],
                offset: 0,
                totalCount: 1,
                nextOffset: nil
            ),
            for: 0
        )
        
        let viewModel = ExploreViewModel(
            repository: repository
        )
        
        // act
        await viewModel.loadInitialCities()
        await viewModel.loadNextPage()
        
        // Assert
        
        let requestedOffset = await repository.requestedOffsets
        
        XCTAssertEqual(requestedOffset,[0])
        XCTAssertFalse(viewModel.canGoNext)
    }
}
