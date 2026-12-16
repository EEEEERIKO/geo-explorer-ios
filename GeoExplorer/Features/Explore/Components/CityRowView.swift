//
//  CityRowView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//


import SwiftUI

struct CityRowView: View {

    let city: City
    let number: Int

    var body: some View {
        HStack(alignment: .center, spacing: 16) {

            Text(number.formatted(
                .number.precision(.integerLength(2))
            ))
            .font(.system(size: 25, weight: .light))
            .foregroundStyle(.secondary)
            .frame(width: 32, alignment: .leading)

            // Country flag emoji
            CountryFlagView(countryCode: city.countryCode)

            VStack(alignment: .leading, spacing: 5) {

                Text(city.name)
                    .font(.system(size: 17, weight: .bold))
                    .tracking(-0.4)
                    .foregroundStyle(.primary)

                Text(locationDescription)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                if let population = city.population {
                    Text("POP. \(population.formatted())")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(0.8)
                        .foregroundStyle(.secondary)
                        .padding(.top, 3)
                }
            }


        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private var locationDescription: String {
        [
            city.country,
            city.region
        ]
        .compactMap { $0 }
        .joined(separator: " · ")
    }
}

