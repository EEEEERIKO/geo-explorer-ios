//
//  APIClient.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

import Foundation

struct APIClient {
    
    private let session: URLSession
    private let configuration: APIConfiguration
    
    init(
        session: URLSession = .shared,
        configuration: APIConfiguration
    ) {
        self.session = session
        self.configuration = configuration
    }
    
    func request<T: Decodable>(
        from url: URL
    ) async throws -> T {
        var request = URLRequest(url: url)
        
        request.httpMethod = "GET"
        
        request.setValue(
            configuration.apiKey,
            forHTTPHeaderField: "X-RapidAPI-Key"
        )
        
        request.setValue(
            configuration.host,
            forHTTPHeaderField: "X-RapidAPI-Host"
        )
        
        let (data, response) = try await session.data(
            for: request
        )
        print("========== API REQUEST ==========")
        print("URL: \(url.absoluteString)")
        print("Method: GET")
        print("=================================")
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }
        
        if !(200...299).contains(httpResponse.statusCode) {
            let responseBody = String(
                data: data,
                encoding: .utf8
            ) ?? "Unable to decode response"

            print("========== API ERROR ==========")
            print("Status: \(httpResponse.statusCode)")
            print("Body: \(responseBody)")
            print("===============================")
        }
        
        print("========== API RESPONSE ==========")
        print("Status Code: \(httpResponse.statusCode)")
        print("URL: \(httpResponse.url?.absoluteString ?? "Unknown")")
        print("==================================")
        
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }
}
