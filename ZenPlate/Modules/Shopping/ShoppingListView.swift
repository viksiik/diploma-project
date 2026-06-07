import SwiftUI

struct ShoppingListView: View {
    @ObservedObject private var settings = AppSettings.shared
    @StateObject private var viewModel = ShoppingListViewModel()
    @State private var showAddSheet = false

    var body: some View {
        ZStack {
            AppColor.background.ignoresSafeArea()

            if viewModel.items.isEmpty && !viewModel.isLoading {
                emptyState
            } else {
                content
            }

            if viewModel.isGenerating {
                ProgressView(L.t("shopping.generating"))
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .navigationTitle(L.t("shopping.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarMenu }
        .task { await viewModel.load() }
        .sheet(isPresented: $showAddSheet) {
            AddShoppingItemSheet { name, amount, unit, category in
                Task {
                    await viewModel.addManualItem(
                        name: name, amount: amount, unit: unit, category: category
                    )
                }
            }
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
    }

    private var toolbarMenu: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button {
                    Task { await viewModel.generateFromPlan() }
                } label: {
                    Label(L.t("shopping.generateFromPlan"), systemImage: "wand.and.stars")
                }
                Button {
                    showAddSheet = true
                } label: {
                    Label(L.t("shopping.addItem"), systemImage: "plus")
                }
                Divider()
                Button(role: .destructive) {
                    Task { await viewModel.clearChecked() }
                } label: {
                    Label(L.t("shopping.clearChecked"), systemImage: "checkmark.circle")
                }
                Button(role: .destructive) {
                    Task { await viewModel.clearAll() }
                } label: {
                    Label(L.t("shopping.clearAll"), systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle").font(.title3)
            }
        }
    }

    private var isCurrentWeek: Bool {
        viewModel.weekStart.isSameDay(as: Date().startOfWeek)
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 16) {
                weekHeader
                if !isCurrentWeek { weekBanner }
                progressBar

                ForEach(viewModel.groupedItems, id: \.category) { group in
                    CategorySection(
                        category: group.category,
                        items: group.items,
                        onToggle: { item in Task { await viewModel.toggleChecked(item) } },
                        onDelete: { item in Task { await viewModel.removeItem(item) } }
                    )
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 100)
        }
    }

    private var weekBanner: some View {
        HStack(spacing: 10) {
            Image(systemName: "calendar.badge.clock")
                .foregroundColor(AppColor.primaryBlue)
                .font(.subheadline)
            VStack(alignment: .leading, spacing: 1) {
                Text(viewModel.weekRangeLabel)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColor.primaryBlue)
                Text(L.t("shopping.notCurrentWeek"))
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            Spacer()
            Button {
                viewModel.goToCurrentWeek()
            } label: {
                Text(L.t("common.today"))
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(Capsule().fill(AppColor.primaryBlue))
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(AppColor.primaryBlue.opacity(0.08))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(AppColor.primaryBlue.opacity(0.2), lineWidth: 1)
                )
        )
    }

    private var weekHeader: some View {
        HStack {
            Button { viewModel.previousWeek() } label: {
                Image(systemName: "chevron.left")
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(AppColor.primaryBlue.opacity(0.1)))
            }
            Spacer()
            VStack(spacing: 2) {
                Text(L.t("shopping.week")).font(.caption).foregroundColor(.gray)
                Text(viewModel.weekRangeLabel)
                    .font(.headline)
                    .foregroundColor(AppColor.textMain)
            }
            Spacer()
            Button { viewModel.nextWeek() } label: {
                Image(systemName: "chevron.right")
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(AppColor.primaryBlue.opacity(0.1)))
            }
        }
        .foregroundColor(AppColor.primaryBlue)
        .padding(.top, 8)
    }

    private var progressBar: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(L.t("shopping.progress", viewModel.checkedCount, viewModel.totalItems))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColor.textMain)
                Spacer()
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.15))
                    RoundedRectangle(cornerRadius: 4)
                        .fill(AppColor.primaryBlue)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(height: 6)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(AppColor.cardBackground)
                .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
        )
    }

    private var progress: Double {
        guard viewModel.totalItems > 0 else { return 0 }
        return Double(viewModel.checkedCount) / Double(viewModel.totalItems)
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "cart")
                .font(.system(size: 56))
                .foregroundColor(AppColor.primaryBlue.opacity(0.4))
            Text(L.t("shopping.empty")).font(.title3.bold())
            Text(L.t("shopping.emptyHint"))
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)

            Button {
                Task { await viewModel.generateFromPlan() }
            } label: {
                HStack {
                    Image(systemName: "wand.and.stars")
                    Text(L.t("shopping.generateFromPlan"))
                }
                .font(.subheadline.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 20).padding(.vertical, 12)
                .background(Capsule().fill(AppColor.primaryBlue))
            }

            Button {
                showAddSheet = true
            } label: {
                Text(L.t("shopping.addManually"))
                    .font(.footnote)
                    .foregroundColor(AppColor.primaryBlue)
            }
        }
        .padding()
    }
}

