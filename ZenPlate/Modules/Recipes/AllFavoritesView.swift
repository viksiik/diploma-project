import SwiftUI
import FirebaseAuth
import Combine

struct AllFavoritesView: View {
    @ObservedObject private var settings = AppSettings.shared
    @StateObject private var viewModel = AllFavoritesViewModel()

    @State private var searchText = ""
    @State private var selectedCategory: RecipeCategory? = nil
    @State private var selectedRecipe: Recipe? = nil
    @State private var showRecipeDetail = false

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    private var filtered: [Recipe] {
        viewModel.recipes.filter { recipe in
            let matchesSearch = searchText.isEmpty
                || recipe.title.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategory == nil
                || recipe.category == selectedCategory?.rawValue
            return matchesSearch && matchesCategory
        }
    }

    var body: some View {

        VStack(spacing: 0) {
            categoriesStrip
                .padding(.vertical, 10)
                .background(AppColor.background)

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    if !viewModel.isLoading {
                        Text("\(filtered.count) \(L.t("home.favoritesTitle").lowercased())")
                            .font(.caption)
                            .foregroundColor(.gray)
                            .padding(.horizontal)
                    }

                    if viewModel.isLoading && viewModel.recipes.isEmpty {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(0..<4, id: \.self) { _ in
                                RecipeCardSkeleton()
                            }
                        }
                        .padding(.horizontal)
                    } else if filtered.isEmpty {
                        emptyState
                    } else {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(filtered) { recipe in
                                Button {
                                    selectedRecipe = recipe
                                    showRecipeDetail = true
                                } label: {
                                    RecipeCard(recipe: recipe)
                                        .overlay(alignment: .topTrailing) {
                                            Image(systemName: "heart.fill")
                                                .font(.caption.bold())
                                                .foregroundColor(.red)
                                                .padding(8)
                                        }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.top, 12)
                .padding(.bottom, 40)
            }
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationTitle(L.t("home.favoritesTitle"))
        .navigationBarTitleDisplayMode(.inline)
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: L.t("common.search")
        )
        .navigationDestination(isPresented: $showRecipeDetail) {
            if let recipe = selectedRecipe {
                RecipeDetailView(recipe: recipe)
            }
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
    }

    private var categoriesStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                CategoryChip(
                    title: L.t("common.all"),
                    icon: "square.grid.2x2.fill",
                    isSelected: selectedCategory == nil
                ) { selectedCategory = nil }

                ForEach(RecipeCategory.allCases) { cat in
                    CategoryChip(
                        title: cat.title,
                        icon: cat.icon,
                        isSelected: selectedCategory == cat
                    ) {
                        selectedCategory = (selectedCategory == cat) ? nil : cat
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: searchText.isEmpty ? "heart.slash" : "magnifyingglass")
                .font(.system(size: 52))
                .foregroundColor(AppColor.primaryBlue.opacity(0.3))
            Text(searchText.isEmpty
                 ? L.t("home.emptyFavorites")
                 : L.t("common.noResults"))
                .font(.title3.bold())
                .foregroundColor(AppColor.textMain)
            Text(searchText.isEmpty
                 ? L.t("home.emptyFavoritesHint")
                 : L.t("common.noResultsHint"))
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .padding(.horizontal)
    }
}

@MainActor
final class AllFavoritesViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let recipeService = RecipeService()
    private let userService = UserService()

    func load() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let profile = try await userService.fetchProfile(userId: userId)
            recipes = try await recipeService.fetchFavorites(recipeIds: profile.favoriteRecipes)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
