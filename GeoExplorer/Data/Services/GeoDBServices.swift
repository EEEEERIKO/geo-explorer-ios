//
//  GeoDBServices.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

import Foundation

protocol GeoDBServiceProtocol {
    func fetchCities(
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]>
    
    func fetchCity(
        id: Int
    ) async throws -> APIResponse<CityDTO>
}


struct GeoDBService: GeoDBServiceProtocol {
    
    private let apiClient: APIClient
    
    private let baseURL = "https://wft-geo-db.p.rapidapi.com"
    private let citiesPath = "/v1/geo/cities"

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }
    
    func fetchCities(
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]> {
        var components = URLComponents(
            string: baseURL + citiesPath
        )
        
        components?.queryItems = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "offset", value: String(offset))
        ]
        
        guard let url = components?.url else {
            throw APIError.invalidURL
        }
        
        return try await apiClient.request(from: url)
    }
    
    func fetchCity(
        id: Int
    ) async throws -> APIResponse<CityDTO> {
        
        let urlString = baseURL + citiesPath + "/\(id)"
        
        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }
        
        return try await apiClient.request(from: url)
    }

}
