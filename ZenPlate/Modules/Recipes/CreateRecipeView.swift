import SwiftUI
import PhotosUI

struct CreateRecipeView: View {
    @StateObject private var viewModel: CreateRecipeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPhotoItem: PhotosPickerItem? = nil

    var onSaved: ((Recipe) -> Void)?

    init(editing recipe: Recipe? = nil, onSaved: ((Recipe) -> Void)? = nil) {
        _viewModel = StateObject(wrappedValue: CreateRecipeViewModel(editing: recipe))
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            Form {
                basicSection
                photoSection
                ingredientsSection
                stepsSection
                publishSection
            }
            .navigationTitle(viewModel.isEditMode ? L.t("create.editTitle") : L.t("create.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    if viewModel.isSaving {
                        ProgressView()
                    } else {
                        Button(L.t("common.save")) {
                            Task { await viewModel.save() }
                        }
                        .disabled(!viewModel.canSave)
                    }
                }
            }
            .onChange(of: viewModel.savedSuccessfully) { _, success in
                if success {
                    if let updated = viewModel.savedRecipe {
                        onSaved?(updated)
                    }
                    dismiss()
                }
            }
            .onChange(of: selectedPhotoItem) { _, item in
                Task {
                    guard let item else { return }
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let uiImage = UIImage(data: data) {
                        viewModel.selectedImage = uiImage
                        viewModel.selectedImageData = data
                    }
                }
            }
            .alert(L.t("common.error"),
                   isPresented: Binding(
                       get: { viewModel.errorMessage != nil },
                       set: { if !$0 { viewModel.errorMessage = nil } }
                   ),
                   actions: {
                       Button(L.t("common.ok")) { viewModel.errorMessage = nil }
                   },
                   message: { Text(viewModel.errorMessage ?? "") })
        }
    }

    private var basicSection: some View {
        Section(L.t("create.basic")) {
            TextField(L.t("create.name"), text: $viewModel.title)
            TextField(L.t("create.description"), text: $viewModel.description, axis: .vertical)
                .lineLimit(2...5)
            Picker(L.t("create.category"), selection: $viewModel.category) {
                ForEach(RecipeCategory.allCases) { cat in
                    Text(cat.title).tag(cat)
                }
            }
            Stepper(L.t("create.time", viewModel.cookingTime),
                    value: $viewModel.cookingTime, in: 5...600, step: 5)
            Stepper(L.t("create.servingsLabel", viewModel.servings),
                    value: $viewModel.servings, in: 1...20)
        }
    }

    private var photoSection: some View {
        Section(L.t("create.photo")) {
            if let image = viewModel.selectedImage {
                ZStack(alignment: .topTrailing) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity)
                        .frame(height: 180)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .listRowInsets(EdgeInsets())

                    Button {
                        viewModel.selectedImage = nil
                        viewModel.selectedImageData = nil
                        selectedPhotoItem = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.white, Color.black.opacity(0.5))
                            .padding(10)
                    }
                }
                .padding(.vertical, 4)
            }

            PhotosPicker(selection: $selectedPhotoItem, matching: .images, photoLibrary: .shared()) {
                Label(
                    viewModel.selectedImage == nil
                        ? L.t("create.pickPhoto")
                        : L.t("create.changePhoto"),
                    systemImage: "photo.on.rectangle.angled"
                )
                .foregroundColor(AppColor.primaryBlue)
            }

        }
    }

    private var ingredientsSection: some View {
        Section {
            ForEach($viewModel.ingredients) { $ing in
                IngredientInputRow(
                    ingredient: $ing,
                    onMainTap: { viewModel.setMainIngredient(id: ing.id) }
                )
            }
            .onDelete { viewModel.removeIngredient(at: $0) }

            Button {
                viewModel.addIngredient()
            } label: {
                Label(L.t("create.addIngredient"), systemImage: "plus.circle.fill")
            }
        } header: {
            Text(L.t("create.ingredients"))
        } footer: {
            Text(L.t("create.ingredientFooter"))
        }
    }

    private var stepsSection: some View {
        Section(L.t("create.steps")) {
            ForEach($viewModel.steps.indices, id: \.self) { idx in
                HStack(alignment: .top) {
                    Text("\(idx + 1).").bold()
                    TextField(L.t("create.stepDescription"), text: $viewModel.steps[idx], axis: .vertical)
                        .lineLimit(1...5)
                }
            }
            .onDelete { viewModel.removeStep(at: $0) }

            Button {
                viewModel.addStep()
            } label: {
                Label(L.t("create.addStep"), systemImage: "plus.circle.fill")
            }
        }
    }

    private var publishSection: some View {
        Section {
            Toggle(L.t("create.publish"), isOn: $viewModel.isPublic)
        } footer: {
            Text(L.t("create.publishHint"))
        }
    }
}

struct IngredientInputRow: View {
    @Binding var ingredient: Ingredient
    var onMainTap: () -> Void

    private var units: [String] {
        [
            L.t("unit.g"), L.t("unit.ml"), L.t("unit.pcs"),
            L.t("unit.tbsp"), L.t("unit.tsp"), L.t("unit.cup")
        ]
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                TextField(L.t("create.ingredientName"), text: $ingredient.name)
                Button(action: onMainTap) {
                    Image(systemName: ingredient.isMain ? "star.fill" : "star")
                        .foregroundColor(ingredient.isMain ? .yellow : .gray)
                }
                .buttonStyle(.borderless)
            }
            HStack {
                TextField(L.t("create.ingredientAmount"), value: $ingredient.amount, format: .number)
                    .keyboardType(.decimalPad)
                    .frame(maxWidth: 100)
                Picker("", selection: $ingredient.unit) {
                    ForEach(units, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.menu)
                Spacer()
            }
        }
        .padding(.vertical, 4)
    }
}
