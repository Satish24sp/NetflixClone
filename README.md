# Netflix iOS Clone

A production-grade Netflix clone built with UIKit, Clean Architecture, MVVM + Coordinators, 13 local Swift Packages, CoreData persistence, AVPlayer, simulated downloads, and Combine-driven ViewModels.

## Architecture

```
┌─────────────────────────────────────────────────┐
│                    App Layer                     │
│  AppDelegate · SceneDelegate · DIContainer      │
│  ShowRepository (DTO → Domain mapping)          │
├─────────────────────────────────────────────────┤
│               Feature Modules (SPM)             │
│  FeatureHome · FeatureSearch · FeatureDetails   │
│  FeaturePlayer · FeatureDownloads               │
│  FeatureProfile · FeatureSettings               │
├─────────────────────────────────────────────────┤
│              Shared Modules (SPM)               │
│  AppCoordinator · UIComponentsKit               │
├─────────────────────────────────────────────────┤
│              Domain Layer (SPM)                  │
│  DomainKit (Entities · Protocols · Use Cases)   │
├─────────────────────────────────────────────────┤
│          Infrastructure Modules (SPM)           │
│  NetworkingKit · StorageKit · CoreKit           │
└─────────────────────────────────────────────────┘
```

### Patterns

- **MVVM** with Combine bindings (`@Published`, `PassthroughSubject`)
- **Coordinator** pattern for navigation (Main → Tab → Feature coordinators)
- **Repository** pattern with protocol abstraction
- **Dependency Injection** via `DIContainer` (single entry point)
- **Protocol-Oriented** design throughout
- **SOLID** principles enforced

### Layer Rules

| Layer | May Import | Must Not Import |
|-------|-----------|----------------|
| Domain | Foundation only | UIKit, CoreData |
| Data/Networking | Foundation, CoreKit | UIKit, Feature modules |
| Storage | CoreData, DomainKit | UIKit, Feature modules |
| Presentation | UIKit, Combine, Domain | Storage, Networking directly |
| App | Everything | - |

## Modules (Swift Packages)

| Package | Purpose |
|---------|---------|
| **CoreKit** | Logging (OSLog), extensions, AppConfiguration, FeatureFlags, Analytics protocol |
| **DomainKit** | Pure Swift entities, repository protocols, use cases |
| **NetworkingKit** | APIClient (async/await), TVMaze endpoints, ReachabilityMonitor, RetryPolicy |
| **StorageKit** | CoreData stack (programmatic model), Keychain, UserDefaults, repository implementations |
| **UIComponentsKit** | ImageLoader/cache, ShimmerView, cells (Banner, Poster, Trending, Download, ContinueWatching), Theme, HapticEngine, ErrorState/EmptyState views |
| **AppCoordinator** | Coordinator protocol, Main/Tab coordinators, DeepLinkHandler, SideMenu |
| **FeatureHome** | Home screen with CompositionalLayout, DiffableDataSource, banner carousel |
| **FeatureSearch** | Search with UISearchController, debounced input, grid results |
| **FeatureDetails** | Show details with episodes, My List, download actions |
| **FeaturePlayer** | AVPlayer with custom controls, seek, auto-hide, progress tracking |
| **FeatureDownloads** | Download manager with simulated progress, pause/resume/cancel |
| **FeatureProfile** | Profile screen with avatar, My List, settings/help/logout |
| **FeatureSettings** | App settings with toggles, grouped table view |

## Features

- **Home**: Banner carousel with auto-scroll, Continue Watching with progress bars, Trending with rank numbers, genre categories
- **Search**: Real-time search with debounce, top searches, grid layout
- **Details**: Show info with episodes grouped by season, My List toggle, download
- **Player**: AVPlayer with play/pause/seek/fullscreen, auto-hide controls, playback state persistence
- **Downloads**: Simulated downloads with Timer-based progress, pause/resume/cancel, max 3 concurrent, CoreData persistence
- **My List**: Add/remove shows, persisted in CoreData
- **Continue Watching**: Tracks playback position, resumes where you left off
- **Profile**: User profiles with avatar selection
- **Settings**: Toggles for autoplay, skip intro, Wi-Fi only downloads
- **Offline Banner**: NWPathMonitor-based connectivity detection
- **Deep Linking**: `netflix://show/123`, `netflix://search`, `netflix://downloads`
- **Dark Mode**: Full dark theme matching Netflix
- **Accessibility**: VoiceOver labels and hints on all interactive elements
- **Haptic Feedback**: Impact/selection feedback on key interactions

## API

Uses the [TVMaze API](https://api.tvmaze.com/) (free, no auth required):

- `GET /shows?page=:page` — paginated show list
- `GET /search/shows?q=:query` — search
- `GET /shows/:id` — show details
- `GET /shows/:id/episodes` — episodes
- `GET /schedule` — currently airing

## How to Run

### Prerequisites

- Xcode 16+ (tested with Xcode 26.3)
- iOS 16.0+ deployment target
- [XcodeGen](https://github.com/yonaskolb/XcodeGen) (for project regeneration)

### Steps

1. Clone the repository
2. Regenerate the project (optional — `.xcodeproj` is included):
   ```bash
   xcodegen generate
   ```
3. Open `Netflix.xcodeproj` in Xcode
4. Select an iOS Simulator (iPhone 17 recommended)
5. Press `Cmd+R` to build and run

No CocoaPods, Carthage, or external dependencies required.

## Testing

Unit tests cover:
- **CoreKit**: Configuration, feature flags, extensions
- **DomainKit**: Entity initialization, computed properties
- **NetworkingKit**: Request building, endpoint URLs, retry policy, DTO decoding
- **StorageKit**: CoreData CRUD operations (in-memory store)
- **FeatureDownloads**: DownloadManager with mock repository
- **AppCoordinator**: Deep link parsing
- **Feature ViewModels**: State equality

Run tests:
```bash
# In Xcode
Cmd+U

# Or via command line
xcodebuild test -project Netflix.xcodeproj -scheme Netflix \
  -destination 'platform=iOS Simulator,name=iPhone 17'
```

## Linting

### SwiftLint

Configuration in `.swiftlint.yml`:
- Line length: 120 (warning) / 200 (error)
- `force_cast`: error
- `force_try`: error
- File length: 500 (warning) / 800 (error)
- Function body length: 80 (warning) / 120 (error)

### SwiftFormat

Configuration in `.swiftformat`:
- 4-space indentation
- Max width 120
- Alpha-sorted imports
- Balanced closing parens

## Project Structure

```
Netflix/
├── project.yml              # XcodeGen specification
├── Netflix.xcodeproj        # Generated Xcode project
├── .swiftlint.yml
├── .swiftformat
├── AGENTS.md
├── README.md
├── App/
│   ├── Netflix/
│   │   ├── AppDelegate.swift
│   │   ├── SceneDelegate.swift
│   │   ├── DIContainer/
│   │   │   ├── DIContainer.swift
│   │   │   └── ShowRepository.swift
│   │   └── Resources/
│   │       ├── Assets.xcassets/
│   │       └── Info.plist
│   └── NetflixTests/
└── Packages/
    ├── CoreKit/
    ├── DomainKit/
    ├── NetworkingKit/
    ├── StorageKit/
    ├── UIComponentsKit/
    ├── AppCoordinator/
    ├── FeatureHome/
    ├── FeatureSearch/
    ├── FeatureDetails/
    ├── FeaturePlayer/
    ├── FeatureDownloads/
    ├── FeatureProfile/
    └── FeatureSettings/
```
