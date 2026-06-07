import SwiftUI

struct RecipePickerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var recipes: [Recipe] = []
    @State private var searchText: String = ""
    @State private var isLoading: Bool = false

    let onPick: (Recipe) -> Void

    private let recipeService = RecipeService()

    var filteredRecipes: [Recipe] {
        guard !searchText.isEmpty else { return recipes }
        return recipes.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && recipes.isEmpty {
                    ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if recipes.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "tray").font(.largeTitle).foregroundColor(.gray)
                        Text(L.t("picker.empty"))
                            .foregroundColor(.gray).font(.subheadline)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List(filteredRecipes) { recipe in
                        Button {
                            onPick(recipe)
                        } label: {
                            HStack(spacing: 12) {
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.gray.opacity(0.15))
                                    .frame(width: 44, height: 44)
                                    .overlay(Image(systemName: "fork.knife").foregroundColor(.gray))
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(recipe.title)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundColor(AppColor.textMain)
                                    Text(L.t("picker.minPortions", recipe.cookingTime, recipe.servings))
                                        .font(.caption).foregroundColor(.gray)
                                }
                                Spacer()
                                Image(systemName: "plus.circle.fill")
                                    .foregroundColor(AppColor.primaryBlue)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .listStyle(.plain)
                }
            }
            .searchable(text: $searchText, prompt: L.t("picker.searchPrompt"))
            .navigationTitle(L.t("picker.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("common.cancel")) { dismiss() }
                }
            }
        }
        .task { await load() }
    }

    private func load() async {
        isLoading = true
        defer { isLoading = false }
        do {
            recipes = try await recipeService.fetchAllRecipes(limit: 100)
        } catch {
            print("RecipePicker error:", error)
        }
    }
}
