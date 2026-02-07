//
//  HomeView.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//


import SwiftUI

struct HomeView: View {

    @StateObject var vm: MovieListViewModel

    @State private var showListSheet = false
    @State private var selectedList: ([Movie], String)? = nil

    @State private var showDetail = false
    @State private var selectedMovie: Movie? = nil

    private let preview = DependencyManager.shared.resolve(YouTubePreviewManager.self)

    init() {
        _vm = StateObject(wrappedValue:
            DependencyManager.shared.resolve(MovieListViewModel.self)
        )
    }

    var body: some View {
        NavigationStack {

            ScrollView {
                LazyVStack(spacing: 28) {

                    // 🔥 Trending Carousel
                    if !vm.trending.isEmpty {
                        TrendingCarouselView(
                            movies: vm.trending,
                            preview: preview
                        )
                    }

                    // 🔥 Popular
                    if !vm.popular.isEmpty {
                        MovieRowSection(
                            title: "Popular",
                            movies: vm.popular
                        ) { movies, title in
                            selectedList = (movies, title)
                            showListSheet = true
                        }
                    }

                    // 🔥 Top Rated
                    if !vm.topRated.isEmpty {
                        MovieRowSection(
                            title: "Top Rated",
                            movies: vm.topRated
                        ) { movies, title in
                            selectedList = (movies, title)
                            showListSheet = true
                        }
                    }

                    // 🔥 Genres
                    ForEach(vm.genres) { genre in
                        GenreSectionView(
                            genre: genre,
                            preview: preview
                        ) { movies, title in
                            selectedList = (movies, title)
                            showListSheet = true
                        }
                    }
                }
            }
            .padding(.vertical)
            .task { await vm.loadAll() }

            // 🔥 FULL SCREEN - SEE ALL LIST
            .sheet(isPresented: $showListSheet) {
                if let list = selectedList {
                    SeeAllMoviesSheet(
                        title: list.1,
                        initialMovies: list.0,
                        isPresented: $showListSheet,
                        showDetail: $showDetail
                    )
                }
            }

            // 🔥 FULL SCREEN - MOVIE DETAIL
            .sheet(isPresented: $showDetail) {
                if let movie = selectedMovie {
                    MovieDetailScreen(movie: movie, showDetail: $showDetail)
                }
            }
        }
    }
}
