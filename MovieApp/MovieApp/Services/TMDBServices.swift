//
//  TMDBServices.swift
//  MovieApp
//
//  Created by siddhatech on 18/04/26.
//

import Foundation

enum TMDbError: Error, LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case invalidResponse
    case apiError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .networkError(let e): return "Network error: \(e.localizedDescription)"
        case .decodingError(let e): return "Decoding error: \(e.localizedDescription)"
        case .invalidResponse: return "Invalid server response"
        case .apiError(let msg): return "API Error: \(msg)"
        }
    }
}

final class TMDbService {
    static let shared = TMDbService()
    private init() {}
    private let apiKey = "a6ade20febe5d18fac528dedc537fc07"
    private let baseURL = "https://api.themoviedb.org/3"
    private let session = URLSession.shared

    private func buildURL(_ path: String, queryItems: [URLQueryItem] = []) -> URL? {
        var components = URLComponents(string: "\(baseURL)\(path)")
        var items = [URLQueryItem(name: "api_key", value: apiKey)]
        items.append(contentsOf: queryItems)
        components?.queryItems = items
        return components?.url
    }

    private func fetch<T: Decodable>(_ url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw TMDbError.invalidResponse
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw TMDbError.decodingError(error)
        }
    }

    func fetchPopularMovies(page: Int = 1) async throws -> MovieResponse {
        guard let url = buildURL("/movie/popular", queryItems: [
            URLQueryItem(name: "page", value: "\(page)")
        ]) else { throw TMDbError.invalidURL }
        return try await fetch(url)
    }

    func fetchMovieDetail(id: Int) async throws -> MovieDetail {
        guard let url = buildURL("/movie/\(id)", queryItems: [
            URLQueryItem(name: "append_to_response", value: "credits")
        ]) else { throw TMDbError.invalidURL }
        return try await fetch(url)
    }

    func fetchVideos(movieId: Int) async throws -> VideoResponse {
        guard let url = buildURL("/movie/\(movieId)/videos") else {
            throw TMDbError.invalidURL
        }
        return try await fetch(url)
    }

    func searchMovies(query: String, page: Int = 1) async throws -> MovieResponse {
        guard let url = buildURL("/search/movie", queryItems: [
            URLQueryItem(name: "query", value: query),
            URLQueryItem(name: "page", value: "\(page)")
        ]) else { throw TMDbError.invalidURL }
        return try await fetch(url)
    }
}
