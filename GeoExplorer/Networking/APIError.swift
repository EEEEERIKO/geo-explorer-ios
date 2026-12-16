//
//  APIError.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

import Foundation

enum APIError: Error, LocalizedError {
    
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The API request URL is invalid."
            
        case .invalidResponse:
            return "The server returned an invalid response."
            
        case .httpError(let statusCode):
            return "The server returned HTTP status code \(statusCode)"
            
        case .decodingError(let error) :
            return "Failed to decode API response: \(error.localizedDescription)"
        
        }
    }
}
