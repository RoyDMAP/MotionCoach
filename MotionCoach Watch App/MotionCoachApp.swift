//
//  MotionCoachApp.swift
//  MotionCoach Watch App
//
//  Created by Roy Dimapilis on 10/19/25.
//

import SwiftUI

@main
struct MotionCoachApp: App {
    @StateObject private var vm = MotionVM()
    var body: some Scene {
        WindowGroup {
            MotionView()
                .environmentObject(vm)
        }
    }
}
