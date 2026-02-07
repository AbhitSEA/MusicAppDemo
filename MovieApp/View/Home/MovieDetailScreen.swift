//
//  MovieDetailScreen.swift
//  MovieApp
//
//  Created by Abhit on 27/11/25.
//

import SwiftUI

struct MovieDetailScreen: View {
    let movie: Movie
    @State private var image: UIImage?
    @Binding  var showDetail:Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 350)
                        .clipped()
                }

                VStack(alignment: .leading, spacing: 12) {

                    Text(movie.title)
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)

                    HStack {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", movie.voteAverage ?? 0.0))
                    }
                    .font(.title3)

                    Text(movie.overview ?? "")
                        .font(.body)
                        .foregroundColor(.white.opacity(0.9))

                    HStack {
                        Button {
                            print("play trailer")
                        } label: {
                            Label("Watch Trailer", systemImage: "play.fill")
                                .padding()
                                .background(Color.red)
                                .cornerRadius(10)
                        }

                        Button {
                            print("add to list")
                        } label: {
                            Label("Add to List", systemImage: "plus")
                                .padding()
                                .background(Color.white.opacity(0.15))
                                .cornerRadius(10)
                        }
                    }
                    .foregroundColor(.white)
                }
                .padding()
            }
        }
        .task {
            if let url = movie.backdropURL ?? movie.posterURL {
                image = try? await ImageLoader.shared.load(url)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}


//#Preview {
//    MovieDetailScreen(movie: Movie(
//        id: 1,
//        title: "Hey",
//        overview: "A short overview for previews.",
//        posterPath: nil,
//        backdropPath: nil,
//        voteAverage: 7.8,
//        voteCount: 1234,
//        releaseDate: "2025-11-27"
//    ), showDetail: true)
//}
