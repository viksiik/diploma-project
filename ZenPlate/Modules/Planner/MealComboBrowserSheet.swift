import SwiftUI

struct MealComboBrowserSheet: View {
    @ObservedObject var viewModel: PlanViewModel
    @Binding var isPresented: Bool

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.isLoadingCombos {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if viewModel.savedCombos.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(viewModel.savedCombos) { combo in
                            ComboRow(combo: combo) {
                                Task {
                                    await viewModel.applyCombo(combo)
                                    isPresented = false
                                }
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    Task { await viewModel.deleteCombo(combo) }
                                } label: {
                                    Label(L.t("common.delete"), systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle(L.t("combo.browserTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L.t("common.cancel")) { isPresented = false }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .task { await viewModel.loadCombos() }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "tray")
                .font(.system(size: 48))
                .foregroundColor(AppColor.primaryBlue.opacity(0.3))
            Text(L.t("combo.empty"))
                .font(.title3.bold())
                .foregroundColor(AppColor.textMain)
            Text(L.t("combo.emptyHint"))
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding()
    }
}

struct ComboRow: View {
    let combo: MealCombo
    let onApply: () -> Void

    var body: some View {
        HStack(spacing: 14) {

            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(AppColor.primaryBlue.opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: "fork.knife.circle.fill")
                    .font(.title3)
                    .foregroundColor(AppColor.primaryBlue)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(combo.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(AppColor.textMain)
                    .lineLimit(1)

                HStack(spacing: 10) {
                    mealBadge(icon: MealType.breakfast.icon,
                              count: combo.breakfast.count,
                              color: Color(hex: MealType.breakfast.accentColor))
                    mealBadge(icon: MealType.lunch.icon,
                              count: combo.lunch.count,
                              color: Color(hex: MealType.lunch.accentColor))
                    mealBadge(icon: MealType.dinner.icon,
                              count: combo.dinner.count,
                              color: Color(hex: MealType.dinner.accentColor))
                }
            }

            Spacer()

            Button(action: onApply) {
                Text(L.t("combo.apply"))
                    .font(.caption.bold())
                    .foregroundColor(.white)
                    .padding(.horizontal, 12).padding(.vertical, 6)
                    .background(Capsule().fill(AppColor.primaryBlue))
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }

    private func mealBadge(icon: String, count: Int, color: Color) -> some View {
        HStack(spacing: 3) {
            Image(systemName: icon).font(.caption2).foregroundColor(color)
            Text("\(count)").font(.caption2.bold()).foregroundColor(color)
        }
    }
}
