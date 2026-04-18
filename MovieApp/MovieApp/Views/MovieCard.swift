//
//  MovieCard.swift
//  MovieApp
//
//  Created by siddhatech on 18/04/26.
//

import SwiftUI

struct MovieCard: View {
    let movie: Movie
    @ObservedObject var favoritesManager = FavoritesManager.shared

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Poster
            MovieAsyncImage(url: movie.posterURL, cornerRadius: 10)
                .frame(width: 90, height: 135)
                .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)

            // Info
            VStack(alignment: .leading, spacing: 6) {
                Text(movie.title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .lineLimit(2)

                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text(movie.releaseYear)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.caption2)
                        .foregroundColor(.yellow)
                    Text(movie.ratingFormatted)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    Text("/ 10")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                Text(movie.overview)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                    .padding(.top, 2)

                Spacer()
            }
            .padding(.vertical, 8)

            Spacer()

            // Favorite Button
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    favoritesManager.toggle(movie)
                }
            } label: {
                Image(systemName: favoritesManager.isFavorite(movie) ? "heart.fill" : "heart")
                    .font(.title3)
                    .foregroundColor(favoritesManager.isFavorite(movie) ? .red : .gray)
                    .padding(8)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
