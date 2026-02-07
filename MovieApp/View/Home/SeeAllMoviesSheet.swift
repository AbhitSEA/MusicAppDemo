//
//  SeeAllMoviesSheet.swift
//  MovieApp
//
//  Created by Abhit on 27/11/25.
//


import SwiftUI

struct SeeAllMoviesSheet: View {

    let title: String
    let initialMovies: [Movie]

    @Binding var isPresented: Bool
    @Binding var showDetail: Bool

    @State private var movies: [Movie]
    @State private var page = 1
    @State private var isLoading = false
    @State private var canLoadMore = true

    private let api = DependencyManager.shared.resolve(TMDBServiceProtocol.self)

    init(title: String,
         initialMovies: [Movie],
         isPresented: Binding<Bool>,
         showDetail: Binding<Bool>) {

        self.title = title
        self.initialMovies = initialMovies

        _isPresented = isPresented
        _showDetail = showDetail
        _movies = State(initialValue: initialMovies)
    }

    var body: some View {
        NavigationStack {
            ScrollView {

                LazyVStack(spacing: 18) {

                    ForEach(movies) { movie in
                        Button {
                            showDetail = true
                        } label: {
                            MoviePosterView(movie: movie)
                                .padding(.horizontal)
                        }
                    }

                    if isLoading {
                        ProgressView().padding()
                    }
                }
            }
            .onScrollToBottom(perform: loadMore)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        isPresented = false
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3.weight(.semibold))
                            .foregroundColor(.white)
                    }
                }
            }
        }
        .background(Color.black.opacity(0.98))
    }

    // MARK: - PAGINATION
    func loadMore() {
        guard !isLoading && canLoadMore else { return }
        isLoading = true
        page += 1

        Task {
            do {
                let newMovies = try await api.fetchPage(listName: title, page: page)

                await MainActor.run {
                    movies.append(contentsOf: newMovies)
                    canLoadMore = !newMovies.isEmpty
                    isLoading = false
                }

            } catch {
                print("Pagination error:", error)
                isLoading = false
            }
        }
    }
}



struct ScrollOffsetPreferenceKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {}
}

extension ScrollView {
    func onScrollToBottom(perform: @escaping () -> Void) -> some View {
        self.background(
            GeometryReader { proxy in
                Color.clear.preference(
                    key: ScrollOffsetPreferenceKey.self,
                    value: proxy.frame(in: .global).maxY
                )
            }
        )
        .onPreferenceChange(ScrollOffsetPreferenceKey.self) { value in
            let screenHeight = UIScreen.main.bounds.height

            // Trigger when near bottom
            if value < screenHeight + 150 {
                perform()
            }
        }
    }
}

