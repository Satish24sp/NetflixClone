import UIKit
import Combine
import CoreKit
import DomainKit
import AppCoordinator
import FeatureHome
import FeatureSearch
import FeatureDetails
import FeaturePlayer
import FeatureDownloads
import FeatureProfile
import FeatureSettings
import UIComponentsKit
import NetworkingKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    private var mainCoordinator: MainCoordinator?
    private var cancellables = Set<AnyCancellable>()
    private let container = DIContainer.shared
    private var offlineBanner: OfflineBannerView?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        window.overrideUserInterfaceStyle = .dark
        self.window = window

        let navigationController = UINavigationController()
        let coordinator = MainCoordinator(navigationController: navigationController)
        mainCoordinator = coordinator

        coordinator.showDetailHandler = { [weak self] show in
            self?.showDetails(for: show)
        }
        coordinator.playShowHandler = { [weak self] show in
            self?.playShow(show)
        }
        coordinator.downloadShowHandler = { [weak self] show in
            self?.container.downloadManager.startDownload(show: show)
        }

        coordinator.start()

        setupTabContent()

        window.rootViewController = navigationController
        window.makeKeyAndVisible()

        setupReachabilityBanner()

        if let urlContext = connectionOptions.urlContexts.first {
            handleDeepLink(url: urlContext.url)
        }
    }

    func scene(_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) {
        if let url = urlContexts.first?.url {
            handleDeepLink(url: url)
        }
    }

    // MARK: - Tab Setup

    private func setupTabContent() {
        guard let tabCoordinator = mainCoordinator?.childCoordinators.first as? TabCoordinator else {
            return
        }

        if let homeNav = tabCoordinator.getNavigationController(at: 0) {
            let homeVM = container.makeHomeViewModel()
            let homeVC = HomeViewController(viewModel: homeVM)
            homeNav.viewControllers = [homeVC]

            homeVM.showSelected
                .sink { [weak self] show in self?.showDetails(for: show) }
                .store(in: &cancellables)
            homeVM.playSelected
                .sink { [weak self] show in self?.playShow(show) }
                .store(in: &cancellables)
            homeVM.myListToggled
                .sink { [weak self] show in self?.toggleMyList(show) }
                .store(in: &cancellables)
        }

        if let searchNav = tabCoordinator.getNavigationController(at: 1) {
            let searchVM = container.makeSearchViewModel()
            let searchVC = SearchViewController(viewModel: searchVM)
            searchNav.viewControllers = [searchVC]

            searchVM.showSelected
                .sink { [weak self] show in self?.showDetails(for: show) }
                .store(in: &cancellables)
        }

        if let downloadsNav = tabCoordinator.getNavigationController(at: 2) {
            let downloadsVM = container.makeDownloadsViewModel()
            let downloadsVC = DownloadsViewController(viewModel: downloadsVM)
            downloadsNav.viewControllers = [downloadsVC]
        }

        if let profileNav = tabCoordinator.getNavigationController(at: 3) {
            let profileVM = container.makeProfileViewModel()
            let profileVC = ProfileViewController(viewModel: profileVM)
            profileNav.viewControllers = [profileVC]

            profileVM.settingsRequested
                .sink { [weak self] in self?.showSettings(from: profileNav) }
                .store(in: &cancellables)
        }
    }

    // MARK: - Navigation

    private func showDetails(for show: Show) {
        let vm = container.makeDetailsViewModel(show: show)
        let vc = DetailsViewController(viewModel: vm)

        vm.playRequested
            .sink { [weak self] show, episode in
                self?.playShow(show, episode: episode)
            }
            .store(in: &cancellables)

        vm.downloadRequested
            .sink { [weak self] show in
                self?.container.downloadManager.startDownload(show: show)
                HapticEngine.notification(type: .success)
            }
            .store(in: &cancellables)

        vm.dismissRequested
            .sink { [weak vc] in
                vc?.navigationController?.popViewController(animated: true)
            }
            .store(in: &cancellables)

        if let tabCoordinator = mainCoordinator?.childCoordinators.first as? TabCoordinator,
           let selectedNav = tabCoordinator.tabBarController.selectedViewController as? UINavigationController {
            selectedNav.pushViewController(vc, animated: true)
        }
    }

    private func playShow(_ show: Show, episode: Episode? = nil) {
        let vm = container.makePlayerViewModel(show: show, episode: episode)
        let vc = PlayerViewController(viewModel: vm)

        vm.dismissRequested
            .sink { [weak vc] in
                vc?.dismiss(animated: true)
            }
            .store(in: &cancellables)

        vm.playbackStateChanged
            .sink { [weak self] state in
                Task {
                    try? await self?.container.continueWatchingRepository
                        .savePlaybackState(state, for: show)
                }
            }
            .store(in: &cancellables)

        window?.rootViewController?.present(vc, animated: true)
    }

    private func showSettings(from nav: UINavigationController) {
        let vm = container.makeSettingsViewModel()
        let vc = SettingsViewController(viewModel: vm)
        let settingsNav = UINavigationController(rootViewController: vc)

        vm.dismissRequested
            .sink { [weak settingsNav] in
                settingsNav?.dismiss(animated: true)
            }
            .store(in: &cancellables)

        nav.present(settingsNav, animated: true)
    }

    private func toggleMyList(_ show: Show) {
        Task {
            let isInList = try await container.myListRepository.isInMyList(showId: show.id)
            if isInList {
                try await container.myListRepository.removeFromMyList(showId: show.id)
            } else {
                try await container.myListRepository.addToMyList(show)
            }
            HapticEngine.impact(style: .medium)
        }
    }

    // MARK: - Deep Linking

    private func handleDeepLink(url: URL) {
        guard let deepLink = DeepLink(url: url) else { return }
        guard let tabCoordinator = mainCoordinator?.childCoordinators.first as? TabCoordinator else {
            return
        }

        switch deepLink {
        case .show(let id):
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                do {
                    let show = try await self.container.showRepository.fetchShowDetails(id: id)
                    self.showDetails(for: show)
                } catch {
                    // Silently ignore invalid deep links
                }
            }
        case .search:
            tabCoordinator.tabBarController.selectedIndex = 1
        case .downloads:
            tabCoordinator.tabBarController.selectedIndex = 2
        case .profile:
            tabCoordinator.tabBarController.selectedIndex = 3
        }
    }

    // MARK: - Reachability Banner

    private func setupReachabilityBanner() {
        let banner = OfflineBannerView()
        offlineBanner = banner

        container.reachabilityMonitor.isConnected
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] connected in
                guard let self = self, let window = self.window else { return }
                if connected {
                    banner.hide()
                } else {
                    banner.show(in: window)
                }
            }
            .store(in: &cancellables)
    }
}
