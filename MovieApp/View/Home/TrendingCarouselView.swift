//
//  TrendingCarouselView.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//


import SwiftUI

struct TrendingCarouselView: View {
    let movies: [Movie]
    let preview: YouTubePreviewManager

    @State private var images: [Int: UIImage] = [:]
    @State private var currentIndex = 0
    @State private var lastIndex = 0
    @State private var timerTask: Task<Void, Never>? = nil

    private let cardWidth = UIScreen.main.bounds.width - 32
    private let cardHeight: CGFloat = 330

    var body: some View {
        ZStack {

            // MAIN CAROUSEL
            TabView(selection: $currentIndex) {
                ForEach(movies.indices, id: \.self) { index in
                    let movie = movies[index]

                    VStack {
                        ZStack(alignment: .bottom) {

                            // Image
                            Group {
                                if let img = images[movie.id] {
                                    Image(uiImage: img)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: cardWidth, height: cardHeight)
                                        .clipped()
                                } else {
                                    Color.gray.opacity(0.3)
                                        .frame(width: cardWidth, height: cardHeight)
                                }
                            }

                            // Gradient
                            LinearGradient(colors: [.clear, .black.opacity(0.85)],
                                           startPoint: .top,
                                           endPoint: .bottom)
                                .frame(height: 210)

                            // Title + Buttons
                            VStack(spacing: 12) {
                                Text(movie.title)
                                    .font(.title.bold())
                                    .foregroundColor(.white)
                                    .multilineTextAlignment(.center)

                                HStack(spacing: 18) {
                                    Button {
                                        print("Watch Now")
                                    } label: {
                                        Label("Watch Now", systemImage: "play.fill")
                                            .padding(.horizontal, 18)
                                            .padding(.vertical, 10)
                                            .background(Color.red)
                                            .cornerRadius(10)
                                    }

                                    Button {
                                        print("Added to list")
                                    } label: {
                                        Label("My List", systemImage: "plus")
                                            .padding(.horizontal, 18)
                                            .padding(.vertical, 10)
                                            .background(Color.white.opacity(0.18))
                                            .cornerRadius(10)
                                    }
                                }
                                .foregroundColor(.white)
                            }
                            .padding(.bottom, 20)
                        }
                        .frame(width: cardWidth, height: cardHeight)
                        .cornerRadius(16)
                        .shadow(radius: 8)
                        .onLongPressGesture(minimumDuration: 2) {
                            Task {
                                stopAutoScroll()

                                await preview.startPreview(
                                    movieID: movie.id,
                                    from: CGRect(
                                        x: 16,
                                        y: 150,
                                        width: cardWidth,
                                        height: cardHeight
                                    )
                                )

                                if !preview.isShowing {
                                    startAutoScroll()
                                }
                            }
                        }
                    }
                    .tag(index)
                    .task {
                        if let url = movie.backdropURL ?? movie.posterURL {
                            images[movie.id] = try? await ImageLoader.shared.load(url)
                        }
                    }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 355)
            .onChange(of: currentIndex) { newValue in
                if lastIndex != newValue {
                    lastIndex = newValue
                    preview.stopPreview()
                    stopAutoScroll()
                    startAutoScroll()
                }
            }
            .onAppear { startAutoScroll() }
            .onDisappear { stopAutoScroll() }
            PreviewOverlay(preview: preview)
                .allowsHitTesting(false)
        }
    }


    func startAutoScroll() {
        stopAutoScroll()

        guard movies.count > 1 else { return }

        timerTask = Task {
            while !Task.isCancelled {

                if preview.isShowing {
                    try? await Task.sleep(nanoseconds: 500_000_000)
                    continue
                }

                try? await Task.sleep(nanoseconds: 8_000_000_000)

                withAnimation(.easeInOut(duration: 0.6)) {
                    currentIndex = (currentIndex + 1) % movies.count
                }
            }
        }
    }

    func stopAutoScroll() {
        timerTask?.cancel()
        timerTask = nil
    }
}
