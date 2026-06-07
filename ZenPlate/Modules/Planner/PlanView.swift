import SwiftUI

struct PlanView: View {
    @ObservedObject private var settings = AppSettings.shared
    @ObservedObject var viewModel: PlanViewModel
    @State private var pickerMealType: MealType?
    @State private var showSaveCombo = false
    @State private var showBrowseCombos = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                weekHeader
                weekStrip
                selectedDayHeader

                ForEach(MealType.allCases) { type in
                    MealSection(
                        mealType: type,
                        recipes: viewModel.recipes(for: type),
                        servings: { id in viewModel.servings(for: id) },
                        onAdd: { pickerMealType = type },
                        onRemove: { recipeId in
                            Task { await viewModel.removeRecipe(recipeId, from: type) }
                        },
                        onServingsDelta: { recipeId, delta in
                            viewModel.updateServings(for: recipeId, delta: delta)
                        }
                    )
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 100)
        }
        .background(AppColor.background.ignoresSafeArea())
        .navigationTitle(L.t("plan.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button(L.t("common.today")) { viewModel.goToToday() }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColor.primaryBlue)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        showBrowseCombos = true
                    } label: {
                        Label(L.t("combo.browserTitle"), systemImage: "tray.and.arrow.down.fill")
                    }

                    Button {
                        showSaveCombo = true
                    } label: {
                        Label(L.t("combo.saveTitle"), systemImage: "tray.and.arrow.up.fill")
                    }
                    .disabled(viewModel.currentPlanIsEmpty)
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                        .foregroundColor(AppColor.primaryBlue)
                }
            }
        }
        .navigationDestination(for: Recipe.self) { recipe in
            RecipeDetailView(recipe: recipe)
        }
        .task { await viewModel.loadPlan() }
        .sheet(item: $pickerMealType) { mealType in
            RecipePickerSheet { recipe in
                Task {
                    await viewModel.addRecipe(recipe, to: mealType)
                    pickerMealType = nil
                }
            }
        }
        .sheet(isPresented: $showSaveCombo) {
            SaveComboSheet(isPresented: $showSaveCombo) { name in
                Task { await viewModel.saveCurrentAsCombo(name: name) }
            }
        }
        .sheet(isPresented: $showBrowseCombos) {
            MealComboBrowserSheet(viewModel: viewModel, isPresented: $showBrowseCombos)
        }
    }

    private var weekHeader: some View {
        HStack {
            Button { viewModel.goToPreviousWeek() } label: {
                Image(systemName: "chevron.left")
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(AppColor.primaryBlue.opacity(0.1)))
            }
            Spacer()
            Text(viewModel.weekRangeLabel)
                .font(.headline)
                .foregroundColor(AppColor.textMain)
            Spacer()
            Button { viewModel.goToNextWeek() } label: {
                Image(systemName: "chevron.right")
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(AppColor.primaryBlue.opacity(0.1)))
            }
        }
        .foregroundColor(AppColor.primaryBlue)
    }

    
    private var weekStrip: some View {
        HStack(spacing: 8) {
            ForEach(viewModel.weekDays, id: \.self) { day in
                DayChip(
                    date: day,
                    isSelected: day.isSameDay(as: viewModel.selectedDate),
                    isToday: day.isSameDay(as: Date())
                )
                .onTapGesture { viewModel.selectDate(day) }
            }
        }
    }

    private var selectedDayHeader: some View {
        HStack {
            Text(viewModel.selectedDateLabel)
                .font(.title3.bold())
                .foregroundColor(AppColor.textMain)
            Spacer()
            if viewModel.isLoading {
                ProgressView()
            }
        }
    }
}

struct DayChip: View {
    @ObservedObject private var settings = AppSettings.shared
    let date: Date
    let isSelected: Bool
    let isToday: Bool

    private var weekdayFormatter: DateFormatter {
        let f = DateFormatter()
        f.dateFormat = "EE"
        f.locale = settings.language.locale
        return f
    }

