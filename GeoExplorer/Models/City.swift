//
//  City.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

struct City: Identifiable, Codable {
    let id: Int
    let name: String
    let country: String?
    let countryCode: String?
    let region: String?
    let latitude: Double?
    let longitude: Double?
    let population: Int?
    
    //Aditional Information
    let elevationMeters: Int?
    let timezone: String?
    let isDeleted: Bool?
}
