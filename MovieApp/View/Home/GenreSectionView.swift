//
//  GenreSectionView.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//


import SwiftUI

struct GenreSectionView: View {
    @StateObject private var vm: GenreSectionViewModel
    let onSeeAll: ([Movie], String) -> Void

    init(genre: Genre,
         preview: YouTubePreviewManager,
         onSeeAll: @escaping ([Movie], String) -> Void) {
        _vm = StateObject(wrappedValue: GenreSectionViewModel(genre: genre))
        self.onSeeAll = onSeeAll
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            // Title + See All Button
            HStack {
                Text(vm.genre.name)
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Spacer()

                Button("See All") {
                    onSeeAll(vm.movies, vm.genre.name)
                }
                .foregroundColor(.red)
            }
            .padding(.horizontal)

            if vm.isLoading {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(0..<5) { _ in
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.2))
                                .frame(width: 130, height: 190)
                                .redacted(reason: .placeholder)
                        }
                    }
                    .padding(.horizontal)
                }
                .frame(height: 200)
            }
            else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 16) {
                        ForEach(vm.movies) { movie in
                            MoviePosterView(movie: movie)
                        }
                    }
                    .padding(.horizontal)
                }
                .frame(height: 200)
            }
        }
        .task {
            await vm.load()
        }
    }
}