    var body: some View {
        VStack(spacing: 6) {
            Text(weekdayFormatter.string(from: date).uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundColor(isSelected ? .white : .gray)
            Text("\(Calendar.current.component(.day, from: date))")
                .font(.headline.bold())
                .foregroundColor(isSelected ? .white : AppColor.textMain)
            Circle()
                .fill(isToday ? (isSelected ? .white : AppColor.primaryBlue) : .clear)
                .frame(width: 4, height: 4)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(isSelected ? AppColor.primaryBlue : AppColor.cardBackground)
                .shadow(color: .black.opacity(isSelected ? 0.1 : 0.04), radius: 6, y: 2)
        )
    }
}

struct MealSection: View {
    let mealType: MealType
    let recipes: [Recipe]
    let servings: (String) -> Int
    let onAdd: () -> Void
    let onRemove: (String) -> Void
    let onServingsDelta: (String, Int) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: mealType.icon)
                    .foregroundColor(Color(hex: mealType.accentColor))
                Text(mealType.title)
                    .font(.headline)
                Spacer()
                Button(action: onAdd) {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text(L.t("common.add"))
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColor.primaryBlue)
                }
            }

            if recipes.isEmpty {
                EmptyMealSlot(mealType: mealType, onAdd: onAdd)
            } else {
                VStack(spacing: 10) {
                    ForEach(recipes) { recipe in
                        PlannedRecipeRow(
                            recipe: recipe,
                            servings: recipe.id.map { servings($0) } ?? recipe.servings,
                            onRemove: { if let id = recipe.id { onRemove(id) } },
                            onServingsDelta: { delta in if let id = recipe.id { onServingsDelta(id, delta) } }
                        )
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(AppColor.cardBackground)
                .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
        )
    }
}

struct EmptyMealSlot: View {
    let mealType: MealType
    let onAdd: () -> Void

    var body: some View {
        Button(action: onAdd) {
            HStack {
                Image(systemName: "plus.circle")
                Text(L.t("plan.schedule", mealType.title.lowercased()))
                Spacer()
            }
            .font(.subheadline)
            .foregroundColor(.gray)
            .padding(12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(
                        Color.gray.opacity(0.3),
                        style: StrokeStyle(lineWidth: 1, dash: [5])
                    )
            )
        }
    }
}

struct PlannedRecipeRow: View {
    let recipe: Recipe
    let servings: Int
    let onRemove: () -> Void
    let onServingsDelta: (Int) -> Void

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                NavigationLink(value: recipe) {
                    HStack(spacing: 12) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.15))
                            .frame(width: 50, height: 50)
                            .overlay(
                                Group {
                                    if let urlString = recipe.imageURL, let url = URL(string: urlString) {
                                        AsyncImage(url: url) { phase in
                                            if case .success(let img) = phase {
                                                img.resizable().scaledToFill()
                                            } else {
                                                Image(systemName: "fork.knife").foregroundColor(.gray)
                                            }
                                        }
                                        .frame(width: 50, height: 50)
                                        .clipShape(RoundedRectangle(cornerRadius: 10))
                                    } else {
                                        Image(systemName: "fork.knife").foregroundColor(.gray)
                                    }
                                }
                            )

                        VStack(alignment: .leading, spacing: 2) {
                            Text(recipe.title)
                                .font(.subheadline.weight(.semibold))
                                .lineLimit(1)
                                .foregroundColor(AppColor.textMain)
                            HStack(spacing: 4) {
                                Image(systemName: "clock").font(.caption2)
                                Text(L.t("recipe.minutes", recipe.cookingTime)).font(.caption)
                            }
                            .foregroundColor(.gray)
                        }
                    }
                }
                .buttonStyle(.plain)

                Spacer()

                Button(action: onRemove) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.gray)
                        .frame(width: 28, height: 28)
                        .background(Circle().fill(Color.gray.opacity(0.1)))
                }
            }

            HStack(spacing: 10) {
                Image(systemName: "person.2").font(.caption).foregroundColor(.gray)
                Text(L.t("plan.servings"))
                    .font(.caption)
                    .foregroundColor(.gray)
                Spacer()
                HStack(spacing: 8) {
                    Button { onServingsDelta(-1) } label: {
                        Image(systemName: "minus")
                            .font(.caption.weight(.bold))
                            .foregroundColor(servings > 1 ? AppColor.primaryBlue : .gray.opacity(0.4))
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(AppColor.primaryBlue.opacity(servings > 1 ? 0.1 : 0.05)))
                    }
                    .disabled(servings <= 1)

                    Text("\(servings)")
                        .font(.subheadline.bold())
                        .foregroundColor(AppColor.textMain)
                        .frame(minWidth: 24)

                    Button { onServingsDelta(1) } label: {
                        Image(systemName: "plus")
                            .font(.caption.weight(.bold))
                            .foregroundColor(AppColor.primaryBlue)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(AppColor.primaryBlue.opacity(0.1)))
                    }
                }
            }
            .padding(.leading, 62)
        }
    }
}
