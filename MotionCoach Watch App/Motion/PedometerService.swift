//
//  PedometerService.swift
//  MotionCoach
//
//  Created by Roy Dimapilis on 10/19/25.
//

import CoreMotion
import Foundation

enum MotionError: Error { case notAvailable, notAuthorized }

final class PedometerService {
    private let pedometer = CMPedometer()
    private var lastUpdate = Date.distantPast
    private var mockTimer: Timer?
    private var mockSteps = 0
    
    #if targetEnvironment(simulator)
    private let isSimulator = true
    #else
    private let isSimulator = false
    #endif

    func isAvailable() -> Bool {
        isSimulator || CMPedometer.isStepCountingAvailable()
    }

    /// Starts live updates from the given date and invokes the handler on the main thread.
    /// Throttles updates to max once per 1 second.
    func start(from start: Date = Date(),
               onUpdate: @escaping (CMPedometerData) -> Void,
               onError: @escaping (Error) -> Void) {

        guard isAvailable() else { onError(MotionError.notAvailable); return }
        
        // Mock data for simulator
        if isSimulator {
            mockSteps = 0
            mockTimer?.invalidate()
            mockTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                guard let self else { return }
                // Simulate walking: random steps increase
                self.mockSteps += Int.random(in: 1...3)
                let mockCadence = Double.random(in: 80...120) / 60.0 // spm to sps
                
                let mockData = MockPedometerData(
                    steps: self.mockSteps,
                    cadence: mockCadence
                )
                DispatchQueue.main.async {
                    onUpdate(mockData)
                }
            }
            return
        }
        
        // Real device
        pedometer.startUpdates(from: start) { [weak self] data, error in
            guard let self else { return }
            if let error {
                DispatchQueue.main.async { onError(error) }
                return
            }
            if let data {
                let now = Date()
                guard now.timeIntervalSince(self.lastUpdate) >= 1.0 else { return }
                self.lastUpdate = now
                DispatchQueue.main.async { onUpdate(data) }
            }
        }
    }

    func stop() {
        if isSimulator {
            mockTimer?.invalidate()
            mockTimer = nil
        } else {
            pedometer.stopUpdates()
        }
    }
}

// Mock CMPedometerData for simulator
private class MockPedometerData: CMPedometerData {
    private let _numberOfSteps: NSNumber
    private let _currentCadence: NSNumber?
    
    init(steps: Int, cadence: Double?) {
        self._numberOfSteps = NSNumber(value: steps)
        self._currentCadence = cadence.map { NSNumber(value: $0) }
        super.init()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }
    
    override var numberOfSteps: NSNumber { _numberOfSteps }
    override var currentCadence: NSNumber? { _currentCadence }
}
