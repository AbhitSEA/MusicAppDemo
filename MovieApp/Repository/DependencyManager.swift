import Foundation

protocol TrailerServiceProtocol {
    /// Returns a YouTube key for the best trailer found for this movie, or nil.
    func fetchTrailerKey(for movieID: Int) async throws -> String?
}

final class TrailerService: TrailerServiceProtocol {

    private let api: TMDBServiceProtocol

    init(api: TMDBServiceProtocol) {
        self.api = api
    }

    func fetchTrailerKey(for movieID: Int) async throws -> String? {
        let response = try await api.videos(for: movieID)
        let videos   = response.results

        // 1. Official YouTube Trailer
        if let trailer = videos.first(where: { $0.site == "YouTube" && $0.type == "Trailer" && ($0.official ?? false) }) {
            return trailer.key
        }

        // 2. Any YouTube Trailer
        if let trailer = videos.first(where: { $0.site == "YouTube" && $0.type == "Trailer" }) {
            return trailer.key
        }

        // 3. Any official YouTube video
        if let clip = videos.first(where: { $0.site == "YouTube" && ($0.official ?? false) }) {
            return clip.key
        }

        // 4. Any YouTube video
        if let clip = videos.first(where: { $0.site == "YouTube" }) {
            return clip.key
        }

        return nil
    }
}
//
//  DependencyManager.swift
//  MovieApp
//
//  Created by Abhit on 27/11/25.
//


import Swinject

final class DependencyManager {
    static let shared = DependencyManager()

    let container: Container

    private init() {
        container = Container()
        registerServices()
        registerManagers()
        registerViewModels()
    }

    // MARK: - Registration

    private func registerServices() {
        container.register(TMDBServiceProtocol.self) { _ in
            TMDBService.shared
        }
        .inObjectScope(.container)

        container.register(TrailerServiceProtocol.self) { r in
            TrailerService(api: r.resolve(TMDBServiceProtocol.self)!)
        }
        .inObjectScope(.container)
        
        container.register(YouTubePreviewManager.self) { r in
            YouTubePreviewManager(api: r.resolve(TMDBServiceProtocol.self)!)
        }.inObjectScope(.container)

        container.register(VideoPlayerServiceProtocol.self) { _ in
            VideoPlayerService()
        }
        .inObjectScope(.container)
    }

    private func registerManagers() {
        container.register(PreviewManager.self) { r in
            PreviewManager(
                trailerService: r.resolve(TrailerServiceProtocol.self)!,
                videoPlayer: r.resolve(VideoPlayerServiceProtocol.self)!
            )
        }
        .inObjectScope(.container) // one shared instance
    }

    private func registerViewModels() {
        container.register(MovieListViewModel.self) { r in
            MovieListViewModel(api: r.resolve(TMDBServiceProtocol.self)!)
        }
        .inObjectScope(.container)
    }

    // MARK: - Resolve helper

    func resolve<T>(_ type: T.Type) -> T {
        guard let service = container.resolve(T.self) else {
            fatalError("DependencyManager: Failed to resolve \(T.self)")
        }
        return service
    }
}
