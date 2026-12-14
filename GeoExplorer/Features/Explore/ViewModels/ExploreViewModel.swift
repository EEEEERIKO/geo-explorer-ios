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
    
    // Dependencies
    
    private let repository: any CityRepositoryProtocol
    
    // Sate
    
    private(set) var cities: [City] = []
    
    private(set) var isLoading = false
    private(set) var isLoadingPage = false
    
    private(set) var errorMessage: String?
    
    private(set) var currentOffset = 0
    private(set) var totalCount = 0
    
    
    //Pagination
    
    let pageSize = 20
    
    var canGoNext: Bool {
        nextOffset != nil
    }
    
    var canGoPrevious: Bool {
        currentOffset > 0
    }
    
    private var nextOffset: Int?
    
    // initialization
    
    init(repository: any CityRepositoryProtocol) {
        self.repository = repository
    }
    
    // public methods
    
    func loadInitialCities() async {
        
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        defer {
            isLoading = false
        }
        
        await fetchPage(offset: 0)
        
    }
    
    func loadNextPage() async {
        
        guard !isLoading,
              !isLoadingPage,
              let nextOffset
        else { return }
        
        await loadPage(at: nextOffset)
    }
    
    func loadPreviousPage() async {
        
        guard !isLoading, !isLoadingPage, canGoPrevious else {
            return
        }
        
        let previousOffset = max(0, currentOffset - pageSize)
        
        await loadPage(at: previousOffset)
    }
    
    //private methods
    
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
            let page = try await repository.fetchCities(
                limit: pageSize,
                offset: offset
            )
            
            cities = page.cities
            currentOffset = page.currentOffset
            totalCount = page.totalCount
            nextOffset = page.nextOffset
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
