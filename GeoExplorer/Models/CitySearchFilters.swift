//
//  CitySearchFilters.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import Foundation

struct CitySearchFilters {
    
    var namePrefix: String?
    var countryCode: String?
    
    var minimumPopulation: Int?
    
    var sortOption: CitySortOption
    
    init(
        namePrefix: String? = nil,
        countryCode: String? = nil,
        minimumPopulation: Int? = nil,
        sortOption: CitySortOption = .nameAscending
    ) {
        self.namePrefix = namePrefix
        self.countryCode = countryCode
        self.minimumPopulation = minimumPopulation
        self.sortOption = sortOption
    }
}

enum CitySortOption: String, CaseIterable, Identifiable {

    case nameAscending
    case populationDescending
    case elevationDescending

    var id: Self {
        self
    }

    var title: String {
        switch self {
        case .nameAscending:
            return "Name"
        case .populationDescending:
            return "Most populated"
        case .elevationDescending:
            return "Highest elevation"
        }
    }

    var apiValue: String {
        switch self {
        case .nameAscending:
            return "name"
        case .populationDescending:
            return "-population"
        case .elevationDescending:
            return "-elevation"
        }
    }
}
