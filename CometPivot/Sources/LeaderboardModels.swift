import Foundation

struct LeaderboardEntry: Codable, Identifiable, Sendable, Equatable {
    let id: String
    let playerName: String
    let score: Int
    let streak: Int
    let secondsSurvived: Int
    let submittedAt: Date
}

struct LeaderboardResponse: Codable, Sendable, Equatable {
    let playerId: String
    let entries: [LeaderboardEntry]
    let playerBest: LeaderboardEntry?
}

struct ScoreSubmission: Codable, Sendable {
    let playerId: String
    let playerName: String
    let score: Int
    let streak: Int
    let secondsSurvived: Int
}
