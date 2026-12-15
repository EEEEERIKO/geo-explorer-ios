//
//  CityDetailsViewModel.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import Foundation
import Observation

@Observable
@MainActor
final class CityDetailsViewModel {
    
    private let repository: any CityRepositoryProtocol
    private let cityID: Int
    
    private(set) var city: City?
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    
    init(
        cityID: Int,
        repository: any CityRepositoryProtocol
    ) {
        self.cityID = cityID
        self.repository = repository
    }
    
    func loadCityDetails() async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        defer {
            isLoading = false
        }
        
        do {
            city = try await repository.fetchCity(id: cityID)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
