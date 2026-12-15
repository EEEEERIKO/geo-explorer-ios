//
//  AppDependencies.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import Foundation

@MainActor
struct AppDependencies {
    
    let cityRepository: any CityRepositoryProtocol
    let favoritesStore: FavoritesStore
    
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
        self.favoritesStore = FavoritesStore()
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
    
    func makeMapViewModel() -> MapViewModel {
        MapViewModel(repository: cityRepository)
    }
}


