//
//  AchievementBadgeGridView.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 30/07/2026.
//
//  Displays the fixed set of step-goal streak badges computed by
//  StepGoalViewModel:
//      — earned badges are highlighted,
//      - unearned ones shown
//  greyed out so the user can see what's still to unlock.

import SwiftUI

struct AchievementBadgeGridView: View {
    let achievements: [Achievement]

    private let columns = [GridItem(.adaptive(minimum: 90), spacing: 12)]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Achievements")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(achievements) { achievement in
                    AchievementBadgeView(achievement: achievement)
                }
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(red: 0/255, green: 94/255, blue: 184/255).opacity(0.5))
        .cornerRadius(20)
    }
}

private struct AchievementBadgeView: View {
    let achievement: Achievement

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: achievement.isEarned ? "star.circle.fill" : "star.circle")
                .font(.system(size: 34))
                .foregroundColor(achievement.isEarned ? Color(red: 219/255, green: 31/255, blue: 108/255) : .white.opacity(0.3))

            Text(achievement.title)
                .font(.caption2)
                .fontWeight(achievement.isEarned ? .semibold : .regular)
                .multilineTextAlignment(.center)
                .foregroundColor(achievement.isEarned ? .white : .white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }
}

#Preview {
    AchievementBadgeGridView(achievements: [
        Achievement(title: "First Goal Met", earnedDate: .now, isEarned: true),
        Achievement(title: "3 Day Streak", earnedDate: .now, isEarned: true),
        Achievement(title: "7 Day Streak", isEarned: false),
        Achievement(title: "30 Day Streak", isEarned: false)
    ])
    .padding()
    .background(Color.blue)
}
