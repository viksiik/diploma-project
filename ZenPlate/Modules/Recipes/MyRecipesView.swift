import SwiftUI
import Combine
import FirebaseAuth

@MainActor
final class MyRecipesViewModel: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let service = RecipeService()

    func load() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            recipes = try await service.fetchUserRecipes(userId: userId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func delete(_ recipe: Recipe) async {
        guard let id = recipe.id else { return }
        do {
            try await service.deleteRecipe(id: id)
            recipes.removeAll { $0.id == id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct MyRecipesView: View {
    @ObservedObject private var settings = AppSettings.shared
    @StateObject private var viewModel = MyRecipesViewModel()

    @State private var selectedFilter: RecipeFilter = .all
    @State private var searchText = ""
    @State private var showCreateRecipe = false

    enum RecipeFilter: String, CaseIterable {
        case all, publicOnly, privateOnly

        var title: String {
            switch self {
            case .all:         return L.t("myRecipes.filterAll")
            case .publicOnly:  return L.t("myRecipes.filterPublic")
            case .privateOnly: return L.t("myRecipes.filterPrivate")
            }
        }
        var icon: String {
            switch self {
            case .all:         return "square.grid.2x2.fill"
            case .publicOnly:  return "globe"
            case .privateOnly: return "lock.fill"
            }
        }
    }

    private var filtered: [Recipe] {
        viewModel.recipes.filter { recipe in
            let matchesSearch = searchText.isEmpty
                || recipe.title.localizedCaseInsensitiveContains(searchText)
            let matchesFilter: Bool
            switch selectedFilter {
            case .all:         matchesFilter = true
            case .publicOnly:  matchesFilter = recipe.isPublic
            case .privateOnly: matchesFilter = !recipe.isPublic
            }
            return matchesSearch && matchesFilter
        }
    }

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(RecipeFilter.allCases, id: \.rawValue) { filter in
                            CategoryChip(
                                title: filter.title,
                                icon: filter.icon,
                                isSelected: selectedFilter == filter
                            ) { selectedFilter = filter }
                        }
                    }
                    .padding(.horizontal)
                }

                if !viewModel.isLoading {
                    HStack(spacing: 16) {
                        statBadge(
                            count: viewModel.recipes.filter { $0.isPublic }.count,
                            label: L.t("myRecipes.filterPublic"),
                            icon: "globe",
                            color: AppColor.primaryBlue
                        )
                        statBadge(
                            count: viewModel.recipes.filter { !$0.isPublic }.count,
                            label: L.t("myRecipes.filterPrivate"),
                            icon: "lock.fill",
                            color: .orange
                        )
                        Spacer()
                        Text("\(filtered.count) \(L.t("myRecipes.total"))")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)
                }

                if viewModel.isLoading && viewModel.recipes.isEmpty {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(0..<6, id: \.self) { _ in RecipeCardSkeleton() }
                    }
                    .padding(.horizontal)
                } else if filtered.isEmpty {
                    emptyState
                } else {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(filtered) { recipe in
                            NavigationLink(value: recipe) {
                                MyRecipeCard(recipe: recipe)
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                Button(role: .destructive) {
                                    Task { await viewModel.delete(recipe) }
                                } label: {
                                    Label(L.t("common.delete"), systemImage: "trash")
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.top, 12)
            .padding(.bottom, 100)
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationTitle(L.t("tab.myRecipes"))
        .navigationBarTitleDisplayMode(.inline)
        .searchable(
            text: $searchText,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: L.t("common.search")
        )
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showCreateRecipe = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(AppColor.primaryBlue)
                }
            }
        }
        .sheet(isPresented: $showCreateRecipe) {
            CreateRecipeView()
        }
        .onChange(of: showCreateRecipe) { _, isShowing in
            if !isShowing { Task { await viewModel.load() } }
        }
        .task { await viewModel.load() }
        .refreshable { await viewModel.load() }
        .alert(
            L.t("common.error"),
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            ),
            actions: { Button(L.t("common.ok")) { viewModel.errorMessage = nil } },
            message: { Text(viewModel.errorMessage ?? "") }
        )
    }

    private func statBadge(count: Int, label: String, icon: String, color: Color) -> some View {
        HStack(spacing: 5) {
            Image(systemName: icon).font(.caption2).foregroundColor(color)
            Text("\(count)").font(.caption.bold()).foregroundColor(color)
            Text(label).font(.caption2).foregroundColor(.gray)
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(Capsule().fill(color.opacity(0.1)))
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: searchText.isEmpty ? "book.closed" : "magnifyingglass")
                .font(.system(size: 52))
                .foregroundColor(AppColor.primaryBlue.opacity(0.3))
            Text(L.t("myRecipes.empty"))
                .font(.title3.bold())
                .foregroundColor(AppColor.textMain)
            Text(L.t("myRecipes.emptyHint"))
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
            if searchText.isEmpty && selectedFilter == .all {
                Button {
                    showCreateRecipe = true
                } label: {
                    HStack {
                        Image(systemName: "plus")
                        Text(L.t("myRecipes.createFirst"))
                    }
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 20).padding(.vertical, 12)
                    .background(Capsule().fill(AppColor.primaryBlue))
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60).padding(.horizontal)
    }
}

struct MyRecipeCard: View {
    let recipe: Recipe

    var body: some View {
        ZStack(alignment: .topTrailing) {
            RecipeCard(recipe: recipe)

            Image(systemName: recipe.isPublic ? "globe" : "lock.fill")
                .font(.caption2.weight(.bold))
                .foregroundColor(.white)
                .padding(6)
                .background(Circle().fill(recipe.isPublic ? AppColor.primaryBlue : Color.orange))
                .padding(8)
        }
    }
}
