//
//  YouTubePlayerView.swift
//  MovieApp
//
//  Created by siddhatech on 18/04/26.
//

import SwiftUI
import WebKit

struct YouTubePlayerView: UIViewRepresentable {
    let videoKey: String

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        let webView = WKWebView(frame: .zero, configuration: config)
        webView.scrollView.isScrollEnabled = false
        webView.backgroundColor = .black
        return webView
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        let embedURL = "https://www.youtube.com/embed/\(videoKey)?playsinline=1&rel=0"
        guard let url = URL(string: embedURL) else { return }
        uiView.load(URLRequest(url: url))
    }
}

struct TrailerPlayerView: View {
    let video: Video
    @State private var showPlayer = false

    var body: some View {
        ZStack {
            // Thumbnail
            MovieAsyncImage(url: video.youtubeThumbnailURL, cornerRadius: 0, contentMode: .fill)
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                .clipped()
                .overlay(Color.black.opacity(0.35))

            if showPlayer {
                YouTubePlayerView(videoKey: video.key)
                    .frame(maxWidth: .infinity, maxHeight: 220)
            } else {
                VStack(spacing: 8) {
                    Button {
                        showPlayer = true
                    } label: {
                        ZStack {
                            Circle()
                                .fill(.white.opacity(0.9))
                                .frame(width: 64, height: 64)
                            Image(systemName: "play.fill")
                                .font(.title2)
                                .foregroundColor(.black)
                                .offset(x: 3)
                        }
                    }
                    Text("Play Trailer")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                }
            }
        }
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
