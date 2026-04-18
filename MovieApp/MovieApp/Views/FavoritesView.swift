//
//  FavoritesView.swift
//  MovieApp
//
//  Created by siddhatech on 18/04/26.
//

import SwiftUI

struct FavoritesView: View {
    @ObservedObject private var favoritesManager = FavoritesManager.shared

    var body: some View {
        Group {
            if favoritesManager.favorites.isEmpty {
                emptyView
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        HStack(spacing: 8) {
                            Image(systemName: "heart.fill")
                                .foregroundColor(.red)
                            Text("Your Favorites")
                                .font(.title3)
                                .fontWeight(.bold)
                            Spacer()
                            Text("\(favoritesManager.favorites.count) movies")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.top, 8)
                        .padding(.bottom, 4)

                        ForEach(favoritesManager.favorites) { movie in
                            NavigationLink(destination: MovieDetailView(movie: movie)) {
                                MovieCard(movie: movie)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                }
            }
        }
        .navigationTitle("Favorites")
        .navigationBarTitleDisplayMode(.large)
    }

    private var emptyView: some View {
        VStack(spacing: 20) {
            Image(systemName: "heart.slash.fill")
                .font(.system(size: 70))
                .foregroundColor(.secondary.opacity(0.5))

            VStack(spacing: 8) {
                Text("No Favorites Yet")
                    .font(.title2)
                    .fontWeight(.bold)

                Text("Tap the heart icon on any movie\nto add it to your favorites.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}
