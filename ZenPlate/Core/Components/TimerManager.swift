import Foundation
import AudioToolbox
import Combine

@MainActor
final class TimerManager: ObservableObject {
    static let shared = TimerManager()

    @Published var totalSeconds: Int = 0
    @Published var secondsRemaining: Int = 0
    @Published var isRunning: Bool = false
    @Published var recipeName: String = ""
    @Published var showDone: Bool = false

    private var timer: Timer?

    var isActive: Bool { totalSeconds > 0 }
    var isDone: Bool { secondsRemaining == 0 && totalSeconds > 0 }

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return 1.0 - Double(secondsRemaining) / Double(totalSeconds)
    }

    var timeString: String {
        let m = secondsRemaining / 60
        let s = secondsRemaining % 60
        return String(format: "%02d:%02d", m, s)
    }

    private init() {}

    func start(totalSeconds: Int, recipeName: String) {
        self.totalSeconds = totalSeconds
        self.secondsRemaining = totalSeconds
        self.recipeName = recipeName
        self.showDone = false
        isRunning = true
        scheduleTimer()
    }

    func toggle() {
        if isDone {
            secondsRemaining = totalSeconds
            showDone = false
        }
        isRunning.toggle()
        if isRunning { scheduleTimer() } else { timer?.invalidate() }
    }

    func reset() {
        isRunning = false
        secondsRemaining = totalSeconds
        showDone = false
        timer?.invalidate()
    }

    func stop() {
        isRunning = false
        timer?.invalidate()
        totalSeconds = 0
        secondsRemaining = 0
        recipeName = ""
        showDone = false
    }

    private func scheduleTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self, self.isRunning else { return }
                if self.secondsRemaining > 0 {
                    self.secondsRemaining -= 1
                } else {
                    self.isRunning = false
                    self.timer?.invalidate()
                    self.showDone = true
                    AudioServicesPlaySystemSound(1005)
                }
            }
        }
        RunLoop.main.add(timer!, forMode: .common)
    }
}
