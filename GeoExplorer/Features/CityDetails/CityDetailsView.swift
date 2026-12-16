//
//  CityDetailsView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import SwiftUI

struct CityDetailsView: View {
    
    @State private var viewModel: CityDetailsViewModel
    
    private let favoritesStore: FavoritesStore
    
    init(viewModel: CityDetailsViewModel, favoritesStore: FavoritesStore) {
        _viewModel = State(initialValue: viewModel)
        self.favoritesStore = favoritesStore
    }
    
    var body: some View {
        Group  {
            if viewModel.isLoading {
                ProgressView("Loading city details...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let errorMessage = viewModel.errorMessage {
                errorView(message: errorMessage)
            }else if let city = viewModel.city {
                cityContent(city)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle("City Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if let city = viewModel.city {
                    Button {
                        favoritesStore.toggleFavorites(city)
                    } label: {
                        Image(
                            systemName: favoritesStore.isFavorite(city)
                            ? "heart.fill"
                            : "heart"
                        )
                        .foregroundStyle(
                            favoritesStore.isFavorite(city)
                            ? .red
                            : .primary
                        )
                        .font(.title3)
                    }
                    .accessibilityLabel(
                        favoritesStore.isFavorite(city)
                        ? "Remove from favorites"
                        : "Add to favorites"
                    )
                }
            }
        }
        .task {
            await viewModel.loadCityDetails()
        }
    }
    
    // city content
    
    private func cityContent(_ city: City) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                
                //header
                VStack(alignment: .leading, spacing:12) {
                    Text(city.name)
                        .font(.largeTitle.bold())
                    
                    HStack(spacing: 8) {
                        Text(countryFlag(city.countryCode))
                            .font(.title2)
                        
                        Text(city.country ?? "Unknown country")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    
                    if let region = city.region {
                        Text(region)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                Divider()
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("General Information")
                        .font(.title3.bold())
                    
                    if let population = city.population {
                        informationRow(
                        title: "Population",
                            value: population.formatted()
                        )
                    }
                    
                    if let elevation = city.elevationMeters {
                        informationRow(
                        title: "Elevation",
                        value: "\(elevation.formatted()) m"
                        )
                    }
                    
                    if let timezone = city.timezone {
                        informationRow(
                        title: "Time Zone",
                            value: timezone
                        )
                    }
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 16) {
                    Text("Geographic Information")
                        .font(.title3.bold())
                    
                    if let latitude = city.latitude {
                        informationRow(
                            title: "Latitude",
                            value: latitude.formatted()
                            
                        )
                    }
                    
                    if let longitude = city.longitude {
                        informationRow(
                            title: "Longitude",
                            value: longitude.formatted()
                            
                        )
                    }
                }
            }
            .padding()
        }
    }
    
    // info row
    
    private func informationRow(
        title: String,
        value: String
    ) -> some View {
        HStack(alignment: .top) {
            Text(title)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
                .fontWeight(.medium)
        }
    }
    
    //country flag
    
    
    private func countryFlag(_ countryCode: String?) -> String {
        
        guard let countryCode, countryCode.count == 2 else {
            return "🌎"
        }
        
        let scalars = countryCode.uppercased().unicodeScalars.compactMap{
            UnicodeScalar(127397 + $0.value)
        }
        
        return String(String.UnicodeScalarView(scalars))
    }
    
    // error state
    
    private func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label (
                "Unable to load city",
                systemImage: "exclamationmark.triangle"
            )
        } description: {
            Text(message)
        } actions: {
            Button("Try again") {
                Task {
                    await viewModel.loadCityDetails()
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
}

