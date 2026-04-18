//
//  FavoritesManager.swift
//  MovieApp
//
//  Created by siddhatech on 18/04/26.
//

import Foundation
import Combine

final class FavoritesManager: ObservableObject {
    static let shared = FavoritesManager()
    private let key = "favorite_movies"

    @Published private(set) var favorites: [Movie] = []

    private init() {
        load()
    }

    func isFavorite(_ movie: Movie) -> Bool {
        favorites.contains(where: { $0.id == movie.id })
    }

    func toggle(_ movie: Movie) {
        if isFavorite(movie) {
            favorites.removeAll { $0.id == movie.id }
        } else {
            favorites.append(movie)
        }
        save()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let saved = try? JSONDecoder().decode([Movie].self, from: data) else { return }
        favorites = saved
    }
}
