//
//  GenreResponse.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//


struct GenreResponse: Codable {
    let genres: [Genre]
}

struct Genre: Codable, Identifiable {
    let id: Int
    let name: String
}
