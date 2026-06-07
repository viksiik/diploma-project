import SwiftUI

struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.caption.weight(.semibold))
                Text(title).font(.subheadline.weight(.medium))
            }
            .foregroundColor(isSelected ? .white : AppColor.primaryBlue)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .background(
                Capsule().fill(
                    isSelected ? AppColor.primaryBlue : AppColor.primaryBlue.opacity(0.1)
                )
            )
        }
        .buttonStyle(.plain)
    }
}

struct FeaturedVideoCard: View {
    let video: AcademyVideo

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: URL(string: video.thumbnailURL)) { phase in
                if case .success(let img) = phase {
                    img.resizable().scaledToFill()
                } else {
                    Color.gray.opacity(0.15)
                }
            }
            .frame(height: 200)
            .frame(maxWidth: .infinity)
            .clipped()

            LinearGradient(
                colors: [.black.opacity(0.75), .clear],
                startPoint: .bottom, endPoint: .top
            )

            Circle()
                .fill(.white.opacity(0.95))
                .frame(width: 56, height: 56)
                .overlay(
                    Image(systemName: "play.fill")
                        .font(.title2)
                        .foregroundColor(AppColor.primaryBlue)
                        .offset(x: 2)
                )
                .shadow(radius: 6)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill").font(.caption2)
                    Text(L.t("academy.featuredBadge")).font(.caption.bold())
                }
                .foregroundColor(.white)
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(Capsule().fill(AppColor.primaryBlue))

                Text(video.title)
                    .font(.title3.bold())
                    .foregroundColor(.white)
                    .lineLimit(2)
            }
            .padding()
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }
}

struct VideoListCard: View {
    let video: AcademyVideo

    var body: some View {
        HStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {
                AsyncImage(url: URL(string: video.thumbnailURL)) { phase in
                    if case .success(let img) = phase {
                        img.resizable().scaledToFill()
                    } else {
                        ZStack {
                            Color.gray.opacity(0.15)
                            Image(systemName: "play.rectangle").foregroundColor(.gray)
                        }
                    }
                }
                .frame(width: 130, height: 90)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Text(video.formattedDuration)
                    .font(.caption2.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(Capsule().fill(Color.black.opacity(0.7)))
                    .padding(6)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(video.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColor.textMain)
                    .lineLimit(2)

                if let chef = video.chefName, !chef.isEmpty {
                    Text(chef).font(.caption).foregroundColor(.gray)
                }

                HStack(spacing: 6) {
                    if let difficulty = VideoDifficulty(rawValue: video.difficulty) {
                        HStack(spacing: 3) {
                            Circle().fill(Color(hex: difficulty.hexColor)).frame(width: 6, height: 6)
                            Text(difficulty.title).font(.caption2)
                        }
                        .foregroundColor(.gray)
                    }
                    Text("·").foregroundColor(.gray)
                    Text(L.t("academy.viewCount", video.viewCount))
                        .font(.caption2).foregroundColor(.gray)
                }
            }

            Spacer()
        }
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(AppColor.cardBackground)
                .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
        )
    }
}
