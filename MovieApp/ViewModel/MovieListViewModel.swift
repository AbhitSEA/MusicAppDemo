//
//  MovieListViewModel.swift
//  MovieApp
//
//  Created by Abhit on 27/11/25.
//


import Foundation
import Combine

@MainActor
final class MovieListViewModel: ObservableObject {

    @Published var trending: [Movie] = []
    @Published var popular: [Movie] = []
    @Published var topRated: [Movie] = []
    @Published var genres: [Genre] = []

    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let api: TMDBServiceProtocol

    init(api: TMDBServiceProtocol) {
        self.api = api
    }

    func loadAll() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        do {
            async let trendingReq = api.trending()
            async let popularReq  = api.popular()
            async let topReq      = api.topRated()
            async let genreReq    = api.genres()

            let trendingRes = try await trendingReq
            let popularRes  = try await popularReq
            let topRes      = try await topReq
            let genreRes    = try await genreReq

            trending = trendingRes.results
            popular  = popularRes.results
            topRated = topRes.results
            genres   = genreRes.genres
        } catch {
            print("Load error:", error)
            errorMessage = "Failed to load data"
        }

        isLoading = false
    }
}
