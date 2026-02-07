//
//  MoviePosterView.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//


import SwiftUI

struct MoviePosterView: View {
    let movie: Movie

    @State private var image: UIImage?
    @State private var isZoomed = false
    @Namespace private var animation
    @State private var showDetail = false

    var body: some View {
        GeometryReader { geo in
            let frame = geo.frame(in: .global)

            ZStack {
                if let img = image {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 130, height: 190)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 130, height: 190)
                }
            }
            .scaleEffect(isZoomed ? 1.2 : 1.0)
            .animation(.spring(), value: isZoomed)
            .onAppear {
                Task {
                    if let url = movie.posterURL {
                        image = try? await ImageLoader.shared.load(url)
                    }
                }
            }
//            .gesture(
//                LongPressGesture(minimumDuration: 4)
//                    .onEnded { _ in
//                        Task {
//                            isZoomed = true
////                            await preview.startPreview(movieID: movie.id, sourceFrame: frame)
//                            DispatchQueue.main.asyncAfter(deadline: .now() + 20) {
//                                isZoomed = false
//                            }
//                        }
//                    }
//            )
//            .onTapGesture {
//                isZoomed = true
//                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//                    isZoomed = false
//                }
//            }
        }
        .frame(width: 130, height: 190)
        .sheet(isPresented: $showDetail) {
                    MovieDetailScreen(
                        movie: movie,
                        showDetail: $showDetail
                    )
                }
    }
}

