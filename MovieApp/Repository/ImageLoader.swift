//
//  ImageLoader.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//


import UIKit

actor ImageLoader {
    static let shared = ImageLoader()
    private var cache: [URL: UIImage] = [:]

    func load(_ url: URL) async throws -> UIImage {
        if let cached = cache[url] { return cached }

        let (data, _) = try await URLSession.shared.data(from: url)
        guard let img = UIImage(data: data) else {
            throw URLError(.cannotDecodeContentData)
        }

        cache[url] = img
        return img
    }
}
