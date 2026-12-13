//
//  CityDTO.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

struct CityDTO: Decodable {
    let id: Int
    let wikiDataId: String?
    let type: String?
    let city: String?
    let name: String?
    let country: String?
    let countryCode: String?
    let region: String?
    let regionCode: String?
    let regionWdId: String?
    let latitude: Double?
    let longitude: Double?
    let population: Int?
    
    let elevationMeters: Int?
    let timezone: String?
    let deleted: Bool?
}
