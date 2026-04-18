//
//  HomeViewModel.swift
//  MovieApp
//
//  Created by siddhatech on 18/04/26.
//

import Foundation
import Combine

@MainActor
final class HomeViewModel: ObservableObject {

    @Published var movies: [Movie] = []
    @Published var searchResults: [Movie] = []
    @Published var isLoading = false
    @Published var isLoadingMore = false
    @Published var errorMessage: String?
    @Published var searchText = ""
    @Published var isSearching = false

    private var currentPage = 1
    private var totalPages = 1
    private var searchPage = 1
    private var searchTotalPages = 1
    private var searchTask: Task<Void, Never>?
    private var cancellables = Set<AnyCancellable>()

    var displayedMovies: [Movie] {
        isSearching && !searchText.isEmpty ? searchResults : movies
    }

    var canLoadMore: Bool {
        if isSearching && !searchText.isEmpty {
            return searchPage < searchTotalPages
        }
        return currentPage < totalPages
    }

    init() {
        setupSearch()
    }

    private func setupSearch() {
        $searchText
            .debounce(for: .milliseconds(400), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] query in
                guard let self else { return }
                if query.isEmpty {
                    self.isSearching = false
                    self.searchResults = []
                } else {
                    self.isSearching = true
                    self.searchPage = 1
                    self.searchResults = []
                    self.performSearch(query: query, reset: true)
                }
            }
            .store(in: &cancellables)
    }

    // MARK: - Fetch Popular
    func fetchPopularMovies() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        do {
            let response = try await TMDbService.shared.fetchPopularMovies(page: 1)
            movies = response.results
            currentPage = 1
            totalPages = response.totalPages
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func loadMoreIfNeeded(currentItem: Movie) async {
        guard canLoadMore, !isLoadingMore else { return }
        let list = displayedMovies
        guard let index = list.firstIndex(where: { $0.id == currentItem.id }),
              index >= list.count - 4 else { return }

        isLoadingMore = true
        do {
            if isSearching && !searchText.isEmpty {
                searchPage += 1
                let response = try await TMDbService.shared.searchMovies(query: searchText, page: searchPage)
                searchResults.append(contentsOf: response.results)
                searchTotalPages = response.totalPages
            } else {
                currentPage += 1
                let response = try await TMDbService.shared.fetchPopularMovies(page: currentPage)
                movies.append(contentsOf: response.results)
                totalPages = response.totalPages
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoadingMore = false
    }

    // MARK: - Search
    private func performSearch(query: String, reset: Bool) {
        searchTask?.cancel()
        searchTask = Task {
            isLoading = true
            do {
                let response = try await TMDbService.shared.searchMovies(query: query, page: searchPage)
                if !Task.isCancelled {
                    if reset {
                        searchResults = response.results
                    } else {
                        searchResults.append(contentsOf: response.results)
                    }
                    searchTotalPages = response.totalPages
                }
            } catch {
                if !Task.isCancelled {
                    errorMessage = error.localizedDescription
                }
            }
            isLoading = false
        }
    }
}
