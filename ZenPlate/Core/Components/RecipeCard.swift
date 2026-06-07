import SwiftUI

struct RecipeCard: View {
    let recipe: Recipe

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.gray.opacity(0.15))
                    .frame(width: 160, height: 180)

                if let urlString = recipe.imageURL {
                    RecipeImage(urlString: urlString)
                        .frame(width: 160, height: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                } else {
                    Image(systemName: "fork.knife")
                        .font(.system(size: 32))
                        .foregroundColor(.gray)
                }
            }

            Text(recipe.title)
                .font(.subheadline.bold())
                .lineLimit(1)
                .foregroundColor(AppColor.textMain)

            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.caption2)
                Text(L.t("recipe.minutes", recipe.cookingTime))
                    .font(.caption)
            }
            .foregroundColor(.gray)
        }
        .frame(width: 160)
    }
}

struct RecipeImage: View {
    let urlString: String

    var body: some View {
        if urlString.hasPrefix("local://") {
            let filename = String(urlString.dropFirst("local://".count))
            let dir = FileManager.default
                .urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("recipe_images")
            let path = dir.appendingPathComponent(filename).path
            if let uiImage = UIImage(contentsOfFile: path) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "photo.slash")
                    .foregroundColor(.gray.opacity(0.6))
            }
        } else if let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image.resizable().scaledToFill()
                case .failure:
                    Image(systemName: "photo.slash")
                        .foregroundColor(.gray.opacity(0.6))
                case .empty:
                    ProgressView()
                @unknown default:
                    Image(systemName: "photo")
                        .foregroundColor(.gray)
                }
            }
        } else {
            Image(systemName: "fork.knife")
                .foregroundColor(.gray)
        }
    }
}

struct RecipeHorizontalScroll: View {
    let recipes: [Recipe]
    let isLoading: Bool

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 20) {
                if isLoading && recipes.isEmpty {
                    ForEach(0..<3, id: \.self) { _ in
                        RecipeCardSkeleton()
                    }
                } else {
                    ForEach(recipes) { recipe in
                        NavigationLink(value: recipe) {
                            RecipeCard(recipe: recipe)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

struct RecipeCardSkeleton: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.gray.opacity(0.15))
                .frame(width: 160, height: 180)
                .shimmer()
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.gray.opacity(0.15))
                .frame(width: 120, height: 14)
        }
        .frame(width: 160)
    }
}

extension View {
    func shimmer() -> some View {
        self.modifier(ShimmerModifier())
    }
}

struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0
    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    colors: [.clear, .white.opacity(0.4), .clear],
                    startPoint: .leading, endPoint: .trailing
                )
                .rotationEffect(.degrees(20))
                .offset(x: phase * 200 - 100)
                .mask(content)
            )
            .onAppear {
                withAnimation(.linear(duration: 1.2).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

struct EmptyFavoritesPlaceholder: View {
    @ObservedObject private var settings = AppSettings.shared
    var body: some View {
        HStack {
            Spacer()
            VStack(spacing: 6) {
                Image(systemName: "heart")
                    .font(.title2)
                    .foregroundColor(.gray.opacity(0.6))
                Text(L.t("home.emptyFavorites"))
                    .font(.footnote)
                    .foregroundColor(.gray)
                Text(L.t("home.emptyFavoritesHint"))
                    .font(.caption2)
                    .foregroundColor(.gray.opacity(0.7))
            }
            Spacer()
        }
        .padding(.vertical, 20)
    }
}
