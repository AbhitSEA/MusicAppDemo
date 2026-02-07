//
//  GenreSectionViewModel.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//


import SwiftUI
import Combine

@MainActor
final class GenreSectionViewModel: ObservableObject {
    @Published var movies: [Movie] = []
    @Published var isLoading = false

    let genre: Genre
    private let api: TMDBServiceProtocol

    init(
        genre: Genre,
        api: TMDBServiceProtocol = DependencyManager.shared.resolve(TMDBServiceProtocol.self)
    ) {
        self.genre = genre
        self.api = api
    }

    func load() async {
        guard !isLoading, movies.isEmpty else { return }
        isLoading = true
        defer { isLoading = false }

        do {
            let res = try await api.moviesByGenre(genre.id)
            movies = res.results
        } catch {
            print("Genre \(genre.name) load error:", error)
        }
    }
}