struct CategorySection: View {
    let category: IngredientCategory
    let items: [ShoppingItem]
    let onToggle: (ShoppingItem) -> Void
    let onDelete: (ShoppingItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(AppColor.primaryBlue)
                Text(category.title).font(.headline)
                Spacer()
                Text("\(items.count)")
                    .font(.caption.bold())
                    .foregroundColor(.gray)
                    .padding(.horizontal, 8).padding(.vertical, 2)
                    .background(Capsule().fill(Color.gray.opacity(0.1)))
            }

            VStack(spacing: 0) {
                ForEach(items) { item in
                    ShoppingRow(
                        item: item,
                        onToggle: { onToggle(item) },
                        onDelete: { onDelete(item) }
                    )
                    if item.id != items.last?.id {
                        Divider().padding(.leading, 44)
                    }
                }
            }
            .background(RoundedRectangle(cornerRadius: 14).fill(AppColor.cardBackground))
            .shadow(color: .black.opacity(0.04), radius: 6, y: 2)
        }
    }

    private var iconName: String {
        switch category {
        case .vegetables: return "leaf.fill"
        case .fruits:     return "applelogo"
        case .dairy:      return "drop.fill"
        case .meat:       return "flame.fill"
        case .fish:       return "fish.fill"
        case .grains:     return "circle.grid.2x2.fill"
        case .bakery:     return "birthday.cake.fill"
        case .spices:     return "sparkles"
        case .other:      return "bag.fill"
        }
    }
}

struct ShoppingRow: View {
    let item: ShoppingItem
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: item.isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundColor(item.isChecked ? AppColor.primaryBlue : .gray.opacity(0.5))
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(item.name)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(item.isChecked ? .gray : AppColor.textMain)
                        .strikethrough(item.isChecked)

                    if item.isPerishable {
                        HStack(spacing: 3) {
                            Image(systemName: "leaf.fill").font(.caption2)
                            Text(L.t("shopping.fresh")).font(.caption2.weight(.semibold))
                        }
                        .foregroundColor(.green)
                        .padding(.horizontal, 6).padding(.vertical, 2)
                        .background(Capsule().fill(Color.green.opacity(0.15)))
                    }

                    if item.isManual {
                        Text(L.t("shopping.manual"))
                            .font(.caption2)
                            .foregroundColor(.orange)
                            .padding(.horizontal, 6).padding(.vertical, 1)
                            .background(Capsule().fill(Color.orange.opacity(0.15)))
                    }
                }

                HStack(spacing: 8) {
                    if !item.displayAmount.isEmpty {
                        Text(item.displayAmount)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .strikethrough(item.isChecked)
                    }

                    if item.isPerishable,
                       let date = item.earliestUseDate,
                       isDateSoon(date) {
                        HStack(spacing: 3) {
                            Image(systemName: "calendar").font(.caption2)
                            Text(L.t("shopping.needBy", formatUseDate(date)))
                                .font(.caption2)
                        }
                        .foregroundColor(.green.opacity(0.85))
                    } else if item.sourceRecipeIds.count > 1 {
                        Text(L.t("shopping.fromRecipes", item.sourceRecipeIds.count))
                            .font(.caption2)
                            .foregroundColor(.gray.opacity(0.7))
                    }
                }
            }

            Spacer()

            Button(action: onDelete) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.gray.opacity(0.5))
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Color.gray.opacity(0.08)))
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 10).padding(.horizontal, 12)
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label(L.t("common.delete"), systemImage: "trash")
            }
        }
    }

    // Show date only if it's today, tomorrow or within 2 days
    private func isDateSoon(_ date: Date) -> Bool {
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: Date()),
                                      to: cal.startOfDay(for: date)).day ?? 0
        return days >= 0 && days <= 2
    }

    private func formatUseDate(_ date: Date) -> String {
        if Calendar.current.isDateInToday(date) { return L.t("common.today").lowercased() }
        if Calendar.current.isDateInTomorrow(date) { return L.t("common.tomorrow").lowercased() }
        let f = DateFormatter()
        f.locale = AppSettings.shared.language.locale
        f.dateFormat = "EE, d MMM"
        return f.string(from: date).replacingOccurrences(of: ".", with: "")
    }
}
