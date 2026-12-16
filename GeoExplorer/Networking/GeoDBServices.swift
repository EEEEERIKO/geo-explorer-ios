//
//  GeoDBServices.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

import Foundation

// MARK: - Service Protocol

protocol GeoDBServiceProtocol {

    func fetchCities(
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]>

    func fetchCities(
        filters: CitySearchFilters,
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]>

    func fetchCity(
        id: Int
    ) async throws -> APIResponse<CityDTO>
    
    func fetchNearbyCities(
        latitude: Double,
        longitude: Double,
        radius: Int,
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]>
    
}

// MARK: - GeoDB Service

struct GeoDBService: GeoDBServiceProtocol {

    // Dependencies

    private let apiClient: APIClient

    //Configuration

    private let baseURL = "https://wft-geo-db.p.rapidapi.com"
    private let citiesPath = "/v1/geo/cities"

    //Initialization

    init(apiClient: APIClient) {
        self.apiClient = apiClient
    }

    // Fetch Cities

    func fetchCities(
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]> {

        let filters = CitySearchFilters()

        return try await fetchCities(
            filters: filters,
            limit: limit,
            offset: offset
        )
    }

    func fetchCities(
        filters: CitySearchFilters,
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]> {

        var components = URLComponents(
            string: baseURL + citiesPath
        )

        var queryItems = [
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "offset", value: String(offset)),
            URLQueryItem(name: "sort", value: filters.sortOption.apiValue)
        ]

        // Search by city name
        if let namePrefix = filters.namePrefix?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !namePrefix.isEmpty {

            queryItems.append(
                URLQueryItem(
                    name: "namePrefix",
                    value: namePrefix
                )
            )
        }

        // Filter by country
        if let countryCode = filters.countryCode?
            .trimmingCharacters(in: .whitespacesAndNewlines),
           !countryCode.isEmpty {

            queryItems.append(
                URLQueryItem(
                    name: "countryIds",
                    value: countryCode.uppercased()
                )
            )
        }

        // Filter by minimum population
        if let minimumPopulation = filters.minimumPopulation,
           minimumPopulation > 0 {

            queryItems.append(
                URLQueryItem(
                    name: "minPopulation",
                    value: String(minimumPopulation)
                )
            )
        }

        components?.queryItems = queryItems

        guard let url = components?.url else {
            throw APIError.invalidURL
        }

        return try await apiClient.request(from: url)
    }

    // Fetch City Details

    func fetchCity(
        id: Int
    ) async throws -> APIResponse<CityDTO> {

        let urlString = baseURL + citiesPath + "/\(id)"

        guard let url = URL(string: urlString) else {
            throw APIError.invalidURL
        }

        return try await apiClient.request(from: url)
    }
    
    func fetchNearbyCities(
        latitude: Double,
        longitude: Double,
        radius: Int,
        limit: Int,
        offset: Int
    ) async throws -> APIResponse<[CityDTO]> {
        
        let locationID = String(
            format: "%+.6f%+.6f",
            locale: Locale(identifier: "en_US_POSIX"),
            latitude,
            longitude
        )
        
        let path =  "/v1/geo/locations/\(locationID)/nearbyCities"
        
        var components = URLComponents(
            string: baseURL + path
        )
        
        components?.queryItems = [
            URLQueryItem(name: "radius", value: String(radius)),
            URLQueryItem(name: "distanceUnit", value: "KM"),
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "offset", value: String(offset)),
            URLQueryItem(name: "sort", value: "-population")
        ]
        
        guard let url = components?.url else {
            throw APIError.invalidURL
        }
        
        return try await apiClient.request(from: url)
    }
    
    
}
