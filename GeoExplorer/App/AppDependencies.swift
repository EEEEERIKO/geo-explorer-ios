//
//  AppDependencies.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import Foundation

struct AppDependencies {
    
    let cityRepository: any CityRepositoryProtocol
    
    init() {
        let configuration = APIConfiguration()
        
        let apiClient = APIClient(
            configuration: configuration
        )
        
        let geoDBService = GeoDBService(
            apiClient: apiClient
        )
        
        let cityRepository = CityRepository(
            service: geoDBService
        )
        
        self.cityRepository = cityRepository
    }
    
    
    @MainActor
    func makeExploreViewModel() -> ExploreViewModel {
        ExploreViewModel(
            repository: cityRepository
        )
    }
    
    @MainActor
    func makeCityDetailsViewModel(cityID: Int) -> CityDetailsViewModel {
        CityDetailsViewModel(
            cityID: cityID,
            repository: cityRepository
        )
    }
}


