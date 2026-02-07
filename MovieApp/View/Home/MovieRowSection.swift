//
//  MovieRowSection.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//


import SwiftUI

struct MovieRowSection: View {
    let title: String
    let movies: [Movie]
    let onSeeAll: ([Movie], String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            HStack {
                Text(title)
                    .font(.title2.bold())
                    .foregroundColor(.white)

                Spacer()

                Button("See All") {
                    onSeeAll(movies, title)
                }
                .foregroundColor(.red)
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(movies) { movie in
                        MoviePosterView(movie: movie)
                    }
                }
                .padding(.horizontal)
            }
            .frame(height: 200)
        }
    }
}
