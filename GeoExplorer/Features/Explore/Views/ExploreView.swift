
import SwiftUI

struct ExploreView: View {


    @State private var viewModel: ExploreViewModel
    @State private var searchText = ""
    
    private let makeCityDetailsViewModel: (Int) -> CityDetailsViewModel


    init(
        viewModel: ExploreViewModel,
        makeCityDetailsViewModel: @escaping (Int) -> CityDetailsViewModel
    ) {
        _viewModel = State(initialValue: viewModel)
        self.makeCityDetailsViewModel = makeCityDetailsViewModel
    }


    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                searchBar

                contentView
            }
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await viewModel.loadInitialCities()
            }
        }
    }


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
                    .foregroundStyle(.tint)
            }
            .disabled(viewModel.isLoading || viewModel.isLoadingPage)
            .accessibilityLabel("Search cities")
        }
        .padding(14)
        .background(
            Color.secondary.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 14)
        )
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }

    private func applySearch() {
        let filters = CitySearchFilters(
            namePrefix: searchText.trimmingCharacters(
                in: .whitespacesAndNewlines
            ).isEmpty ? nil : searchText,
            sortOption: .populationDescending
        )

        Task {
            await viewModel.searchCities(filters: filters)
        }
    }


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


    
    private var citiesList: some View {
        List {
            Section {
                ForEach(viewModel.cities) { city in
                    NavigationLink {
                        CityDetailsView(
                            viewModel: makeCityDetailsViewModel(city.id)
                        )
                    } label: {
                        CityRowView(city: city)
                    }
                    .buttonStyle(.plain)
                    .onAppear {
                        loadMoreIfNeeded(currentCity: city)
                    }
                }

                loadingMoreIndicator

            } header: {
                HStack {
                    Text(
                        searchText.isEmpty
                            ? "Popular cities"
                            : "Search results"
                    )

                    Spacer()

                    Text("\(viewModel.totalCount.formatted()) cities")
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func loadMoreIfNeeded(currentCity: City) {
        guard
            currentCity.id == viewModel.cities.last?.id,
            viewModel.canGoNext,
            !viewModel.isLoadingPage
        else {
            return
        }

        Task {
            await viewModel.loadNextPage()
        }
    }

    @ViewBuilder
    private var loadingMoreIndicator: some View {
        if viewModel.isLoadingPage {
            HStack {
                Spacer()
                ProgressView("Loading more cities...")
                Spacer()
            }
            .padding(.vertical, 16)
            .listRowSeparator(.hidden)
        }
    }


    private var loadingView: some View {
        ProgressView("Discovering cities...")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }


    private var emptyView: some View {
        ContentUnavailableView(
            "No cities found",
            systemImage: "globe",
            description: Text(
                "Try searching for another city."
            )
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
}


