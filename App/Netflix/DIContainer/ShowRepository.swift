import Foundation
import DomainKit
import NetworkingKit

final class ShowRepository: ShowRepositoryProtocol {
    private let apiClient: APIServiceProtocol

    init(apiClient: APIServiceProtocol) {
        self.apiClient = apiClient
    }

    func fetchShows(page: Int) async throws -> [Show] {
        let dtos = try await apiClient.request(
            TVMazeEndpoint.shows(page: page),
            type: [TVMazeShowDTO].self,
            retryPolicy: .default
        )
        return dtos.map { $0.toDomain() }
    }

    func searchShows(query: String) async throws -> [Show] {
        let dtos = try await apiClient.request(
            TVMazeEndpoint.searchShows(query: query),
            type: [TVMazeSearchResultDTO].self,
            retryPolicy: .none
        )
        return dtos.map { $0.show.toDomain() }
    }

    func fetchShowDetails(id: Int) async throws -> Show {
        let dto = try await apiClient.request(
            TVMazeEndpoint.showDetails(id: id),
            type: TVMazeShowDTO.self,
            retryPolicy: .default
        )
        return dto.toDomain()
    }

    func fetchEpisodes(showId: Int) async throws -> [Episode] {
        let dtos = try await apiClient.request(
            TVMazeEndpoint.episodes(showId: showId),
            type: [TVMazeEpisodeDTO].self,
            retryPolicy: .default
        )
        return dtos.map { $0.toDomain() }
    }

    func fetchSchedule() async throws -> [Show] {
        let dtos = try await apiClient.request(
            TVMazeEndpoint.schedule,
            type: [TVMazeScheduleDTO].self,
            retryPolicy: .default
        )
        return dtos.map { $0.show.toDomain() }
    }
}

// MARK: - DTO to Domain Mapping

private extension TVMazeShowDTO {
    func toDomain() -> Show {
        Show(
            id: id,
            name: name,
            summary: summary,
            imageURL: image?.original,
            imageMediumURL: image?.medium,
            rating: rating?.average,
            genres: genres ?? [],
            premiered: premiered,
            status: status,
            language: language,
            runtime: runtime,
            officialSite: officialSite
        )
    }
}

private extension TVMazeEpisodeDTO {
    func toDomain() -> Episode {
        Episode(
            id: id,
            name: name,
            season: season,
            number: number,
            summary: summary,
            imageURL: image?.medium,
            runtime: runtime,
            airdate: airdate
        )
    }
}
