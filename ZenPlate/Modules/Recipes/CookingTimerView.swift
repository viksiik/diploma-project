import SwiftUI

struct CookingTimerView: View {
    @ObservedObject var timerManager: TimerManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {

            RoundedRectangle(cornerRadius: 3)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 40, height: 5)
                .padding(.top, 12)

            Text(L.t("timer.title"))
                .font(.title2.bold())
                .foregroundColor(AppColor.textMain)
                .padding(.top, 20)
                .padding(.bottom, 36)

            ZStack {
                Circle()
                    .stroke(AppColor.primaryBlue.opacity(0.12), lineWidth: 18)

                Circle()
                    .trim(from: 0, to: timerManager.progress)
                    .stroke(
                        timerManager.isDone ? Color.green : AppColor.primaryBlue,
                        style: StrokeStyle(lineWidth: 18, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.9), value: timerManager.progress)

                VStack(spacing: 4) {
                    Text(timerManager.timeString)
                        .font(.system(size: 54, weight: .bold, design: .monospaced))
                        .foregroundColor(timerManager.isDone ? .green : AppColor.textMain)
                        .contentTransition(.numericText())
                    Text(L.t("timer.totalMinutes", timerManager.totalSeconds / 60))
                        .font(.footnote)
                        .foregroundColor(.gray)
                }
            }
            .frame(width: 230, height: 230)
            .padding(.horizontal, 40)

            Spacer().frame(height: 44)

            HStack(spacing: 28) {

                TimerControlButton(
                    icon: "arrow.counterclockwise",
                    label: L.t("timer.reset"),
                    size: 64,
                    style: .secondary
                ) {
                    timerManager.reset()
                }

                Button {
                    timerManager.toggle()
                } label: {
                    Image(systemName: timerManager.isRunning ? "pause.fill" : "play.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 84, height: 84)
                        .background(
                            Circle()
                                .fill(timerManager.isDone ? Color.green : AppColor.primaryBlue)
                                .shadow(
                                    color: (timerManager.isDone ? Color.green : AppColor.primaryBlue).opacity(0.4),
                                    radius: 14, y: 6
                                )
                        )
                }

                TimerControlButton(
                    icon: "xmark",
                    label: L.t("common.close"),
                    size: 64,
                    style: .secondary
                ) {
                    dismiss()
                }
            }

            Spacer()
        }
        .background(AppColor.background.ignoresSafeArea())
    }
}

private struct TimerControlButton: View {
    enum Style { case secondary }

    let icon: String
    let label: String
    let size: CGFloat
    let style: Style
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                Text(label)
                    .font(.caption2)
            }
            .foregroundColor(.gray)
            .frame(width: size, height: size)
            .background(Circle().fill(Color.gray.opacity(0.1)))
        }
    }
}
