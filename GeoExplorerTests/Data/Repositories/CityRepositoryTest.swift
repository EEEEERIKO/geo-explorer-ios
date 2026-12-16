//
//  CityRepositoryTest.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

import XCTest

@testable import GeoExplorer


final class MockGeoDBService: GeoDBServiceProtocol {

    var citiesResponse: APIResponse<[CityDTO]>!
    var cityResponse: APIResponse<CityDTO>!

    func fetchCities(
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]> {
        return citiesResponse
    }

    func fetchCities(
        filters: CitySearchFilters,
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]> {
        return citiesResponse
    }

    func fetchCity(
        id: Int
    ) async throws -> APIResponse<CityDTO> {
        return cityResponse
    }

    func fetchNearbyCities(
        latitude: Double,
        longitude: Double,
        radius: Int,
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]> {
        return citiesResponse
    }
}


final class CityRepositoryTests: XCTestCase {

    func testFetchCitiesMapsDTOsToDomainModels() async throws {

        // Arrange
        let mockService = MockGeoDBService()

        let cityDTO = CityDTO(
            id: 397,
            wikiDataId: "Q1863",
            type: "CITY",
            city: "Andorra la Vella",
            name: "Andorra la Vella",
            country: "Andorra",
            countryCode: "AD",
            region: "Andorra la Vella",
            regionCode: "07",
            regionWdId: "Q2522163",
            latitude: 42.507222222,
            longitude: 1.522222222,
            population: 24042,
            elevationMeters: nil,
            timezone: nil,
            deleted: nil
        )

        mockService.citiesResponse = APIResponse(
            data: [cityDTO],
            links: [],
            metadata: PaginationMetadata(
                currentOffset: 0,
                totalCount: 1
            )
        )

        let repository = CityRepository(service: mockService)

        // Act
        let result = try await repository.fetchCities(
            limit: 20,
            offset: 0
        )

        // Assert
        XCTAssertEqual(result.cities.count, 1)
        XCTAssertEqual(result.cities.first?.id, 397)
        XCTAssertEqual(
            result.cities.first?.name,
            "Andorra la Vella"
        )
        XCTAssertEqual(
            result.cities.first?.country,
            "Andorra"
        )
        XCTAssertEqual(result.totalCount, 1)
        XCTAssertEqual(result.currentOffset, 0)
    }
    
    func testFetchCItiesExtractsNextPageOffset() async throws {
        
        let mockService = MockGeoDBService()
        
        let cityDTO = CityDTO(
                id: 397,
                wikiDataId: "Q1863",
                type: "CITY",
                city: "Andorra la Vella",
                name: "Andorra la Vella",
                country: "Andorra",
                countryCode: "AD",
                region: "Andorra la Vella",
                regionCode: "07",
                regionWdId: "Q2522163",
                latitude: 42.507222222,
                longitude: 1.522222222,
                population: 24042,
                elevationMeters: nil,
                timezone: nil,
                deleted: nil
            )
        
        mockService.citiesResponse = APIResponse(
            data: [cityDTO],
            links: [
                PaginationLink(
                    rel: "next",
                    href: "/v1/geo/cities?offset=20&limit=20"
                )
            ],
            metadata: PaginationMetadata(
                currentOffset:0,
                totalCount: 100
            )
        )
        
        let repository = CityRepository(service: mockService)
        
        let result = try await repository.fetchCities(
            limit: 20,
            offset: 0
        )
        
        //Asserts
        XCTAssertEqual(result.nextOffset, 20)
        XCTAssertNil(result.previousOffset)
        XCTAssertEqual(result.totalCount, 100)
    }
    
    
    func testFetchCItyMapsDTOToDomainModel() async throws {
        
        let mockService = MockGeoDBService()
        
        mockService.cityResponse = APIResponse(
                data: CityDTO(
                    id: 397,
                    wikiDataId: "Q1863",
                    type: "CITY",
                    city: "Andorra la Vella",
                    name: "Andorra la Vella",
                    country: "Andorra",
                    countryCode: "AD",
                    region: "Andorra la Vella",
                    regionCode: "07",
                    regionWdId: "Q2522163",
                    latitude: 42.507222222,
                    longitude: 1.522222222,
                    population: 24042,
                    elevationMeters: 1022,
                    timezone: "Europe__Andorra",
                    deleted: false
                ),
                links: nil,
                metadata: nil
            )
        
        let repository = CityRepository(service: mockService)
        
        let result = try await repository.fetchCity(id:397)
        
        XCTAssertEqual(result.id, 397)
        XCTAssertEqual(result.name, "Andorra la Vella")
        XCTAssertEqual(result.elevationMeters, 1022)
        XCTAssertEqual(result.timezone, "Europe__Andorra")
        XCTAssertEqual(result.isDeleted, false)
    }
}
