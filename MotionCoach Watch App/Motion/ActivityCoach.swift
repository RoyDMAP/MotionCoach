//
//  ActivityCoach.swift
//  MotionCoach
//
//  Created by Roy Dimapilis on 10/19/25.
//

import CoreMotion

/// Maps cadence/step deltas to short, motivational messages.
struct ActivityCoach {
    func message(cadenceSPM: Double?, recentStepDelta: Int) -> String {
        guard let spm = cadenceSPM else {
            return recentStepDelta > 0 ? "Nice start!" : "Ready when you are"
        }
        switch spm {
        case ..<40:   return recentStepDelta > 0 ? "Easy does it" : "Let’s get moving"
        case 40..<80: return "Warming up"
        case 80..<110:return "You’re on track"
        case 110...:  return "Great pace!"
        default:      return "Keep going!"
        }
    }
}
