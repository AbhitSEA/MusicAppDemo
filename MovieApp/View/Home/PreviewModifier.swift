//
//  PreviewModifier.swift
//  MovieApp
//
//  Created by Abhit on 26/11/25.
//

import SwiftUI

struct PreviewModifier: ViewModifier {
    @Binding var isPreviewing: Bool
    let zoomOnPreview: Bool
    let onPreviewStart: () -> Void
    let onPreviewStop: () -> Void

    func body(content: Content) -> some View {
        content
            .scaleEffect(zoomOnPreview && isPreviewing ? 1.1 : 1.0)
            .animation(.spring(duration: 0.25), value: isPreviewing)
            .gesture(
                LongPressGesture(minimumDuration: 5)
                    .onEnded { _ in
                        isPreviewing = true
                        onPreviewStart()
                    }
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .onEnded { _ in
                        isPreviewing = false
                        onPreviewStop()
                    }
            )
    }
}
