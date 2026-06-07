import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: AppTab = .home
    @State private var showCreateRecipe = false

    // Lifted up so PlanViewModel persists when switching tabs
    @StateObject private var planViewModel = PlanViewModel()
    @StateObject private var timerManager = TimerManager.shared

    var body: some View {
        ZStack(alignment: .bottom) {
            tabContent
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    VStack(spacing: 0) {
                        if timerManager.isActive {
                            TimerBanner(timerManager: timerManager)
                                .transition(.move(edge: .bottom).combined(with: .opacity))
                        }
                        CustomTabBar(
                            selectedTab: $selectedTab,
                            onAddTap: { showCreateRecipe = true }
                        )
                    }
                }
        }
        .animation(.spring(duration: 0.3), value: timerManager.isActive)
        .sheet(isPresented: $showCreateRecipe) {
            CreateRecipeView()
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .alert(L.t("timer.done"), isPresented: $timerManager.showDone) {
            Button(L.t("common.ok")) { timerManager.showDone = false }
        } message: {
            Text(L.t("timer.doneMessage"))
        }
    }

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .home:
            NavigationStack {
                HomeView()
            }

        case .plan:
            NavigationStack {
                PlanView(viewModel: planViewModel)
            }

        case .list:
            NavigationStack { ShoppingListView() }

        case .myRecipes:
            NavigationStack {
                MyRecipesView()
                    .navigationDestination(for: Recipe.self) { recipe in
                        RecipeDetailView(recipe: recipe)
                    }
            }
        }
    }
}

// MARK: - Timer Banner
struct TimerBanner: View {
    @ObservedObject var timerManager: TimerManager

    var body: some View {
        HStack(spacing: 12) {
            // Progress ring
            ZStack {
                Circle()
                    .stroke(AppColor.primaryBlue.opacity(0.2), lineWidth: 3)
                Circle()
                    .trim(from: 0, to: timerManager.progress)
                    .stroke(timerManager.isDone ? Color.green : AppColor.primaryBlue,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.9), value: timerManager.progress)
            }
            .frame(width: 28, height: 28)

            VStack(alignment: .leading, spacing: 1) {
                Text(timerManager.isDone ? L.t("timer.done") : timerManager.timeString)
                    .font(.system(.subheadline, design: .monospaced).bold())
                    .foregroundColor(timerManager.isDone ? .green : AppColor.textMain)
                Text(timerManager.recipeName)
                    .font(.caption2)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }

            Spacer()

            // Play/Pause
            Button {
                timerManager.toggle()
            } label: {
                Image(systemName: timerManager.isRunning ? "pause.fill" : "play.fill")
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(timerManager.isDone ? Color.green : AppColor.primaryBlue))
            }

            // Stop
            Button {
                timerManager.stop()
            } label: {
                Image(systemName: "xmark")
                    .font(.caption.bold())
                    .foregroundColor(.gray)
                    .frame(width: 28, height: 28)
                    .background(Circle().fill(Color.gray.opacity(0.1)))
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(AppColor.cardBackground)
                .shadow(color: .black.opacity(0.12), radius: 8, y: -2)
        )
        .padding(.horizontal, 12)
        .padding(.bottom, 6)
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthManager())
}
