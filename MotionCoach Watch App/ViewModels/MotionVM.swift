//
//  MotionVM.swift
//  MotionCoach
//
//  Created by Roy Dimapilis on 10/19/25.
//

import Foundation
import CoreMotion
import Combine
import WatchKit

@MainActor
final class MotionVM: ObservableObject {
    @Published var stepsText: String = "--"
    @Published var cadenceText: String = "--"
    @Published var feedback: String = "Ready when you are"
    @Published var status: String = "Not started"
    @Published var goalProgress: Double = 0.0  // 0.0 to 1.0
    @Published var sparklineData: [Int] = []   // Last 60-120s of cadence
    
    private let service = PedometerService()
    private let coach = ActivityCoach()
    private var startSteps: Int = 0
    private var lastSteps: Int = 0
    private var lastHapticMilestone: Int = 0
    private var hasReceivedData = false
    private var cancellables: Set<AnyCancellable> = []
    
    private let goalSteps = 2000  // Goal: 2000 steps since app opened
    private let hapticInterval = 500  // Haptic every 500 steps
    private let maxSparklinePoints = 120  // 120 seconds of history

    func start() {
        guard service.isAvailable() else {
            status = "Not available"
            feedback = "Motion not supported"
            return
        }
        status = "Waiting for data..."
        hasReceivedData = false
        startSteps = 0
        lastSteps = 0
        lastHapticMilestone = 0
        goalProgress = 0.0
        sparklineData = []

        service.start(onUpdate: { [weak self] data in
            guard let self else { return }
            
            if !self.hasReceivedData {
                self.hasReceivedData = true
                self.status = "Live"
                self.startSteps = data.numberOfSteps.intValue
            }
            
            let steps = data.numberOfSteps.intValue
            let cadence = data.currentCadence?.doubleValue ?? .nan
            let spm = cadence.isNaN ? nil : cadence * 60.0

            // UI updates
            self.stepsText = Self.format(steps)
            self.cadenceText = spm.map { String(Int(round($0))) } ?? "--"

            let delta = max(0, steps - self.lastSteps)
            self.feedback = self.coach.message(cadenceSPM: spm, recentStepDelta: delta)
            self.lastSteps = steps
            
            // BONUS 1: Goal progress (steps since app opened)
            let sessionSteps = steps - self.startSteps
            self.goalProgress = min(1.0, Double(sessionSteps) / Double(self.goalSteps))
            
            // BONUS 2: Haptics at milestones
            let currentMilestone = sessionSteps / self.hapticInterval
            if currentMilestone > self.lastHapticMilestone {
                WKInterfaceDevice.current().play(.success)
                self.lastHapticMilestone = currentMilestone
            }
            
            // BONUS 2b: Haptics for high cadence
            if let spm, spm > 110, delta > 0 {
                WKInterfaceDevice.current().play(.start)
            }
            
            // BONUS 3: Sparkline history (last 120 data points ≈ 120s)
            let cadenceInt = spm.map { Int(round($0)) } ?? 0
            self.sparklineData.append(cadenceInt)
            if self.sparklineData.count > self.maxSparklinePoints {
                self.sparklineData.removeFirst()
            }
        }, onError: { [weak self] error in
            guard let self else { return }
            let code = (error as NSError).code
            if code == Int(CMErrorMotionActivityNotAuthorized.rawValue) {
                self.status = "Access denied"
                self.feedback = "Enable in Settings"
            } else {
                self.status = "Error"
                self.feedback = "Something went wrong"
            }
        })
    }

    func stop() {
        service.stop()  // BONUS 4: Energy savvy - stops updates
        status = "Stopped"
        feedback = "Paused"
    }
    
    func reset() {
        service.stop()
        startSteps = 0
        lastSteps = 0
        lastHapticMilestone = 0
        hasReceivedData = false
        goalProgress = 0.0
        sparklineData = []
        stepsText = "--"
        cadenceText = "--"
        feedback = "Ready when you are"
        status = "Not started"
    }

    private static func format(_ n: Int) -> String {
        switch n {
        case 0..<1000: return "\(n)"
        case 1000..<10_000:
            let k = Double(n) / 1000.0
            return String(format: "%.1fK", k)
        default:
            let k = n / 1000
            return "\(k)K"
        }
    }
}
