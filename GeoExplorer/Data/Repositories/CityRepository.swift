
import Foundation

struct CityRepository: CityRepositoryProtocol {

    // MARK: - Dependencies

    private let service: GeoDBServiceProtocol

    // MARK: - Initialization

    init(service: GeoDBServiceProtocol) {
        self.service = service
    }

    // MARK: - Fetch Cities

    func fetchCities(
        limit: Int,
        offset: Int
    ) async throws -> CitiesPage {

        let response = try await service.fetchCities(
            limit: limit,
            offset: offset
        )

        return mapToDomain(
            response: response,
            limit: limit,
            offset: offset
        )
    }

    // MARK: - Search Cities

    func searchCities(
        filters: CitySearchFilters,
        limit: Int,
        offset: Int
    ) async throws -> CitiesPage {

        let response = try await service.fetchCities(
            filters: filters,
            limit: limit,
            offset: offset
        )

        return mapToDomain(
            response: response,
            limit: limit,
            offset: offset
        )
    }

    // MARK: - Fetch City Details

    func fetchCity(id: Int) async throws -> City {

        let response = try await service.fetchCity(id: id)

        return response.data.toDomain()
    }

    // MARK: - Mapping

    private func mapToDomain(
        response: APIResponse<[CityDTO]>,
        limit: Int,
        offset: Int
    ) -> CitiesPage {

        let cities = response.data.map {
            $0.toDomain()
        }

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

    // Pagination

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

        return components?.queryItems?
            .first(where: { $0.name == "offset" })
            .flatMap { Int($0.value ?? "") }
    }
    
    func fetchNearbyCities(
        latitude: Double,
        longitude: Double,
        radius: Int,
        limit: Int,
        offset: Int
    ) async throws -> CitiesPage {
        
        let response = try await service.fetchNearbyCities(
            latitude: latitude,
            longitude: longitude,
            radius: radius,
            limit: limit,
            offset: offset
        )
        
        return mapToDomain(
            response: response,
            limit: limit,
            offset: offset
        )
    }
}
