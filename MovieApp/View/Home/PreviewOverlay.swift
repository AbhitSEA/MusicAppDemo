//
//  PreviewOverlay.swift
//  MovieApp
//
//  Created by Abhit on 27/11/25.
//


import SwiftUI

struct PreviewOverlay: View {
    @ObservedObject var preview: YouTubePreviewManager

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black
                .opacity(preview.isShowing ? 0.75 : 0)
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.2), value: preview.isShowing)

            VStack {
                // Persistent WKWebView
                WebViewContainer(webView: preview.webView)
                    .frame(
                        width: preview.isShowing ? preview.sourceFrame.width : 0.1,
                        height: preview.isShowing ? preview.sourceFrame.height * 0.55 : 0.1
                    )
                    .opacity(preview.isShowing ? 1 : 0)
                    .cornerRadius(14)
                    .shadow(radius: 15)
                    .animation(.easeInOut(duration: 0.2), value: preview.isShowing)

                Spacer()
            }
            .padding(.top, preview.sourceFrame.minY + 20)
        }
        .allowsHitTesting(preview.isShowing)   // enables dismiss
        .onTapGesture {
            if preview.isShowing {
                preview.stopPreview()
            }
        }
    }
}

