//
//  PreviewManager.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//


import SwiftUI
import Combine

@MainActor
final class PreviewManager: ObservableObject {

    /// Whether a preview is currently visible.
    @Published var isShowing: Bool = false

    /// The trailer URL to show (YouTube embed).
    @Published var trailerURL: URL?

    /// The frame of the cell that triggered the preview (used for 16:9 overlay near cell).
    @Published var sourceFrame: CGRect = .zero

    private let trailerService: TrailerServiceProtocol
    private let videoPlayer: VideoPlayerServiceProtocol

    private var autoCloseTask: Task<Void, Never>?

    init(trailerService: TrailerServiceProtocol, videoPlayer: VideoPlayerServiceProtocol) {
        self.trailerService = trailerService
        self.videoPlayer = videoPlayer
    }

    /// Start a preview for given movie and cell frame.
    func startPreview(movieID: Int, sourceFrame: CGRect) async {
        // Cancel previous timer
        autoCloseTask?.cancel()

        do {
            guard let key = try await trailerService.fetchTrailerKey(for: movieID),
                  let url = videoPlayer.makeEmbedURL(for: key)
            else {
                print("❌ No trailer available for movie id \(movieID)")
                return
            }

            self.trailerURL = url
            self.sourceFrame = sourceFrame
            self.isShowing = true

            // Auto close after 20s
            autoCloseTask = Task {
                try? await Task.sleep(nanoseconds: 20_000_000_000)
                await MainActor.run { self.stopPreview() }
            }

        } catch {
            print("Preview error:", error)
        }
    }

    func stopPreview() {
        isShowing = false
        trailerURL = nil
        autoCloseTask?.cancel()
        autoCloseTask = nil
    }
}
