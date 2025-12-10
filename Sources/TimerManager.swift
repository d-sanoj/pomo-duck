import SwiftUI
import Combine
import AppKit // Needed for NSSound

enum TimerMode {
    case work
    case shortBreak
    case longBreak
    case test // New test mode
}

class TimerManager: ObservableObject {
    @Published var timeLeft: Int = 25 * 60
    @Published var isRunning: Bool = false
    @Published var mode: TimerMode = .work
    
    private var timer: AnyCancellable?
    
    var timeString: String {
        let minutes = timeLeft / 60
        let seconds = timeLeft % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
    func startTimer() {
        if isRunning { return }
        isRunning = true
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                self?.tick()
            }
    }
    
    func pauseTimer() {
        isRunning = false
        timer?.cancel()
        timer = nil
    }
    
    func resetTimer() {
        pauseTimer()
        setMode(mode) // Reset to initial time of current mode
    }
    
    func setMode(_ newMode: TimerMode) {
        mode = newMode
        pauseTimer()
        switch mode {
        case .work:
            timeLeft = 25 * 60
        case .shortBreak:
            timeLeft = 5 * 60
        case .longBreak:
            timeLeft = 15 * 60
        case .test:
            timeLeft = 10
        }
    }
    
    func toggleStartPause() {
        if isRunning {
            pauseTimer()
        } else {
            startTimer()
        }
    }
    
    private func tick() {
        if timeLeft > 0 {
            timeLeft -= 1
        } else {
            // Timer finished
            pauseTimer()
            playAlarm()
        }
    }

    private func playAlarm() {
        for i in 0..<5 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.4) {
                NSSound.beep()
            }
        }
    }
}
