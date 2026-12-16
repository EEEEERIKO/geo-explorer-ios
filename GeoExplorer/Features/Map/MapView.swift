//
//  MapView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import SwiftUI
import MapKit

struct MapView: View {
    
    //dependencies
    
    @State private var viewModel: MapViewModel
    @State private var visibleRegion: MKCoordinateRegion?
    @State private var visiblePinIDs: Set<Int> = []
    @State private var pendingPinIDs: [Int] = []
    @State private var isAnimatingPins = false
  
    private let makeCityDetailsViewModel: (Int) -> CityDetailsViewModel
    private let favoritesStore: FavoritesStore
    
    // map state
    
    @State private var cameraPosition: MapCameraPosition = .automatic
    
    init(
        viewModel: MapViewModel,
        favoritesStore: FavoritesStore,
        makeCityDetailsViewModel: @escaping (Int) -> CityDetailsViewModel
    ) {
        _viewModel = State(initialValue: viewModel)
        self.favoritesStore = favoritesStore
        self.makeCityDetailsViewModel = makeCityDetailsViewModel
    }
    
    var body: some View {
        NavigationStack {
            cityMap
                .navigationTitle("Map")
                .navigationBarTitleDisplayMode(.inline)
                .navigationDestination(for: Int.self) { cityID in
                    CityDetailsView(
                        viewModel: makeCityDetailsViewModel(cityID),
                        favoritesStore: favoritesStore
                    )
                }
        }
    }
    // map
    
    
    private var cityMap: some View {
        Map(position: $cameraPosition) {
            ForEach(viewModel.cities) { city in
                if let latitude = city.latitude,
                   let longitude = city.longitude {

                    Annotation(
                        city.name,
                        coordinate: CLLocationCoordinate2D(
                            latitude: latitude,
                            longitude: longitude
                        ),
                        anchor: .bottom
                    ) {
                        NavigationLink(value: city.id) {
                            AnimatedMapPin(
                                isVisible: visiblePinIDs.contains(city.id)
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("View \(city.name) details")
                    }
                }
            }
        }
        .mapStyle(.standard)
        .task {
            enqueueNewPins()
        }
        .onChange(of: viewModel.cities.map(\.id)) { _, _ in
            enqueueNewPins()
        }
        .onMapCameraChange(frequency: .onEnd) { context in
            let region = context.region
            visibleRegion = region
            viewModel.loadCities(in: region)
        }
        .overlay(alignment: .top) {
            nearestCityCard
                .padding(.horizontal, 16)
                .padding(.top, 12)
        }
    }
    
    private var nearestCityCard: some View {
        Group {
            if let city = viewModel.nearestCity {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Label(
                            "CLOSEST CITY",
                            systemImage: "location.fill"
                        )
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(.secondary)

                        Spacer()

                        Image(systemName: "arrow.up.right")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(city.name)
                            .font(.title3.weight(.bold))
                            .foregroundStyle(.primary)

                        Text(
                            [city.region, city.country]
                                .compactMap { $0 }
                                .joined(separator: ", ")
                        )
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    }

                    Divider()

                    HStack {
                        Label(
                            formattedDistance(
                                viewModel.nearestCityDistance
                            ),
                            systemImage: "location"
                        )
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.secondary)

                        Spacer()

                        Text("View details")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.tint)
                    }
                }
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .strokeBorder(.white.opacity(0.25), lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.10), radius: 12, y: 4)
                .contentShape(RoundedRectangle(cornerRadius: 18))
                .onTapGesture {
                    // La navegación se implementará en el siguiente paso.
                }
            }
        }
    }
    
    private var emptyView: some View {
        ContentUnavailableView (
            "No location available",
            systemImage: "map",
            description: Text(
                "There are no cities with available coordinates."
            )
        )
    }
    
    private func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label(
                "Unable to load map",
                systemImage: "exclamationmark.triangle"
            )
        } description: {
            Text(message)
        } actions: {
            Button("Try again") {
                if let region = visibleRegion {
                    viewModel.loadCities(in: region)
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    @MainActor
    private func enqueueNewPins() {
        let newIDs = viewModel.cities
            .map(\.id)
            .filter {
                !visiblePinIDs.contains($0) &&
                !pendingPinIDs.contains($0)
            }

        pendingPinIDs.append(contentsOf: newIDs)

        guard !isAnimatingPins else { return }

        processNextPin()
    }

    @MainActor
    private func processNextPin() {
        guard !pendingPinIDs.isEmpty else {
            isAnimatingPins = false
            return
        }

        isAnimatingPins = true

        let cityID = pendingPinIDs.removeFirst()

        withAnimation(
            .spring(
                response: 0.45,
                dampingFraction: 0.45,
                blendDuration: 0
            )
        ) {
            visiblePinIDs.insert(cityID)
        }

        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(180))
            processNextPin()
        }
    }
}
private struct AnimatedMapPin: View {
    let isVisible: Bool

    @State private var scale: CGFloat = 0.1
    @State private var opacity: Double = 0

    var body: some View {
        Image(systemName: "mappin.circle.fill")
            .font(.title)
            .foregroundStyle(.red)
            .background(.white, in: Circle())
            .scaleEffect(scale, anchor: .bottom)
            .opacity(opacity)
            .onChange(of: isVisible) { _, visible in
                guard visible else { return }

                opacity = 1

                withAnimation(
                    .spring(
                        response: 0.45,
                        dampingFraction: 0.45,
                        blendDuration: 0
                    )
                ) {
                    scale = 1
                }
            }
    }
}


private func formattedDistance(
    _ distance: CLLocationDistance?
) -> String {
    guard let distance else {
        return "Distance unavailable"
    }

    if distance < 1000 {
        return "\(Int(distance.rounded())) m away"
    }

    return String(
        format: "%.1f km away",
        distance / 1000
    )
}
