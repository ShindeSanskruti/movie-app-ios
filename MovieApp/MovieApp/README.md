#MovieApp — TMDb iOS App

This is a simple iOS app built using SwiftUI that fetches movie data from the TMDb (The Movie Database) API.
The app lets users browse popular movies, search for specific ones, view details, and save favorites.

---

## Setup

### 1. Get a TMDb API Key
1. Created a free account at [themoviedb.org](https://www.themoviedb.org/)
2. Go to **Settings → API → Create → Developer**
3. Copy your **API Key (v3 auth)**

### 2. Add Your API Key
Open `Services/TMDbService.swift` and replace:
```swift
private let apiKey = "YOUR_API_KEY_HERE"
```
with your actual key.

### 3. Dependencies
No external dependencies — uses only Apple frameworks:
- `SwiftUI`
- `WebKit` (for YouTube trailer embedding)
- `Foundation` / `Combine`

### 4. Build & Run
1. Open `MovieApp.xcodeproj` in Xcode 15+
2. Select your target device or simulator (iOS 16+)
3. Press `Cmd + R`

---

## Implemented Features

| Feature | Details |
|---|---|
| **Popular Movies List** | Paginated list with poster, title, year, rating, overview |
| **Infinite Scroll** | Auto-loads next page as you scroll |
| **Pull to Refresh** | Refresh popular movies list |
| **Movie Detail** | Backdrop, poster, title, tagline, director, stats row |
| **Trailer Playback** | Embedded YouTube player via WKWebView with thumbnail preview |
| **Plot / Overview** | Full movie description |
| **Genres** | Displayed as pill tags |
| **Cast** | Horizontal scroll with profile photos and character names |
| **Runtime & Rating** | Shown in a stats row on detail screen |
| **Search** | Debounced live search with paginated results |
| **Favorites** | Toggle from list or detail; persisted in UserDefaults across launches |
| **Favorites Tab** | Dedicated tab with count badge |
| **Error Handling** | Retry button on network failure |
| **Empty States** | For search and favorites |

---

---

## Known Limitations

- **No offline caching** — requires active internet connection
- **YouTube only** — trailers from other platforms (Vimeo, etc.) are not played
- **API key in source** — for production, use a backend proxy or secure storage
- **No pagination UI indicator** — loads silently as you scroll
- **Favorites store `Movie` (not `MovieDetail`)** — duration is not stored with favorites (fetched fresh on detail open)
- **iOS 16+ required** — uses `NavigationStack` and newer SwiftUI APIs

---

## Assumptions

- TMDb v3 API with API key auth (not Bearer token)
- Trailers are expected to be YouTube videos
- Popular movies endpoint is the default home feed
- Favorites are user-specific and stored locally (no cloud sync)

