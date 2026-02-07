//
//  YouTubePreviewManager.swift
//  MovieApp
//
//  Created by Abhit on 27/11/25.
//


import SwiftUI
import Combine
import WebKit

final class YouTubePreviewManager: ObservableObject {

    @Published var isShowing: Bool = false
    @Published var sourceFrame: CGRect = .zero
    @Published var videoID: String? = nil

    /// 🔥 Persistent WKWebView (never destroyed)
    let webView: WKWebView

    private let api: TMDBServiceProtocol

    init(api: TMDBServiceProtocol) {
        self.api = api

        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        config.preferences.javaScriptEnabled = true

        webView = WKWebView(frame: .zero, configuration: config)
        webView.backgroundColor = .clear
        webView.isOpaque = false
        webView.scrollView.isScrollEnabled = false
    }

    // MARK: - Start Preview
    func startPreview(movieID: Int, from sourceFrame: CGRect) async {
        do {
            let videoList = try await api.videos(for: movieID)

            guard let trailer = videoList.results.first(where: {
                $0.site == "YouTube" && $0.type.lowercased().contains("trailer")
            }) else { return }

            self.videoID = trailer.key
            self.sourceFrame = sourceFrame

            loadYouTube(id: trailer.key)

            // show overlay
            withAnimation(.easeInOut(duration: 0.2)) { isShowing = true }

            // auto-hide after 20 seconds
            Task {
                try? await Task.sleep(nanoseconds: 20_000_000_000)
                await stopPreview()
            }
        }
        catch {
            print("Preview start failed:", error)
        }
    }

    // MARK: - Stop Preview
    func stopPreview() {
        // Hide overlay
        withAnimation(.easeInOut(duration: 0.2)) { isShowing = false }

        // Pause the video but DO NOT destroy WKWebView
        webView.evaluateJavaScript("document.querySelector('video')?.pause();", completionHandler: nil)
    }

    // MARK: - Load Video into persistent WebView
    private func loadYouTube(id: String) {
        let html = """
        <html>
        <body style="margin:0;padding:0;background:black;">
        <iframe width="100%" height="100%"
                src="https://www.youtube.com/embed/\(id)?autoplay=1&mute=1&controls=0&playsinline=1&modestbranding=1"
                allow="autoplay; encrypted-media"
                frameborder="0">
        </iframe>
        </body>
        </html>
        """
        webView.loadHTMLString(html, baseURL: nil)
    }
}


