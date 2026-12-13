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
        offset: Int,
    ) async throws -> APIResponse<[CityDTO]> {
        return citiesResponse
    }
    
    func fetchCity(
        id: Int
    ) async throws -> APIResponse<CityDTO> {
        return cityResponse
    }
}

final class CityRepositoryTest: XCTestCase {
    
    func testFetchCitiesMapsDTOsToMainDomainModels() async throws {
        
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
        
        let result = try await repository.fetchCities(
            limit: 20,
            offset: 0
        )
        
        
        // Asserts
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
}
