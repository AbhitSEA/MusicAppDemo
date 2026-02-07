//
//  MovieListResponse.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//


import Foundation

struct MovieResponse: Decodable {
    let page: Int
    let results: [Movie]
    let totalPages: Int
    let totalResults: Int

    enum CodingKeys: String, CodingKey {
        case page
        case results
        case totalPages     = "total_pages"
        case totalResults   = "total_results"
    }
}

struct Movie: Identifiable, Decodable {
    let id: Int
    let title: String
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let voteAverage: Double?
    let voteCount: Int?
    let releaseDate: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case overview
        case posterPath    = "poster_path"
        case backdropPath  = "backdrop_path"
        case voteAverage   = "vote_average"
        case voteCount     = "vote_count"
        case releaseDate   = "release_date"
    }

    // MARK: - Convenience URLs

    private var imageBaseURL: String { "https://image.tmdb.org/t/p/w500" }

    var posterURL: URL? {
        guard let path = posterPath else { return nil }
        return URL(string: imageBaseURL + path)
    }

    var backdropURL: URL? {
        guard let path = backdropPath else { return nil }
        return URL(string: imageBaseURL + path)
    }
}


//extension Movie {
//
//    var trailerURL: URL? {
//        guard let vids = Self.trailersCache[id], !vids.isEmpty else { return nil }
//
//        if let t = vids.first(where: { $0.site == "YouTube" && $0.type == "Trailer" && $0.official }) {
//            return URL(string: "https://www.youtube.com/watch?v=\(t.key)")
//        }
//
//        // 2. Else any official YouTube video
//        if let t = vids.first(where: { $0.site == "YouTube" && $0.official }) {
//            return URL(string: "https://www.youtube.com/watch?v=\(t.key)")
//        }
//
//        // 3. Else any YouTube video
//        if let t = vids.first(where: { $0.site == "YouTube" }) {
//            return URL(string: "https://www.youtube.com/watch?v=\(t.key)")
//        }
//
//        return nil
//    }
//
//    // cache populated at fetch time
//    static var trailersCache: [Int: [VideoResponse]] = [:]
//}
