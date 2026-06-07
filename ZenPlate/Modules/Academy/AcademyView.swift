import SwiftUI

struct AcademyView: View {
    @ObservedObject private var settings = AppSettings.shared
    @StateObject private var viewModel = AcademyViewModel()
    @State private var selectedVideo: AcademyVideo? = nil
    @State private var showVideoDetail = false

    var body: some View {
       
        VStack(spacing: 0) {
            categoriesStrip
                .padding(.vertical, 10)
                .background(AppColor.background)

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header

                    if let featured = viewModel.featuredVideo,
                       viewModel.selectedCategory == nil {
                        Button {
                            selectedVideo = featured
                            showVideoDetail = true
                        } label: {
                            FeaturedVideoCard(video: featured)
                        }
                        .buttonStyle(.plain)
                    }

                    videosListSection
                }
                .padding(.horizontal)
                .padding(.bottom, 100)
            }
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationTitle(L.t("academy.title"))
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showVideoDetail) {
            if let video = selectedVideo {
                VideoPlayerView(video: video)
            }
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L.t("academy.learn"))
                .font(.title.bold())
                .foregroundColor(AppColor.textMain)
            Text(L.t("academy.subtitle"))
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 8)
    }

    private var categoriesStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                CategoryChip(
                    title: L.t("academy.all"),
                    icon: "square.grid.2x2.fill",
                    isSelected: viewModel.selectedCategory == nil
                ) { viewModel.selectedCategory = nil }

                ForEach(AcademyCategory.allCases) { cat in
                    CategoryChip(
                        title: cat.title,
                        icon: cat.icon,
                        isSelected: viewModel.selectedCategory == cat
                    ) {
                        viewModel.selectedCategory =
                            (viewModel.selectedCategory == cat) ? nil : cat
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var videosListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(viewModel.selectedCategory?.title ?? L.t("academy.allLessons"))
                    .font(.title3.bold())
                Spacer()
                Text("\(viewModel.filteredVideos.count)")
                    .font(.caption.bold())
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(Capsule().fill(Color.gray.opacity(0.1)))
            }

            if viewModel.filteredVideos.isEmpty && !viewModel.isLoading {
                VStack(spacing: 8) {
                    Image(systemName: "play.rectangle")
                        .font(.largeTitle)
                        .foregroundColor(.gray.opacity(0.5))
                    Text(L.t("academy.empty"))
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 30)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.filteredVideos) { video in
                        Button {
                            selectedVideo = video
                            showVideoDetail = true
                        } label: {
                            VideoListCard(video: video)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}
