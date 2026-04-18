//
//  HomeView.swift
//  MovieApp
//
//  Created by siddhatech on 18/04/26.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @ObservedObject private var favoritesManager = FavoritesManager.shared
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                moviesListView
                    .navigationTitle("Movies")
                    .navigationBarTitleDisplayMode(.large)
                    .searchable(text: $viewModel.searchText, prompt: "Search movies...")
            }
            .tabItem {
                Label("Movies", systemImage: "film")
            }
            .tag(0)

            NavigationStack {
                FavoritesView()
            }
            .tabItem {
                Label("Favorites", systemImage: "heart.fill")
            }
            .badge(favoritesManager.favorites.count > 0 ? favoritesManager.favorites.count : 0)
            .tag(1)
        }
        .task {
            await viewModel.fetchPopularMovies()
        }
    }
    @ViewBuilder
    private var moviesListView: some View {
        Group {
            if viewModel.isLoading && viewModel.displayedMovies.isEmpty {
                loadingView
            } else if let error = viewModel.errorMessage, viewModel.displayedMovies.isEmpty {
                errorView(message: error)
            } else if viewModel.displayedMovies.isEmpty && !viewModel.searchText.isEmpty {
                emptySearchView
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        // Section Header
                        if !viewModel.isSearching || viewModel.searchText.isEmpty {
                            sectionHeader("Popular Movies", icon: "flame.fill", color: .orange)
                        } else {
                            sectionHeader("Search Results", icon: "magnifyingglass", color: .blue)
                        }

                        ForEach(viewModel.displayedMovies) { movie in
                            NavigationLink(destination: MovieDetailView(movie: movie)) {
                                MovieCard(movie: movie)
                            }
                            .buttonStyle(.plain)
                            .task {
                                await viewModel.loadMoreIfNeeded(currentItem: movie)
                            }
                        }

                        if viewModel.isLoadingMore {
                            ProgressView()
                                .padding()
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
                .refreshable {
                    await viewModel.fetchPopularMovies()
                }
            }
        }
    }

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.5)
            Text("Loading movies...")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptySearchView: some View {
        VStack(spacing: 16) {
            Image(systemName: "film.slash")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            Text("No movies found")
                .font(.headline)
            Text("Try a different search term")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            Text("Something went wrong")
                .font(.headline)
            Text(message)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            Button("Retry") {
                Task { await viewModel.fetchPopularMovies() }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func sectionHeader(_ title: String, icon: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
            Text(title)
                .font(.title3)
                .fontWeight(.bold)
            Spacer()
        }
        .padding(.top, 8)
        .padding(.bottom, 4)
    }
}
