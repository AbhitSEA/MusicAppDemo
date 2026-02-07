//
//  TMDBService.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//

import Foundation

protocol TMDBServiceProtocol {
    func trending() async throws -> MovieResponse
    func topRated() async throws -> MovieResponse
    func popular() async throws -> MovieResponse
    func moviesByGenre(_ genreID: Int) async throws -> MovieResponse
    func genres() async throws -> GenreResponse
    func videos(for movieID: Int) async throws -> VideoResponse
    func fetchPage(listName: String, page: Int) async throws -> [Movie]  // <-- NEW

}


final class TMDBService: TMDBServiceProtocol {

    static let shared = TMDBService()

    private let apiKey  = "b191ed1a6ed63c2c3795c1feccf92fe8"
    fileprivate let baseURL = "https://api.themoviedb.org/3"

    private init() {}

    // MARK: - Generic Request

    private func fetch<T: Decodable>(_ url: String) async throws -> T {
        guard let endpoint = URL(string: url) else {
            throw URLError(.badURL)
        }

        let (data, _) = try await URLSession.shared.data(from: endpoint)

        // Debug log
        if let jsonString = String(data: data, encoding: .utf8) {
            print("🔵 RAW JSON RESPONSE for \(endpoint):\n\(jsonString)\n")
        }

        return try JSONDecoder().decode(T.self, from: data)
    }

    // MARK: - Endpoints

    func trending() async throws -> MovieResponse {
        try await fetch("\(baseURL)/trending/movie/day?api_key=\(apiKey)")
    }

    func topRated() async throws -> MovieResponse {
        try await fetch("\(baseURL)/movie/top_rated?api_key=\(apiKey)")
    }

    func popular() async throws -> MovieResponse {
        try await fetch("\(baseURL)/movie/popular?api_key=\(apiKey)")
    }

    func moviesByGenre(_ genreID: Int) async throws -> MovieResponse {
        try await fetch("\(baseURL)/discover/movie?api_key=\(apiKey)&with_genres=\(genreID)")
    }

    func genres() async throws -> GenreResponse {
        try await fetch("\(baseURL)/genre/movie/list?api_key=\(apiKey)")
    }

    func videos(for movieID: Int) async throws -> VideoResponse {
        try await fetch("\(baseURL)/movie/\(movieID)/videos?api_key=\(apiKey)")
    }
}

extension TMDBService {

    func fetchPage(listName: String, page: Int) async throws -> [Movie] {

        let endpoint: String

        switch listName {
        case "Popular":
            endpoint = "\(baseURL)/movie/popular?api_key=\(apiKey)&page=\(page)"
        case "Top Rated":
            endpoint = "\(baseURL)/movie/top_rated?api_key=\(apiKey)&page=\(page)"
        case "Trending":
            endpoint = "\(baseURL)/trending/movie/day?api_key=\(apiKey)&page=\(page)"
        default:
            endpoint = "\(baseURL)/movie/popular?api_key=\(apiKey)&page=\(page)"
        }

        let response: MovieResponse = try await fetch(endpoint)
        return response.results
    }
}
