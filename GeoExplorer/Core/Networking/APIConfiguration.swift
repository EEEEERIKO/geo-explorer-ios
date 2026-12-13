//
//  APIConfiguration.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

import Foundation

struct APIConfiguration {
    let apiKey: String
    let host: String
    
    init(bundle: Bundle = .main) {
        guard
            let apiKey = bundle.object(
                forInfoDictionaryKey: "RAPIDAPI_KEY") as? String,
            !apiKey.isEmpty,
            let host = bundle.object(
                forInfoDictionaryKey: "RAPIDAPI_HOST") as? String,
            !host.isEmpty
        else {
                fatalError("Missing API configuration")
        }
        
        self.apiKey = apiKey
        self.host = host
    }
}
