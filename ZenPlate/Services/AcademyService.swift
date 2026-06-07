import Foundation
import Combine
import FirebaseFirestore

@MainActor
final class AcademyService: ObservableObject {
    private let db = Firestore.firestore()
    private var collection: CollectionReference { db.collection("academyVideos") }

    func fetchAll() async throws -> [AcademyVideo] {
        let snapshot = try await collection
            .order(by: "createdAt", descending: true)
            .getDocuments()
        return try snapshot.documents.compactMap { try $0.data(as: AcademyVideo.self) }
    }

    func incrementViewCount(videoId: String) async throws {
        try await collection.document(videoId).updateData([
            "viewCount": FieldValue.increment(Int64(1))
        ])
    }
}
