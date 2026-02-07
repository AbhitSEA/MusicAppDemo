//
//  VideoPlayerServiceProtocol.swift
//  MovieApp
//
//  Created by Abhit on 27/11/25.
//


import Foundation

protocol VideoPlayerServiceProtocol {
    func makeEmbedURL(for key: String) -> URL?
}

final class VideoPlayerService: VideoPlayerServiceProtocol {
    func makeEmbedURL(for key: String) -> URL? {
        let urlString = "https://www.youtube.com/embed/\(key)?autoplay=1&mute=1&controls=0&playsinline=1"
        return URL(string: urlString)
    }
}
