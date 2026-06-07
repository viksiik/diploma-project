import Foundation
import Combine

@MainActor
final class AcademyViewModel: ObservableObject {
    @Published var allVideos: [AcademyVideo] = []
    @Published var selectedCategory: AcademyCategory? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let service = AcademyService()

    var filteredVideos: [AcademyVideo] {
        guard let selected = selectedCategory else { return allVideos }
        return allVideos.filter { $0.category == selected.rawValue }
    }

    var featuredVideo: AcademyVideo? {
        allVideos.first(where: { $0.isFeatured })
    }

    func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            allVideos = try await service.fetchAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
