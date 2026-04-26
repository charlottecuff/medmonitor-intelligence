//
//  Gamification.swift
//  MedMonitor_Intelligence
//
//  Created by Charlotte on 26/04/2026.
//

import Foundation

//  - Point Transaction
// Records individual point awards and creates a receipt for them
struct PointTransaction: Identifiable, Codable {
    let id: UUID                    // Unique identifier
    let userId: UUID
    let date: Date
    let amount: Int
    let category: PointCategory
    let description: String
    
    //Initialize with auto-generated UUID and current date
    init(userId: UUID, amount: Int, category: PointCategory, description: String) {
        self.id = UUID()
        self.userId = userId
        self.date = Date()
        self.amount = amount
        self.category = category
        self.description = description
    }
}

// - Point Categories
// Categories help organize what actions earn points
enum PointCategory: String, Codable {
    case steps = "steps"                    // Walking/step goals
    case smokingCessation = "smoking"       // Quit smoking milestones
    case healthMetrics = "health"           // Logging vitals
    case challenges = "challenges"          // Completing challenges
    case achievements = "achievements"      // Unlocking badges
    case streaks = "streaks"               // Maintaining consistency
    
    // User-friendly display names
    var displayName: String {
        switch self {
        case .steps: return "Step Goals"
        case .smokingCessation: return "Smoking Cessation"
        case .healthMetrics: return "Health Tracking"
        case .challenges: return "Challenges"
        case .achievements: return "Achievements"
        case .streaks: return "Streaks"
        }
    }
    
    // Icon for UI display
    var icon: String {
        switch self {
        case .steps: return "figure.walk"
        case .smokingCessation: return "smoke.fill"
        case .healthMetrics: return "heart.text.square"
        case .challenges: return "target"
        case .achievements: return "star.fill"
        case .streaks: return "flame.fill"
        }
    }
}

//  - Achievement
//Badges/trophies users can unlock
struct AchievementDetails: Identifiable, Codable {
    let id: UUID
    let description: String
    let iconName: String
    let category: PointCategory
    let condition: AchievementCondition
    let pointReward: Int
    let tier: AchievementTier               // Bronze, Silver, Gold, Platinum
    
    init(id: UUID = UUID(), description: String, iconName: String,
         category: PointCategory, condition: AchievementCondition,
         pointReward: Int, tier: AchievementTier) {
        self.id = id
        self.description = description
        self.iconName = iconName
        self.category = category
        self.condition = condition
        self.pointReward = pointReward
        self.tier = tier
    }
}

// - Achievement Tiers
enum AchievementTier: String, Codable {
    case bronze = "bronze"      // Common achievements
    case silver = "silver"      // Uncommon
    case gold = "gold"          // Rare
    case platinum = "platinum"  // Legendary
    
    var color: String {
        switch self {
        case .bronze: return "#CD7F32"
        case .silver: return "#C0C0C0"
        case .gold: return "#FFD700"
        case .platinum: return "#E5E4E2"
        }
    }
}

//  - Achievement Conditions
// What needs to happen to unlock an achievement
// Associated values let us store related data with each case
enum AchievementCondition: Codable {
    case totalSteps(Int)                    // Walk X total steps
    case streakDays(Int)                    // Maintain X day streak
    case smokeFreedays(Int)                 // X days without smoking
    case challengesCompleted(Int)           // Complete X challenges
    case pointsEarned(Int)                  // Earn X total points
    case goalsAchievedInMonth(Int)          // Hit goal X times in 30 days
    
    // Check if user's stats meet this condition
    func isMet(userStats: UserStats) -> Bool {
        switch self {
        case .totalSteps(let required):
            return userStats.totalSteps >= required
        case .streakDays(let required):
            return userStats.currentStreak >= required
        case .smokeFreedays(let required):
            return userStats.smokingDaysFree >= required
        case .challengesCompleted(let required):
            return userStats.challengesCompleted >= required
        case .pointsEarned(let required):
            return userStats.totalPoints >= required
        case .goalsAchievedInMonth(let required):
            return userStats.goalsAchievedThisMonth >= required
        }
    }
}

// - User Stats
// Aggregated statistics for checking achievement conditions
struct UserStats: Codable {
    let totalSteps: Int
    let currentStreak: Int
    let smokingDaysFree: Int
    let challengesCompleted: Int
    let totalPoints: Int
    let goalsAchievedThisMonth: Int
}

// - Challenge
// Time-boxed goals
struct Challenge: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    let title: String
    let description: String
    let type: ChallengeType
    let targetValue: Double
    let currentProgress: Double
    let startDate: Date
    let endDate: Date
    let pointReward: Int
    var isCompleted: Bool
    var completedDate: Date?
    
    // Percentage complete (0-100)
    var progressPercentage: Double {
        guard targetValue > 0 else { return 0 }
        return min((currentProgress / targetValue) * 100, 100)
    }
    
    // Is challenge still active
    var isActive: Bool {
        return Date() <= endDate && !isCompleted
    }
    
    // Time remaining as readable string
    var timeRemaining: String {
        let remaining = endDate.timeIntervalSince(Date())
        if remaining < 0 { return "Expired" }
        
        let hours = Int(remaining) / 3600
        let days = hours / 24
        
        if days > 0 {
            return "\(days) day\(days == 1 ? "" : "s") left"
        } else {
            return "\(hours) hour\(hours == 1 ? "" : "s") left"
        }
    }
}

// - Challenge Types
enum ChallengeType: String, Codable {
    case daily = "daily"        // 24-hour challenges
    case weekly = "weekly"      // 7-day challenges
    case custom = "custom"      // User-defined timeframe
}

// - Health Credits
// User's total gamification profile
struct HealthCredits: Identifiable, Codable {
    let id: UUID
    let userId: UUID
    var totalPoints: Int                    // Lifetime points earned
    var currentStreak: Int                  // Consecutive days hitting goals
    var longestStreak: Int                  // Personal best streak
    var level: Int                          // Calculated from total points
    var lastActivityDate: Date              // When they last earned points
    
    // Calculate level from points (every 1000 points = 1 level)
    static func calculateLevel(from points: Int) -> Int {
        return max(1, points / 1000)
    }
    
    // Points needed to reach next level
    var pointsToNextLevel: Int {
        let nextLevel = level + 1
        let pointsForNextLevel = nextLevel * 1000
        return pointsForNextLevel - totalPoints
    }
    
    // Percentage progress to next level 
    var levelProgress: Double {
        let currentLevelPoints = level * 1000
        let pointsInCurrentLevel = Double(totalPoints - currentLevelPoints)
        return (pointsInCurrentLevel / 1000.0) * 100
    }
}
