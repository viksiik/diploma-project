import SwiftUI

struct AddShoppingItemSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var settings = AppSettings.shared

    @State private var name: String = ""
    @State private var amount: Double = 1
    @State private var category: IngredientCategory = .other
    @State private var suggestions: [CatalogIngredient] = []

    private var units: [String] {
        [
            L.t("unit.pcs"), L.t("unit.g"), L.t("unit.kg"),
            L.t("unit.ml"), L.t("unit.l"), L.t("unit.tbsp"),
            L.t("unit.tsp"), L.t("unit.pack"), L.t("unit.clove"), L.t("unit.bunch")
        ]
    }
    @State private var unit: String = L.t("unit.pcs")

    let onAdd: (String, Double, String, IngredientCategory) -> Void

    var body: some View {
        NavigationStack {
            Form {
                Section(L.t("shopping.itemName")) {
                    TextField(L.t("shopping.itemNamePlaceholder"), text: $name)
                        .onChange(of: name) { _, newValue in
                            suggestions = IngredientCatalog.search(newValue)
                        }

                    ForEach(suggestions) { item in
                        Button { apply(item) } label: {
                            HStack(spacing: 10) {
                                Text(item.icon).font(.title3)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(item.name)
                                        .font(.subheadline.weight(.medium))
                                        .foregroundColor(AppColor.textMain)
                                    HStack(spacing: 6) {
                                        Text(item.category.title)
                                            .font(.caption2).foregroundColor(.gray)
                                        if item.isPerishable {
                                            HStack(spacing: 2) {
                                                Image(systemName: "leaf.fill").font(.caption2)
                                                Text(L.t("shopping.fresh")).font(.caption2)
                                            }
                                            .foregroundColor(.green)
                                        }
                                    }
                                }
                                Spacer()
                                Image(systemName: "arrow.up.left")
                                    .foregroundColor(AppColor.primaryBlue)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                Section(L.t("shopping.amount")) {
                    HStack {
                        TextField(L.t("shopping.amount"), value: $amount, format: .number)
                            .keyboardType(.decimalPad)
                        Picker("", selection: $unit) {
                            ForEach(units, id: \.self) { Text($0).tag($0) }
                        }
                        .pickerStyle(.menu)
                    }
                }

                Section(L.t("shopping.category")) {
                    Picker(L.t("shopping.category"), selection: $category) {
                        ForEach(IngredientCategory.allCases) { Text($0.title).tag($0) }
                    }
                }
            }
            .navigationTitle(L.t("shopping.addItem"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("common.cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L.t("common.add")) {
                        let trimmed = name.trimmingCharacters(in: .whitespaces)
                        guard !trimmed.isEmpty else { return }
                        onAdd(trimmed, amount, unit, category)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func apply(_ item: CatalogIngredient) {
        name = item.name
        unit = item.defaultUnit
        category = item.category
        suggestions = []
    }
}
