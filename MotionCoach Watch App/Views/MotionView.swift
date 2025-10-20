//
//  MotionView.swift
//  MotionCoach
//
//  Created by Roy Dimapilis on 10/19/25.
//

import SwiftUI

struct MotionView: View {
    @EnvironmentObject var vm: MotionVM
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        ScrollView {
            VStack(spacing: 4) {
                // BONUS 1: Goal progress bar
                VStack(spacing: 2) {
                    HStack {
                        Text("Goal")
                            .font(.system(size: 10, design: .rounded))
                            .opacity(0.7)
                        Spacer()
                        Text("\(Int(vm.goalProgress * 100))%")
                            .font(.system(size: 10, weight: .semibold, design: .rounded))
                    }
                    ProgressView(value: vm.goalProgress)
                        .progressViewStyle(.linear)
                        .tint(.green)
                        .scaleEffect(y: 0.8)
                }
                .accessibilityLabel("Goal progress")
                .accessibilityValue("\(Int(vm.goalProgress * 100)) percent")
                
                Divider().padding(.vertical, 2)
                
                // Main metrics - Stacked vertically for better visibility
                VStack(spacing: 4) {
                    // Steps
                    HStack {
                        Text("Steps")
                            .font(.system(size: 11, design: .rounded))
                            .opacity(0.7)
                        Spacer()
                        Text(vm.stepsText)
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                    }
                    .accessibilityLabel("Steps today")
                    .accessibilityValue(vm.stepsText)
                    
                    // Cadence
                    HStack {
                        Text("Cadence")
                            .font(.system(size: 11, design: .rounded))
                            .opacity(0.7)
                        Spacer()
                        Text(vm.cadenceText == "--" ? "--" : "\(vm.cadenceText)")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                        if vm.cadenceText != "--" {
                            Text("spm")
                                .font(.system(size: 10, design: .rounded))
                                .opacity(0.7)
                        }
                    }
                    .accessibilityLabel("Cadence")
                    .accessibilityValue(vm.cadenceText == "--" ? "No data" : "\(vm.cadenceText) steps per minute")
                }

                Divider().padding(.vertical, 2)

                // BONUS 3: Sparkline (mini history)
                if !vm.sparklineData.isEmpty {
                    VStack(spacing: 2) {
                        HStack {
                            Text("History")
                                .font(.system(size: 10, design: .rounded))
                                .opacity(0.7)
                            Spacer()
                        }
                        SparklineView(data: vm.sparklineData)
                            .frame(height: 30)
                    }
                    .accessibilityLabel("Cadence history")
                }

                // Feedback - More prominent
                Text(vm.feedback)
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(12)
                    .accessibilityLabel("Coach")
                    .accessibilityValue(vm.feedback)

                // Status
                Text(vm.status)
                    .font(.system(size: 11, design: .rounded))
                    .foregroundColor(.secondary)
                    .padding(.top, 2)

                // Controls - Start and Stop
                HStack(spacing: 10) {
                    Button(action: { vm.start() }) {
                        Text("Start")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    
                    Button(action: { vm.stop() }) {
                        Text("Stop")
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(.red)
                }
                .padding(.top, 4)
                
                // Reset button - Full width
                Button(action: { vm.reset() }) {
                    Text("Reset")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
                .tint(.orange)
                .padding(.top, 4)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
        }
        // BONUS 4: Energy savvy - stop when off-screen
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background || newPhase == .inactive {
                vm.stop()
            }
        }
    }
}

// BONUS 3: Simple sparkline component
struct SparklineView: View {
    let data: [Int]
    
    var body: some View {
        GeometryReader { geo in
            let maxValue = data.max() ?? 1
            let minValue = data.min() ?? 0
            let range = max(1, maxValue - minValue)
            
            let points = data.enumerated().map { idx, value in
                let x = CGFloat(idx) / CGFloat(max(1, data.count - 1)) * geo.size.width
                let normalizedValue = CGFloat(value - minValue) / CGFloat(range)
                let y = geo.size.height - (normalizedValue * geo.size.height)
                return CGPoint(x: x, y: y)
            }
            
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.gray.opacity(0.1))
                
                // Line
                Path { path in
                    guard let first = points.first else { return }
                    path.move(to: first)
                    points.dropFirst().forEach { path.addLine(to: $0) }
                }
                .stroke(Color.blue, lineWidth: 2)
            }
        }
    }
}
