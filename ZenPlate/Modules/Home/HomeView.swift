import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager
    @ObservedObject private var settings = AppSettings.shared
    @StateObject private var viewModel = HomeViewModel()
    @State private var showCreateRecipe = false
    @State private var showSettings = false
    @State private var showAllRecipes = false
    @State private var showAllFavorites = false
    @State private var showAcademy = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 25) {

                headerSection

                SectionHeader(title: L.t("home.allRecipes")) {
                    showAllRecipes = true
                }
                RecipeHorizontalScroll(
                    recipes: viewModel.allRecipes,
                    isLoading: viewModel.isLoading
                )

                SectionHeader(title: L.t("home.favorites")) {
                    showAllFavorites = true
                }
                if viewModel.favoriteRecipes.isEmpty && !viewModel.isLoading {
                    EmptyFavoritesPlaceholder()
                } else {
                    RecipeHorizontalScroll(
                        recipes: viewModel.favoriteRecipes,
                        isLoading: viewModel.isLoading
                    )
                }
            }
            .padding(.top, 20)
            .padding(.bottom, 30)
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(for: Recipe.self) { recipe in
            RecipeDetailView(recipe: recipe)
        }
        .navigationDestination(isPresented: $showAllRecipes) {
            AllRecipesView()
        }
        .navigationDestination(isPresented: $showAllFavorites) {
            AllFavoritesView()
        }
        .navigationDestination(isPresented: $showAcademy) {
            AcademyView()
        }
        .sheet(isPresented: $showCreateRecipe) {
            CreateRecipeView()
        }
        .task {
            await viewModel.loadHomeData()
        }
        .refreshable {
            await viewModel.loadHomeData()
        }
        .alert(
            L.t("common.error"),
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            ),
            actions: {
                Button(L.t("common.ok")) { viewModel.errorMessage = nil }
            },
            message: {
                Text(viewModel.errorMessage ?? "")
            }
        )
        .sheet(isPresented: $showSettings) {
            SettingsView()
                .preferredColorScheme(settings.theme.colorScheme)
        }
    }
    
    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(L.t("home.goodDay"))
                    .font(.subheadline)
                    .foregroundColor(.gray)
                Text(greetingText)
                    .font(.title.bold())
                    .foregroundColor(AppColor.textMain)
                    .redacted(reason: viewModel.userName.isEmpty && viewModel.isLoading ? .placeholder : [])
            }

            Spacer()

            HStack(spacing: 12) {
                HeaderIconButton(icon: "play.rectangle.fill") {
                    showAcademy = true
                }
                HeaderIconButton(icon: "gearshape.fill") {
                    showSettings = true
                }
            }
        }
        .padding(.horizontal)
    }

    private var greetingText: String {
        if viewModel.userName.isEmpty {
            return L.t("home.helloFriend")
        }
        return L.t("home.hello", viewModel.userName)
    }
}

struct HeaderIconButton: View {
    let icon: String
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(AppColor.primaryBlue)
                .frame(width: 40, height: 40)
                .background(AppColor.primaryBlue.opacity(0.1))
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

struct SectionHeader: View {
    let title: String
    var onSeeAll: () -> Void = {}

    var body: some View {
        HStack {
            Text(title)
                .font(.title3.bold())
                .foregroundColor(AppColor.textMain)
            Spacer()
            Button(action: onSeeAll) {
                Text(L.t("home.seeAll"))
                    .font(.footnote)
                    .foregroundColor(AppColor.primaryBlue)
            }
        }
        .padding(.horizontal)
    }
}

#Preview {
    HomeView()
        .environmentObject(AuthManager())
}
