//
//  ExploreView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import SwiftUI

struct ExploreView: View {
    
    @State private var viewModel: ExploreViewModel
    
    init(viewModel: ExploreViewModel) {
        _viewModel = State(initialValue: viewModel)
    }
    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoading {
                    loadingView
                } else if let errorMessage = viewModel.errorMessage,
                          viewModel.cities.isEmpty {
                    errorView(message: errorMessage)
                } else if viewModel.cities.isEmpty {
                    emptyView
                } else {
                    citiesList
                }
            }
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.large)
            .task{
                await viewModel.loadInitialCities()
            }
        }
    }
    
    private var citiesList: some View {
        VStack(spacing:0) {
            
            List {
                Section {
                    ForEach(viewModel.cities) { city in
                        CityRowView(city: city)
                    }
                } header: {
                    Text("Discover cities")
                }
            }
            .listStyle(.insetGrouped)
            
            paginationControls
        }
    }
    
    //pagination
    
    private var paginationControls: some View {
        VStack(spacing: 12) {
            
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .multilineTextAlignment(.center)
            }
            
            HStack {
                Button {
                    Task {
                        await viewModel.loadPreviousPage()
                    }
                } label: {
                    Label("Prevous", systemImage: "chevron.left")
                }
                .disabled(
                    !viewModel.canGoPrevious ||
                    viewModel.isLoadingPage
                )
                
                Spacer()
                
                Text(pageInformation)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                Button {
                    Task {
                        await viewModel.loadNextPage()
                    }
                } label: {
                    Label("Next", systemImage: "chevron.right")
                        .labelStyle(.titleAndIcon)
                }
                .disabled(
                    !viewModel.canGoNext ||
                    viewModel.isLoadingPage
                )
                
            }
            
            if viewModel.isLoadingPage {
                ProgressView()
                    .controlSize(.small)
            }
        }
        .padding()
        .background(.bar)
    }
    
    
    private var pageInformation: String {
        let start = viewModel.currentOffset + 1
        let end = min(
            viewModel.currentOffset + viewModel.cities.count,
            viewModel.totalCount
        )
        
        return "\(start)-\(end) of \(viewModel.totalCount)"
    }
    
    //loading
    private var loadingView: some View {
        ProgressView("Loading cities...")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    //emptyView
    private var emptyView: some View {
        ContentUnavailableView(
            "No cities found",
            systemImage: "globe",
            description: Text("There are no citeis availabel at the moment.")
        )
    }
    
    // error state
    private func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label("Something went wrong", systemImage:
            "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            Button("try again") {
                Task {
                    await viewModel.loadInitialCities()
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}
