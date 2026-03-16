# Netflix iOS Clone — Development Guidelines

## Architecture Rules

- Follow **Clean Architecture** with strict layer separation: App → Presentation → Domain → Data → Core
- The **Domain layer** (DomainKit) must never import UIKit, CoreData, or any framework-specific code
- All cross-layer communication happens through **protocols** defined in DomainKit
- Feature modules depend on DomainKit and UIComponentsKit but never on each other
- The **App layer** is the composition root — it wires dependencies via DIContainer

## Folder Rules

- Each Swift Package follows the standard structure: `Sources/<ModuleName>/` and `Tests/<ModuleNameTests>/`
- Group files by feature, not by type (e.g., `Entities/`, `Repositories/`, `UseCases/` inside DomainKit)
- Cell classes go in `Cells/` subdirectories within UIComponentsKit
- Extensions go in `Extensions/` subdirectories within CoreKit

## Naming Rules

- Protocols end with `Protocol` or a gerund (e.g., `ShowRepositoryProtocol`, `FeatureFlagProviding`)
- ViewModels are named `<Feature>ViewModel` (e.g., `HomeViewModel`)
- ViewControllers are named `<Feature>ViewController` (e.g., `HomeViewController`)
- Coordinators are named `<Feature>Coordinator`
- Use cases are named `<Action><Entity>UseCase` (e.g., `FetchHomeContentUseCase`)
- DTOs are suffixed with `DTO` (e.g., `TVMazeShowDTO`)
- CoreData managed objects are prefixed with `CD` (e.g., `CDDownloadItem`)

## Coordinator Rules

- Every navigation flow is managed by a **Coordinator**
- Coordinators own `UINavigationController` and child coordinators
- ViewControllers never push/present other ViewControllers directly
- Use `PassthroughSubject` in ViewModels to signal navigation events
- The coordinator subscribes to these subjects and performs navigation
- Always use `addChild`/`removeChild` to manage coordinator lifecycle

## ViewModel Rules

- ViewModels must **never import UIKit**
- Use `@Published` for state that the view observes
- Use `PassthroughSubject` for one-shot events (navigation, alerts, haptics)
- Accept dependencies via **init injection** (protocols only)
- Keep ViewModels **testable** — all dependencies are mockable protocols
- Use `Task { @MainActor }` for async operations that update published properties

## Combine Rules

- Use `@Published` for observable state
- Use `PassthroughSubject` for events
- Use `CurrentValueSubject` for stateful streams (e.g., download progress)
- Always store subscriptions in `Set<AnyCancellable>` (use `CancellableBag` typealias)
- Use `.receive(on: DispatchQueue.main)` before UI updates
- Use `.debounce` for search input (400ms)
- Use `.removeDuplicates()` to prevent redundant updates

## Async Rules

- Use `async/await` for all network calls
- Use `async let` for parallel requests
- Handle errors with `do/catch` — never use `try!` or `try?` without good reason
- Use `Task { @MainActor }` to bridge async results to `@Published` properties
- Use `[weak self]` in all Task closures to prevent retain cycles

## Lint Rules

- Maximum line length: **120 characters**
- Maximum file length: **500 lines** (warning), 800 (error)
- Maximum function body: **80 lines** (warning), 120 (error)
- Maximum type body: **400 lines** (warning), 600 (error)
- `force_cast` and `force_try` are **errors** — never use them
- No `fatalError()` in production code
- No force unwraps (`!`) — use `guard let`, `if let`, or nil coalescing
- Run SwiftLint before every commit

## Testing Rules

- All ViewModels must have corresponding test files
- Use **in-memory CoreData** for storage tests (`CoreDataStack(inMemory: true)`)
- Mock all protocol dependencies — never use real network/storage in unit tests
- Test file naming: `<ClassName>Tests.swift`
- Test method naming: `test<WhatIsBeingTested>()`
- Assert both success and failure paths
- Use `XCTestExpectation` for async/Combine testing

## UI Rules

- UIKit only — no SwiftUI
- Use `UICollectionViewCompositionalLayout` with `DiffableDataSource`
- All layout via **Auto Layout** (no frames except for layers)
- Support **Dark Mode** (use Theme constants, not hardcoded colors)
- Support **Dynamic Type** via `UIFontMetrics`
- Add `accessibilityLabel` and `accessibilityHint` to all interactive elements
- Use `required init?(coder:) { return nil }` for programmatic-only ViewControllers

## Git Rules

- Commit messages: `<type>: <description>` (e.g., `feat: add home screen`, `fix: resolve crash in player`)
- Types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`
- One feature per commit
- No generated files in commits (`.xcodeproj` is regenerated via XcodeGen)
