//
//  CityRowView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import SwiftUI


struct CityRowView: View {
    
    // properties
    
    let city: City
    
    var body: some View {
        HStack(spacing: 12) {
            
            countryIndicator
            
            VStack(alignment: .leading, spacing: 5) {
                
                Text(city.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                HStack(spacing: 4) {
                    if let country = city.country {
                        Text(country)
                    }
                    
                    if let region = city.region {
                        Text(".")
                        Text(region)
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
                
                if let population = city.population {
                    Text("Population: \(population.formatted())")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            
            //Nav indicator
            
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        
    }
    
    //subview
    private var countryIndicator: some View {
        CountryFlagView(countryCode: city.countryCode)
    }
}


#Preview {
    CityRowView( city: City(
        id: 235,
        name: "Andorra la Vella",
        country: "Andorra",
        countryCode: "AD",
        region: "Andorra la Vella",
        latitude: 42.507,
        longitude: 1.522,
        population: 24042,
        elevationMeters: nil,
        timezone: nil,
        isDeleted: false
    ))
}
