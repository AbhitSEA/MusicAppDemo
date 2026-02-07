//
//  TrailerOverlayView.swift
//  MovieApp
//
//  Created by Abhit on 27/11/25.
//


import SwiftUI

struct TrailerOverlayView: View {
    @ObservedObject var preview: PreviewManager

    var body: some View {
        if preview.isShowing, let url = preview.trailerURL {
            GeometryReader { geo in
                let cellFrame = preview.sourceFrame

                // Convert cell frame into global coordinates
                let x = cellFrame.minX
                let y = cellFrame.minY - 10   // float slightly above
                let width = cellFrame.width
                let height = width / 1.777     // 16:9 ratio

                YouTubePlayerView(url: url)
                    .frame(width: width, height: height)
                    .background(.black)
                    .cornerRadius(12)
                    .shadow(radius: 8)
                    .position(x: x + width/2, y: y)
                    .transition(.opacity)
            }
            .animation(.easeInOut, value: preview.isShowing)
        }
    }
}
