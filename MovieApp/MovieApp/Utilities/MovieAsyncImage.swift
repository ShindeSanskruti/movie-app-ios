//
//  MovieAsyncImage.swift
//  MovieApp
//
//  Created by siddhatech on 18/04/26.
//

import SwiftUI

struct MovieAsyncImage: View {
    let url: URL?
    var cornerRadius: CGFloat = 8
    var contentMode: ContentMode = .fill

    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                Rectangle()
                    .fill(Color(.systemGray5))
                    .overlay(ProgressView().tint(.gray))
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: contentMode)
            case .failure:
                Rectangle()
                    .fill(Color(.systemGray5))
                    .overlay(
                        Image(systemName: "film")
                            .font(.largeTitle)
                            .foregroundColor(.gray)
                    )
            @unknown default:
                EmptyView()
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}
