//
//  MapViewModel.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 15/12/26.
//

import Foundation
import Observation

@Observable
@MainActor

final class MapViewModel {
    
    private let repository: any CityRepositoryProtocol
    
    private(set) var cities: [City] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    
    init(repository: any CityRepositoryProtocol) {
        self.repository = repository
    }
    
    func loadCities() async {
        guard !isLoading, cities.isEmpty else {
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        defer {
            isLoading = false
        }
        
        do {
            let page = try await repository.searchCities(
                filters: CitySearchFilters(
                    sortOption: .populationDescending
                ),
                limit: 10,
                offset: 0
            )
            
            cities = page.cities.filter {
                $0.latitude != nil && $0.longitude != nil
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
