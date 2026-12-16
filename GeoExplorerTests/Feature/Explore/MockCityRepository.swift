//
//  MockCityRepository.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import Foundation
@testable import GeoExplorer

actor MockCityRepository: CityRepositoryProtocol {
    
    private var pages: [Int: CitiesPage] = [:]
    private var cityDetails: [Int: City] = [:]
    
    private var shouldThrowError = false
    
    private(set) var requestedOffsets: [Int] = []
    private(set) var requestedCityIDs: [Int] = []
    
    private(set) var requestedNearbyCoordinates: [(latitude: Double, longitude: Double)] = []
    private(set) var requestedRadii: [Int] = []
    
    func setPage(_ page: CitiesPage, for offset: Int) {
        pages[offset] = page
    }
    
    func setCity(_ city: City, for id: Int) {
        cityDetails[id] = city
    }
    
    func setError(_ shouldThrow: Bool) {
        shouldThrowError = shouldThrow
    }
    
    func fetchCities(
        limit: Int,
        offset: Int
    ) async throws -> CitiesPage {
        
        requestedOffsets.append(offset)
        
        if shouldThrowError {
            throw APIError.httpError(statusCode: 500)
        }
        
        guard let page = pages[offset] else {
            throw APIError.httpError(statusCode: 404)
        }
        
        return page
    }
    
    func fetchCity(id: Int) async throws -> City {
        
        requestedCityIDs.append(id)
        
        if shouldThrowError {
            throw APIError.httpError(statusCode: 500)
        }
        
        guard let city = cityDetails[id] else {
            throw APIError.httpError(statusCode: 404)
        }
        
        return city
    }

    
    func searchCities(
        filters: CitySearchFilters,
        limit: Int,
        offset: Int
    ) async throws -> CitiesPage {
        try await fetchCities(limit: limit, offset: offset)
    }

    func fetchNearbyCities(
        latitude: Double,
        longitude: Double,
        radius: Int,
        limit: Int,
        offset: Int
    ) async throws -> CitiesPage {

        requestedNearbyCoordinates.append(
            (latitude: latitude, longitude: longitude)
        )
        requestedRadii.append(radius)

        return try await fetchCities(
            limit: limit,
            offset: offset
        )
    }

}
