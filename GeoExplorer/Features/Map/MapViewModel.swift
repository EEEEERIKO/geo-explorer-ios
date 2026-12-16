//
//  MapViewModel.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 15/12/26.
//

import Foundation
import Observation
import MapKit

@Observable
@MainActor
final class MapViewModel {
    
    private let repository: any CityRepositoryProtocol
    private let maximumCachedCities = 100
    private var lastSearchedCenter: CLLocationCoordinate2D?
    private let minimumSearchDistance: CLLocationDistance = 20_000
    
    private(set) var cities: [City] = []
    private(set) var isLoading = false
    private(set) var errorMessage: String?
    
    private var searchTask: Task<Void, Never>?
    private var currentRequestID = UUID()
    
    private let pageSize = 10
    private let searchDelay: Duration = .milliseconds(700)
    
    private(set) var currentRegion: MKCoordinateRegion?
    private(set) var nearestCity: City?
    private(set) var nearestCityDistance: CLLocationDistance?
    
    //temporary
    private(set) var debugMessage = ""
    
    init(repository: any CityRepositoryProtocol) {
        self.repository = repository
    }
    
    func loadCities(in region: MKCoordinateRegion) {
        
        currentRegion = region
        updateNearestCity()
        
        guard shouldSearchNewLocation(region) else {
            return
        }

        
        searchTask?.cancel()

        let requestID = UUID()
        
        
        currentRequestID = requestID
        
        
        searchTask = Task { [weak self] in
            guard let self else { return }

            do {
                try await Task.sleep(for: searchDelay)
            } catch {
                return
            }

            guard !Task.isCancelled,
                  currentRequestID == requestID else {
                return
            }

            isLoading = true
            errorMessage = nil

            defer {
                if currentRequestID == requestID {
                    isLoading = false
                }
            }

            do {
                let calculatedRadius = calculateSearchRadius(for: region)
                let radius = min(calculatedRadius, 100)

                debugMessage = """
                Searching...
                Radius: \(radius) km
                Center: \(region.center.latitude), \(region.center.longitude)
                Latitude span: \(region.span.latitudeDelta)
                Longitude span: \(region.span.longitudeDelta)
                """

                let page = try await repository.fetchNearbyCities(
                    latitude: region.center.latitude,
                    longitude: region.center.longitude,
                    radius: radius,
                    limit: pageSize,
                    offset: 0
                )

                let apiCities = page.cities

                let filteredCities = filterCities(
                    apiCities,
                    inside: region
                )

                let sortedCities = sortCitiesByDistance(
                    filteredCities,
                    from: region.center
                )

                debugMessage = """
                API cities: \(apiCities.count)
                Visible cities: \(filteredCities.count)
                Radius: \(radius) km
                Center: \(region.center.latitude), \(region.center.longitude)
                Latitude span: \(region.span.latitudeDelta)
                Longitude span: \(region.span.longitudeDelta)
                """

                updateCachedCities(
                    with: sortedCities,
                    visibleRegion: region
                )
                updateNearestCity()
                
                lastSearchedCenter = region.center


            } catch {
                guard !Task.isCancelled,
                      currentRequestID == requestID else {
                    return
                }

                errorMessage = error.localizedDescription
                debugMessage = "Request failed: \(error.localizedDescription)"
            }
        }
    }
    
    private func updateNearestCity() {
        guard let region = currentRegion else {
            nearestCity = nil
            nearestCityDistance = nil
            return
        }

        let center = CLLocation(
            latitude: region.center.latitude,
            longitude: region.center.longitude
        )

        let citiesWithCoordinates = cities.filter {
            $0.latitude != nil && $0.longitude != nil
        }

        guard let closestCity = sortCitiesByDistance(
            citiesWithCoordinates,
            from: region.center
        ).first,
        let latitude = closestCity.latitude,
        let longitude = closestCity.longitude else {
            nearestCity = nil
            nearestCityDistance = nil
            return
        }

        let location = CLLocation(
            latitude: latitude,
            longitude: longitude
        )

        nearestCity = closestCity
        nearestCityDistance = center.distance(from: location)
    }
    
