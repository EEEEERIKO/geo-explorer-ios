//
//  CityRepositoryProtocol.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

import Foundation

protocol CityRepositoryProtocol {
    
    func fetchCities(
        limit: Int,
        offset: Int
    ) async throws -> CitiesPage
    
    func searchCities(
        filters: CitySearchFilters,
        limit: Int,
        offset: Int
    ) async throws -> CitiesPage
    
    func fetchCity(
        id: Int
    ) async throws -> City
    
    func fetchNearbyCities(
        latitude: Double,
        longitude: Double,
        radius: Int,
        limit: Int,
        offset: Int
    ) async throws -> CitiesPage
}
