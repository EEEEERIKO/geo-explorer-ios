//
//  CityRepository.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 13/12/26.
//

import Foundation

struct CityRepository: CityRepositoryProtocol {
    
    private let service: GeoDBServiceProtocol
    
    init(service: GeoDBServiceProtocol) {
        self.service = service
    }
    
    func fetchCities(
        limit: Int,
        offset: Int
    ) async throws -> CitiesPage {
        
        let response = try await service.fetchCities(
            limit: limit,
            offset: offset
        )
        
        let cities = response.data.map { $0.toDomain() }
        
        let nextOffset = extractOffset(
            from: response.links,
            relation: "next"
        )
        
        let previousOffset = offset > 0
        ? max(0, offset - limit)
        : nil
        
        return CitiesPage(
            cities: cities,
            currentOffset: response.metadata?.currentOffset ?? offset,
            totalCount: response.metadata?.totalCount ?? 0,
            nextOffset: nextOffset,
            previousOffset: previousOffset
        )
    }
    
    func fetchCity(id: Int) async throws -> City {
        
        let response = try await service.fetchCity(id: id)
        
        return response.data.toDomain()
    }
        
    private func extractOffset(
        from links: [PaginationLink]?,
        relation: String
    ) -> Int? {
        
        guard let link = links?.first(where: {
            $0.rel == relation
        }) else {
            return nil
        }
        
        let components = URLComponents(string: link.href)
                
        return components?.queryItems?.first(where: {
                   $0.name == "offset"
               }).flatMap {
                   Int($0.value ?? "")
               }
    }
}
