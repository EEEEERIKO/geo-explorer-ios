
import SwiftUI

struct ExploreView: View {


    @State private var viewModel: ExploreViewModel
    @State private var searchText = ""


    init(viewModel: ExploreViewModel) {
        _viewModel = State(initialValue: viewModel)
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
                    CityRowView(city: city)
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



    private var paginationControls: some View {
        VStack(spacing: 8) {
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
                    Label("Previous", systemImage: "chevron.left")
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

        return "\(start)–\(end) of \(viewModel.totalCount)"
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
