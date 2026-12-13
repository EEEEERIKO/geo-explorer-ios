//
//  APIError.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

import Foundation

enum APIError: Error {
    
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
}
