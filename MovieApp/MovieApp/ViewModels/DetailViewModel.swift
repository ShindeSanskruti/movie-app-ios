//
//  DetailViewModel.swift
//  MovieApp
//
//  Created by siddhatech on 18/04/26.
//

import Foundation
import SwiftUI
import Combine

@MainActor
final class DetailViewModel: ObservableObject {
    @Published var movieDetail: MovieDetail?
    @Published var videos: [Video] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    var trailer: Video? {
        videos.first(where: { $0.type == "Trailer" && $0.site == "YouTube" })
            ?? videos.first(where: { $0.site == "YouTube" })
    }

    var topCast: [CastMember] {
        Array((movieDetail?.credits?.cast ?? []).prefix(10))
    }

    var director: String {
        movieDetail?.credits?.crew.first(where: { $0.job == "Director" })?.name ?? "N/A"
    }

    func fetchDetails(movieId: Int) async {
        isLoading = true
        errorMessage = nil
        async let detailTask = TMDbService.shared.fetchMovieDetail(id: movieId)
        async let videosTask = TMDbService.shared.fetchVideos(movieId: movieId)
        do {
            let (detail, videoResponse) = try await (detailTask, videosTask)
            movieDetail = detail
            videos = videoResponse.results
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
}
