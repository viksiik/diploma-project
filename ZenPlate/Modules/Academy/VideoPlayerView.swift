import SwiftUI
import AVKit
import Combine

struct VideoPlayerView: View {
    let video: AcademyVideo

    @ObservedObject private var settings = AppSettings.shared
    @State private var player: AVPlayer?
    @State private var loadError: String?
    @State private var statusObserver: NSKeyValueObservation?
    @State private var hasIncrementedView = false

    private let service = AcademyService()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                videoSection
                titleSection
                metaRow
                descriptionSection
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { setupPlayer() }
        .onDisappear {
            player?.pause()
            statusObserver?.invalidate()
        }
    }

    private var videoSection: some View {
        Group {
            if let err = loadError {
                ZStack {
                    RoundedRectangle(cornerRadius: 16).fill(Color.black)
                    VStack(spacing: 8) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.title2).foregroundColor(.yellow)
                        Text(L.t("video.loadError"))
                            .font(.subheadline).foregroundColor(.white)
                        Text(err)
                            .font(.caption2).foregroundColor(.white.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                }
                .frame(height: 240)
            } else if let player {
                VideoPlayer(player: player)
                    .frame(height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 16).fill(Color.black)
                    ProgressView().tint(.white)
                }
                .frame(height: 240)
            }
        }
    }

    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let cat = AcademyCategory(rawValue: video.category) {
                Text(cat.title.uppercased())
                    .font(.caption.bold())
                    .foregroundColor(AppColor.primaryBlue)
            }
            Text(video.title)
                .font(.title2.bold())
                .foregroundColor(AppColor.textMain)
        }
    }

    private var metaRow: some View {
        HStack(spacing: 12) {
            if let chef = video.chefName, !chef.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "person.crop.circle.fill")
                        .foregroundColor(AppColor.primaryBlue)
                    Text(chef).font(.subheadline)
                }
            }
            if let difficulty = VideoDifficulty(rawValue: video.difficulty) {
                HStack(spacing: 4) {
                    Circle().fill(Color(hex: difficulty.hexColor)).frame(width: 8, height: 8)
                    Text(difficulty.title).font(.subheadline)
                }
            }
            Spacer()
            HStack(spacing: 4) {
                Image(systemName: "clock").font(.caption)
                Text(video.formattedDuration).font(.subheadline)
            }
            .foregroundColor(.gray)
        }
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(L.t("video.description")).font(.headline)
            Text(video.description)
                .font(.body)
                .foregroundColor(.gray)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 14).fill(AppColor.cardBackground)
        )
    }

    private func setupPlayer() {
        let raw = video.videoURL.trimmingCharacters(in: .whitespacesAndNewlines)
        print("🎬 Video URL raw: '\(raw)'")
        print("🎬 Video URL length: \(raw.count)")

        guard let url = URL(string: raw) else {
            loadError = L.t("video.invalidURL", raw)
            return
        }

        let item = AVPlayerItem(url: url)
        let avPlayer = AVPlayer(playerItem: item)

        statusObserver = item.observe(\.status, options: [.new]) { item, _ in
            DispatchQueue.main.async {
                switch item.status {
                case .readyToPlay:
                    print("✅ Player ready")
                    avPlayer.play()
                case .failed:
                    let msg = item.error?.localizedDescription ?? "unknown error"
                    print("❌ Player failed: \(msg)")
                    loadError = msg
                case .unknown:
                    print("⏳ Player status unknown")
                @unknown default:
                    break
                }
            }
        }

        player = avPlayer

        if !hasIncrementedView, let videoId = video.id {
            hasIncrementedView = true
            Task { try? await service.incrementViewCount(videoId: videoId) }
        }
    }
}
