import Foundation
import CoreKit
import DomainKit
import NetworkingKit
import StorageKit
import FeatureHome
import FeatureSearch
import FeatureDetails
import FeaturePlayer
import FeatureDownloads
import FeatureProfile
import FeatureSettings
import AppCoordinator

final class DIContainer {
    static let shared = DIContainer()

    // MARK: - Core

    let configuration = AppConfiguration.current
    let featureFlags: FeatureFlagProviding
    let analytics: AnalyticsProviding
    let logger = AppLogger(category: "App")

    // MARK: - Networking

    let apiClient: APIServiceProtocol
    let reachabilityMonitor: ReachabilityMonitor

    // MARK: - Storage

    let coreDataStack: CoreDataStack
    let keychainStore: KeychainStore
    let userDefaultsStore: UserDefaultsStore

    // MARK: - Repositories

    let showRepository: ShowRepositoryProtocol
    let downloadRepository: DownloadRepositoryProtocol
    let myListRepository: MyListRepositoryProtocol
    let continueWatchingRepository: ContinueWatchingRepositoryProtocol
    let userRepository: UserRepositoryProtocol

    // MARK: - Managers

    let downloadManager: DownloadManager

    private init() {
        featureFlags = DefaultFeatureFlagProvider()
        analytics = CompositeAnalyticsProvider(providers: [ConsoleAnalyticsProvider()])

        apiClient = APIClient()
        reachabilityMonitor = ReachabilityMonitor()

        coreDataStack = CoreDataStack()
        keychainStore = KeychainStore()
        userDefaultsStore = UserDefaultsStore()

        downloadRepository = DownloadRepository(coreDataStack: coreDataStack)
        myListRepository = MyListRepository(coreDataStack: coreDataStack)
        continueWatchingRepository = ContinueWatchingRepository(coreDataStack: coreDataStack)
        userRepository = UserRepository(coreDataStack: coreDataStack, defaults: userDefaultsStore)

        showRepository = ShowRepository(apiClient: apiClient)

        downloadManager = DownloadManager(repository: downloadRepository)

        reachabilityMonitor.start()
    }

    // MARK: - Use Cases

    func makeFetchHomeContentUseCase() -> FetchHomeContentUseCaseProtocol {
        FetchHomeContentUseCase(
            showRepository: showRepository,
            continueWatchingRepository: continueWatchingRepository
        )
    }

    func makeSearchShowsUseCase() -> SearchShowsUseCaseProtocol {
        SearchShowsUseCase(showRepository: showRepository)
    }

    // MARK: - ViewModels

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(fetchHomeContent: makeFetchHomeContentUseCase())
    }

    func makeSearchViewModel() -> SearchViewModel {
        SearchViewModel(
            searchUseCase: makeSearchShowsUseCase(),
            showRepository: showRepository
        )
    }

    func makeDetailsViewModel(show: Show) -> DetailsViewModel {
        DetailsViewModel(
            show: show,
            showRepository: showRepository,
            myListRepository: myListRepository,
            downloadRepository: downloadRepository
        )
    }

    func makePlayerViewModel(show: Show, episode: Episode? = nil) -> PlayerViewModel {
        PlayerViewModel(show: show, episode: episode)
    }

    func makeDownloadsViewModel() -> DownloadsViewModel {
        DownloadsViewModel(downloadManager: downloadManager)
    }

    func makeProfileViewModel() -> ProfileViewModel {
        ProfileViewModel(
            userRepository: userRepository,
            myListRepository: myListRepository
        )
    }

    func makeSettingsViewModel() -> SettingsViewModel {
        SettingsViewModel(featureFlags: featureFlags)
    }
}
