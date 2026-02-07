//
//  MovieAppApp.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//

import SwiftUI

@main
struct MovieAppApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .colorScheme(.dark)
        }
    }
}
