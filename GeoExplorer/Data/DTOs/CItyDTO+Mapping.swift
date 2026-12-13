//
//  CItyDTO+Mapping.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

extension CityDTO {
    func toDomain() -> City {
        City(
            id: id,
            name: city ?? name ?? "Unknown city",
            country: country,
            countryCode: countryCode,
            region: region, 
            latitude: latitude,
            longitude: longitude,
            population: population,
            elevationMeters: elevationMeters,
            timezone: timezone,
            isDeleted: deleted
        )
    }
}
