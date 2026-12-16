//
//  ExploreView.swift
//  GeoExplorer
//
//  Created by Erik Valencia Cardona on 14/12/26.
//

import SwiftUI

struct ExploreView: View {

    @State private var viewModel: ExploreViewModel
    @State private var favoritesStore: FavoritesStore
    @State private var searchText = ""

    private let makeCityDetailsViewModel: (Int) -> CityDetailsViewModel

    init(
        viewModel: ExploreViewModel,
        favoritesStore: FavoritesStore,
        makeCityDetailsViewModel: @escaping (Int) -> CityDetailsViewModel
    ) {
        _viewModel = State(initialValue: viewModel)
        _favoritesStore = State(initialValue: favoritesStore)
        self.makeCityDetailsViewModel = makeCityDetailsViewModel
    }

    // Pagination

    private var currentPage: Int {
        viewModel.currentOffset / viewModel.pageSize + 1
    }

    private var totalPages: Int {
        max(
            1,
            Int(ceil(
                Double(viewModel.totalCount) /
                Double(viewModel.pageSize)
            ))
        )
    }
    
    private var numberedCities: [(index: Int, city: City)] {
        viewModel.cities.enumerated().map { index, city in
            (index: index + 1, city: city)
        }
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                editorialHeader
                searchBar
                contentView
            }
            .background(Color(uiColor: .systemBackground))
            .toolbar(.hidden, for: .navigationBar)
            .task {
                await viewModel.loadInitialCities()
            }
        }
    }

    // MARK: - Editorial Header

    private var editorialHeader: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("GEOEXPLORER®")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.5)

                Spacer()

                Text("EXPLORE")
                    .font(.system(size: 10, weight: .medium))
                    .tracking(1)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 24)

            VStack(alignment: .leading, spacing: -5) {
                Text("EXPLORE")
                    .foregroundStyle(.primary)

                Text("THE WORLD.")
                    .italic()
                    .foregroundStyle(.blue)
            }
            .font(.system(size: 43, weight: .black))
            .tracking(-2)
            .lineLimit(1)
            .minimumScaleFactor(0.7)

            Text("DISCOVER PLACES, ONE CITY AT A TIME.")
                .font(.system(size: 9, weight: .semibold))
                .tracking(1.3)
                .foregroundStyle(.secondary)
                .padding(.top, 12)
        }
        .padding(.horizontal, 30)
        .padding(.top, 20)
        .padding(.bottom, 25)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // Search

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search cities...", text: $searchText)
                .textInputAutocapitalization(.words)
                .autocorrectionDisabled()
                .submitLabel(.search)
                .onSubmit {
                    applySearch()
                }

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                    applySearch()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .accessibilityLabel("Clear search")
            }

            Button {
                applySearch()
            } label: {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.blue)
            }
            .disabled(viewModel.isLoading || viewModel.isLoadingPage)
            .accessibilityLabel("Search cities")
        }
        .padding(15)
        .background(
            Color(uiColor: .secondarySystemBackground),
            in: RoundedRectangle(cornerRadius: 12)
        )
        .padding(.horizontal, 30)
        .padding(.bottom, 20)
    }

    private func applySearch() {
        let query = searchText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        let filters = CitySearchFilters(
            namePrefix: query.isEmpty ? nil : query,
            sortOption: .populationDescending
        )

        Task {
            await viewModel.searchCities(filters: filters)
        }
    }

    // Content

    @ViewBuilder
    private var contentView: some View {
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

    //  Cities List

    private var citiesList: some View {
        List {
            Section {
                ForEach(numberedCities, id: \.city.id) { item in
                    cityRow(item.city, number: item.index)
                }
            } header: {
                HStack {
                    Text(
                        searchText.isEmpty
                            ? "POPULAR CITIES"
                            : "SEARCH RESULTS"
                    )
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1.3)
                    .foregroundStyle(.primary)

                    Spacer()

                    Text("\(viewModel.totalCount.formatted()) PLACES")
                        .font(.system(size: 9, weight: .medium))
                        .tracking(0.8)
                        .foregroundStyle(.secondary)
                }
                .padding(.bottom, 8)
                .textCase(nil)
            } footer: {
                paginationControls
                    .padding(.top, 25)
                    .padding(.bottom, 30)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color(uiColor: .systemBackground))
    }

    // Pagination Controls

    private var paginationControls: some View {
        VStack(spacing: 14) {
            Rectangle()
                .fill(Color.primary.opacity(0.15))
                .frame(height: 1)

            HStack {
                Button {
                    Task {
                        await viewModel.loadPreviousPage()
                    }
                } label: {
                    HStack(spacing: 5) {
                        Image(systemName: "chevron.left")
                        Text("Previous")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(
                        viewModel.canGoPrevious ? .primary : .tertiary
                    )
                }
                .disabled(
                    !viewModel.canGoPrevious ||
                    viewModel.isLoadingPage
                )

                Spacer()

                VStack(spacing: 3) {
                    Text(
                        "\(currentPage.formatted()) / \(totalPages.formatted())"
                    )
                    .font(.system(size: 16, weight: .bold))
                    .monospacedDigit()
                    .foregroundStyle(.primary)

                    Text("PAGE")
                        .font(.system(size: 8, weight: .semibold))
                        .tracking(1.2)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Button {
                    Task {
                        await viewModel.loadNextPage()
                    }
                } label: {
                    HStack(spacing: 5) {
                        Text("Next")
                        Image(systemName: "chevron.right")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(
                        viewModel.canGoNext ? .primary : .tertiary
                    )
                }
                .disabled(
                    !viewModel.canGoNext ||
                    viewModel.isLoadingPage
                )
            }

            if viewModel.isLoadingPage {
                ProgressView("Loading cities...")
                    .font(.system(size: 11))
                    .padding(.top, 5)
            }
        }
        .padding(.horizontal, 5)
        .foregroundStyle(.primary)
    }

    // Loading

    private var loadingView: some View {
        VStack(spacing: 12) {
            ProgressView()

            Text("Discovering cities...")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // Empty State

    private var emptyView: some View {
        ContentUnavailableView(
            "No cities found",
            systemImage: "globe",
            description: Text("Try searching for another city.")
        )
    }

    // Error State

    private func errorView(message: String) -> some View {
        ContentUnavailableView {
            Label(
                "Something went wrong",
                systemImage: "exclamationmark.triangle"
            )
        } description: {
            Text(message)
        } actions: {
            Button("Try again") {
                Task {
                    await viewModel.loadInitialCities()
                }
            }
            .buttonStyle(.borderedProminent)
        }
    }
    
    private func cityRow(_ city: City, number: Int) -> some View {
        NavigationLink {
            CityDetailsView(
                viewModel: makeCityDetailsViewModel(city.id),
                favoritesStore: favoritesStore
            )
        } label: {
            CityRowView(
                city: city,
                number: number
            )
        }
        .buttonStyle(.plain)
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .listRowInsets(
            EdgeInsets(
                top: 12,
                leading: 30,
                bottom: 12,
                trailing: 30
            )
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            favoriteButton(for: city)
        }
    }
    
    private func favoriteButton(for city: City) -> some View {
        let isFavorite = favoritesStore.isFavorite(city)

        return Button {
            favoritesStore.toggleFavorites(city)
        } label: {
            Label(
                isFavorite ? "Remove" : "Favorite",
                systemImage: isFavorite ? "heart.slash" : "heart.fill"
            )
        }
        .tint(isFavorite ? .gray : .red)
    }
}
