import SwiftUI

struct RecipeDetailView: View {
    @StateObject private var viewModel: RecipeDetailViewModel
    @ObservedObject private var settings = AppSettings.shared
    @ObservedObject private var timerManager = TimerManager.shared
    @Environment(\.dismiss) private var dismiss

    @State private var showTimer = false
    @State private var showEditSheet = false
    @State private var showDeleteConfirm = false

    init(recipe: Recipe) {
        _viewModel = StateObject(wrappedValue: RecipeDetailViewModel(recipe: recipe))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                heroImage
                titleBlock
                metaRow
                servingsControl
                ingredientsSection
                stepsSection
            }
            .padding(.horizontal)
            .padding(.bottom, 100)
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                HStack(spacing: 4) {

                    if viewModel.isAuthor {
                        Button {
                            showEditSheet = true
                        } label: {
                            Image(systemName: "pencil")
                                .foregroundColor(AppColor.primaryBlue)
                        }

                        Button {
                            showDeleteConfirm = true
                        } label: {
                            if viewModel.isDeleting {
                                ProgressView()
                            } else {
                                Image(systemName: "trash")
                                    .foregroundColor(.red)
                            }
                        }
                        .disabled(viewModel.isDeleting)
                    }

                    Button {
                        Task { await viewModel.toggleFavorite() }
                    } label: {
                        Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                            .foregroundColor(viewModel.isFavorite ? .red : AppColor.primaryBlue)
                    }
                    .disabled(viewModel.isProcessingFavorite)
                }
            }
        }
        .task { await viewModel.loadFavoriteState() }
        .sheet(isPresented: $showEditSheet) {
            CreateRecipeView(editing: viewModel.originalRecipe) { updated in
                viewModel.applyEdit(updated)
            }
        }
        .confirmationDialog(
            L.t("recipe.deleteConfirmTitle"),
            isPresented: $showDeleteConfirm,
            titleVisibility: .visible
        ) {
            Button(L.t("common.delete"), role: .destructive) {
                Task {
                    let ok = await viewModel.deleteRecipe()
                    if ok { dismiss() }
                }
            }
            Button(L.t("common.cancel"), role: .cancel) {}
        } message: {
            Text(L.t("recipe.deleteConfirmMessage"))
        }
        .alert(
            L.t("common.error"),
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            ),
            actions: { Button(L.t("common.ok")) { viewModel.errorMessage = nil } },
            message: { Text(viewModel.errorMessage ?? "") }
        )
        .sheet(isPresented: $showTimer) {
            CookingTimerView(timerManager: timerManager)
                .presentationDetents([.medium])
                .presentationDragIndicator(.hidden)
                .preferredColorScheme(settings.theme.colorScheme)
        }
    }

    private var heroImage: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.gray.opacity(0.15))
                .frame(height: 240)

            if let urlString = viewModel.originalRecipe.imageURL {
                RecipeImage(urlString: urlString)
                    .frame(height: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 24))
            } else {
                Image(systemName: "fork.knife").font(.largeTitle).foregroundColor(.gray)
            }
        }
    }

    private var titleBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text((RecipeCategory(rawValue: viewModel.originalRecipe.category)?.title ?? viewModel.originalRecipe.category).uppercased())
                .font(.caption).foregroundColor(AppColor.primaryBlue)
            Text(viewModel.originalRecipe.title)
                .font(.title.bold())
                .foregroundColor(AppColor.textMain)
            Text(viewModel.originalRecipe.description)
                .font(.subheadline)
                .foregroundColor(.gray)
        }
    }

    private var metaRow: some View {
        HStack(spacing: 12) {
            MetaPill(icon: "clock", value: L.t("recipe.minutes", viewModel.originalRecipe.cookingTime))
            MetaPill(icon: "person.2", value: L.t("recipe.portions", viewModel.displayedServings))
            Spacer()
            Button {
                let total = max(viewModel.originalRecipe.cookingTime, 1) * 60
                if !timerManager.isActive {
                    timerManager.start(
                        totalSeconds: total,
                        recipeName: viewModel.originalRecipe.title
                    )
                }
                showTimer = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: timerManager.isActive ? "timer.circle.fill" : "timer")
                    Text(timerManager.isActive ? timerManager.timeString : L.t("recipe.startTimer"))
                        .fontWeight(.semibold)
                }
                .font(.footnote)
                .foregroundColor(timerManager.isActive ? .white : AppColor.primaryBlue)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(
                    timerManager.isActive ? AppColor.primaryBlue : AppColor.primaryBlue.opacity(0.1)
                ))
            }
        }
    }
    
    private var servingsControl: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(L.t("recipe.servings"))
                    .font(.headline)
                Spacer()
                if viewModel.scalingFactor != 1.0 {
                    Button(L.t("recipe.reset")) { viewModel.resetScaling() }
                        .font(.footnote)
                        .foregroundColor(AppColor.primaryBlue)
                }
            }
            HStack(spacing: 12) {
                CircleStepButton(icon: "minus") {
                    viewModel.updateServings(max(1, viewModel.displayedServings - 1))
                }
                Text("\(viewModel.displayedServings)")
                    .font(.title2.bold())
                    .frame(minWidth: 40)
                CircleStepButton(icon: "plus") {
                    viewModel.updateServings(viewModel.displayedServings + 1)
                }
                Spacer()
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColor.primaryBlue.opacity(0.08))
        )
    }

    private var ingredientsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L.t("recipe.ingredients")).font(.title3.bold())
            ForEach(viewModel.scaledIngredients) { ing in
                IngredientRow(ingredient: ing)
            }
        }
    }

    private var stepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(L.t("recipe.preparation")).font(.title3.bold())
            ForEach(Array(viewModel.originalRecipe.steps.enumerated()), id: \.offset) { idx, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(idx + 1)")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(AppColor.primaryBlue))
                    Text(step).font(.body)
                }
            }
        }
    }
}

struct MetaPill: View {
    let icon: String
    let value: String
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon).foregroundColor(AppColor.primaryBlue)
            Text(value).font(.subheadline.weight(.medium))
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(Capsule().fill(Color.gray.opacity(0.1)))
    }
}

struct CircleStepButton: View {
    let icon: String
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundColor(.white)
                .frame(width: 36, height: 36)
                .background(Circle().fill(AppColor.primaryBlue))
        }
    }
}

struct IngredientRow: View {
    let ingredient: Ingredient
    var body: some View {
        HStack {
            Circle().fill(AppColor.primaryBlue.opacity(0.15)).frame(width: 8, height: 8)
            Text(ingredient.name).font(.body)
            Spacer()
            Text(formattedAmount).foregroundColor(.gray)
        }
        .padding(.vertical, 4)
    }
    private var formattedAmount: String {
        let value = ingredient.amount
        if value.truncatingRemainder(dividingBy: 1) == 0 {
            return "\(Int(value)) \(ingredient.unit)"
        }
        return String(format: "%.1f %@", value, ingredient.unit)
    }
}
