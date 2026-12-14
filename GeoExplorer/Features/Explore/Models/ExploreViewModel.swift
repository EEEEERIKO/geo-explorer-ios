//
//  ExploreViewModel.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import Foundation
import Observation

@Observable
@MainActor
final class ExploreViewModel {

    // MARK: - Dependencies

    private let repository: any CityRepositoryProtocol

    // MARK: - State

    private(set) var cities: [City] = []
    private(set) var isLoading = false
    private(set) var isLoadingPage = false
    private(set) var errorMessage: String?
    private(set) var currentOffset = 0
    private(set) var totalCount = 0

    // MARK: - Search

    private(set) var searchFilters = CitySearchFilters(
        sortOption: .populationDescending
    )

    // MARK: - Pagination

    let pageSize = 10

    private var nextOffset: Int?
    private var previousOffset: Int?

    var canGoNext: Bool {
        nextOffset != nil
    }

    var canGoPrevious: Bool {
        previousOffset != nil
    }

    // MARK: - Initialization

    init(repository: any CityRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Public Methods

    func loadInitialCities() async {
        guard !isLoading, !isLoadingPage else { return }

        isLoading = true
        errorMessage = nil

        defer {
            isLoading = false
        }

        await fetchPage(offset: 0)
    }

    func searchCities(filters: CitySearchFilters) async {
        guard !isLoading, !isLoadingPage else { return }

        searchFilters = filters

        cities = []
        currentOffset = 0
        totalCount = 0
        nextOffset = nil
        previousOffset = nil
        errorMessage = nil

        isLoading = true

        defer {
            isLoading = false
        }

        await fetchPage(offset: 0)
    }

    func loadNextPage() async {
        guard
            !isLoading,
            !isLoadingPage,
            let nextOffset
        else {
            return
        }

        await loadPage(at: nextOffset)
    }

    func loadPreviousPage() async {
        guard
            !isLoading,
            !isLoadingPage,
            let previousOffset
        else {
            return
        }

        await loadPage(at: previousOffset)
    }

    // MARK: - Private Methods

    private func loadPage(at offset: Int) async {
        isLoadingPage = true
        errorMessage = nil

        defer {
            isLoadingPage = false
        }

        await fetchPage(offset: offset)
    }

    
    private func fetchPage(offset: Int) async {
        do {
            let page = try await repository.searchCities(
                filters: searchFilters,
                limit: pageSize,
                offset: offset
            )

            if offset == 0 {
                cities = page.cities
            } else {
                let existingIDs = Set(cities.map(\.id))

                let newCities = page.cities.filter {
                    !existingIDs.contains($0.id)
                }

                cities.append(contentsOf: newCities)
            }

            currentOffset = page.currentOffset
            totalCount = page.totalCount
            nextOffset = page.nextOffset
            previousOffset = page.previousOffset

        } catch {
            errorMessage = error.localizedDescription
        }
    }

}
