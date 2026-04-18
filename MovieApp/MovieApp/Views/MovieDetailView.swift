//
//  MovieDetailView.swift
//  MovieApp
//
//  Created by siddhatech on 18/04/26.
//
import SwiftUI

struct MovieDetailView: View {
    let movie: Movie
    @StateObject private var viewModel = DetailViewModel()
    @ObservedObject private var favoritesManager = FavoritesManager.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // MARK: - Trailer / Backdrop
                trailerSection

                // MARK: - Main Info
                VStack(alignment: .leading, spacing: 20) {
                    headerSection
                    statsSection
                    if let detail = viewModel.movieDetail {
                        overviewSection(detail: detail)
                        genreSection(detail: detail)
                        castSection(detail: detail)
                    }
                }
                .padding(16)
            }
        }
        .ignoresSafeArea(edges: .top)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding(8)
                        .background(.black.opacity(0.5))
                        .clipShape(Circle())
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                        favoritesManager.toggle(movie)
                    }
                } label: {
                    Image(systemName: favoritesManager.isFavorite(movie) ? "heart.fill" : "heart")
                        .font(.headline)
                        .foregroundColor(favoritesManager.isFavorite(movie) ? .red : .white)
                        .padding(8)
                        .background(.black.opacity(0.5))
                        .clipShape(Circle())
                }
            }
        }
        .task {
            await viewModel.fetchDetails(movieId: movie.id)
        }
    }

    // MARK: - Trailer Section
    @ViewBuilder
    private var trailerSection: some View {
        if let trailer = viewModel.trailer {
            TrailerPlayerView(video: trailer)
                .frame(height: 250)
                .clipShape(Rectangle())
        } else {
            MovieAsyncImage(url: movie.backdropURL ?? movie.posterURL, cornerRadius: 0, contentMode: .fill)
                .frame(maxWidth: .infinity)
                .frame(height: 250)
                .clipped()
                .overlay(
                    Group {
                        if viewModel.isLoading {
                            ProgressView()
                                .tint(.white)
                        } else if viewModel.videos.isEmpty && !viewModel.isLoading {
                            VStack(spacing: 6) {
                                Image(systemName: "play.slash.fill")
                                    .font(.title2)
                                    .foregroundColor(.white.opacity(0.7))
                                Text("No trailer available")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.7))
                            }
                        }
                    }
                )
                .overlay(Color.black.opacity(0.2))
        }
    }

    // MARK: - Header
    private var headerSection: some View {
        HStack(alignment: .top, spacing: 16) {
            MovieAsyncImage(url: movie.posterURL, cornerRadius: 10)
                .frame(width: 100, height: 150)
                .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                .offset(y: -40)
                .padding(.bottom, -40)

            VStack(alignment: .leading, spacing: 6) {
                Text(movie.title)
                    .font(.title3)
                    .fontWeight(.bold)
                    .lineLimit(3)

                if let tagline = viewModel.movieDetail?.tagline, !tagline.isEmpty {
                    Text(tagline)
                        .font(.caption)
                        .italic()
                        .foregroundColor(.secondary)
                }

                Text("Directed by \(viewModel.director)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.top, 8)
        }
    }

    // MARK: - Stats Row
    private var statsSection: some View {
        HStack(spacing: 0) {
            statItem(
                icon: "star.fill",
                iconColor: .yellow,
                value: movie.ratingFormatted,
                label: "Rating"
            )
            Divider().frame(height: 40)
            statItem(
                icon: "clock.fill",
                iconColor: .blue,
                value: viewModel.movieDetail?.durationFormatted ?? "...",
                label: "Duration"
            )
            Divider().frame(height: 40)
            statItem(
                icon: "calendar",
                iconColor: .green,
                value: movie.releaseYear,
                label: "Year"
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func statItem(icon: String, iconColor: Color, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .font(.subheadline)
            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Overview
    private func overviewSection(detail: MovieDetail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle("Overview")
            Text(detail.overview.isEmpty ? "No overview available." : detail.overview)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineSpacing(4)
        }
    }

    // MARK: - Genres
    private func genreSection(detail: MovieDetail) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Genres")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(detail.genres) { genre in
                        Text(genre.name)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(Color.accentColor.opacity(0.15))
                            .foregroundColor(.accentColor)
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    // MARK: - Cast
    private func castSection(detail: MovieDetail) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("Cast")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.topCast) { member in
                        CastMemberCard(member: member)
                    }
                }
            }
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.headline)
            .fontWeight(.bold)
    }
}

// MARK: - Cast Member Card
struct CastMemberCard: View {
    let member: CastMember

    var body: some View {
        VStack(spacing: 6) {
            MovieAsyncImage(url: member.profileURL, cornerRadius: 40)
                .frame(width: 70, height: 70)
                .clipShape(Circle())

            Text(member.name)
                .font(.caption2)
                .fontWeight(.semibold)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .frame(width: 70)

            Text(member.character)
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(1)
                .frame(width: 70)
        }
    }
}