    private func calculateSearchRadius(
        for region: MKCoordinateRegion
    ) -> Int {
        let center = CLLocation(
            latitude: region.center.latitude,
            longitude: region.center.longitude
        )
        
        let northEast = CLLocation(
            latitude: region.center.latitude + region.span.latitudeDelta / 2,
            longitude: region.center.longitude + region.span.longitudeDelta / 2
        )
        
        let southWest = CLLocation(
            latitude: region.center.latitude - region.span.latitudeDelta / 2,
            longitude: region.center.longitude - region.span.longitudeDelta / 2
        )
        
        let northEastDistance = center.distance(from: northEast)
        let southWestDistance = center.distance(from: southWest)
        
        let radiusInKilometers = max(
            northEastDistance,
            southWestDistance
        ) / 1000
        return max(1, Int(ceil(radiusInKilometers)))
    }
    
    private func filterCities(
        _ cities: [City],
        inside region: MKCoordinateRegion
    ) -> [City] {
        
        let minimumLatitude =
        region.center.latitude - region.span.latitudeDelta / 2
        
        let maximumLatitude =
        region.center.latitude + region.span.latitudeDelta / 2
        
        let minimumLongitude =
        region.center.longitude - region.span.longitudeDelta / 2
        
        let maximumLongitude =
        region.center.longitude + region.span.longitudeDelta / 2
        
        return cities.filter { city in
            guard let latitude = city.latitude,
                  let longitude = city.longitude else
            { return false }
            
            return latitude >= minimumLatitude &&
            latitude <= maximumLatitude &&
            longitude >= minimumLongitude &&
            longitude <= maximumLongitude
        }
    }
    
    private func sortCitiesByDistance(
        _ cities: [City],
        from coordinate: CLLocationCoordinate2D
    ) -> [City] {
        cities.sorted { first, second in
            guard
                let firstLatitude = first.latitude,
                let firstLongitude = first.longitude,
                let secondLatitude = second.latitude,
                let secondLongitude = second.longitude
            else {
                return false
            }

            let firstLocation = CLLocation(
                latitude: firstLatitude,
                longitude: firstLongitude
            )

            let secondLocation = CLLocation(
                latitude: secondLatitude,
                longitude: secondLongitude
            )

            let center = CLLocation(
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            )

            return center.distance(from: firstLocation) <
                   center.distance(from: secondLocation)
        }
    }
    
    private func updateCachedCities(
        with newCities: [City],
        visibleRegion: MKCoordinateRegion
    ) {
        var citiesByID = Dictionary(
            uniqueKeysWithValues: cities.map { ($0.id, $0) }
        )

        for city in newCities {
            citiesByID[city.id] = city
        }

        let allCities = Array(citiesByID.values)

        let visibleCities = filterCities(
            allCities,
            inside: visibleRegion
        )

        let otherCities = allCities.filter { city in
            !visibleCities.contains { $0.id == city.id }
        }

        cities = Array(
            (visibleCities + otherCities)
                .prefix(maximumCachedCities)
        )
    }
    
    private func shouldSearchCities(
        in region: MKCoordinateRegion
    ) -> Bool {
        region.span.latitudeDelta <= 5 &&
        region.span.longitudeDelta <= 5
    }
    
    private func shouldSearchNewLocation(
        _ region: MKCoordinateRegion
    ) -> Bool {
        guard shouldSearchCities(in: region) else {
            return false
        }

        guard let lastSearchedCenter else {
            return true
        }

        let previousLocation = CLLocation(
            latitude: lastSearchedCenter.latitude,
            longitude: lastSearchedCenter.longitude
        )

        let newLocation = CLLocation(
            latitude: region.center.latitude,
            longitude: region.center.longitude
        )

        return previousLocation.distance(from: newLocation) >= minimumSearchDistance
    }
}
