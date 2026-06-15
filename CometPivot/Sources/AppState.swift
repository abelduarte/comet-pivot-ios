import Foundation
import SwiftUI

@MainActor
final class AppState: ObservableObject {
    @Published var playerId: String
    @Published var playerName: String
    @Published var highScore: Int
    @Published var soundEnabled: Bool
    @Published var reducedMotion: Bool
    @Published var leaderboard: LeaderboardResponse?
    @Published var boardStatus = "Flight board syncing."

    private let leaderboardService: LeaderboardServing
    private let defaults: UserDefaults

    init(leaderboardService: LeaderboardServing = LeaderboardClient(), defaults: UserDefaults = .standard) {
        self.leaderboardService = leaderboardService
        self.defaults = defaults
        self.playerId = defaults.string(forKey: "playerId") ?? UUID().uuidString
        self.playerName = defaults.string(forKey: "playerName") ?? "Comet Pilot"
        self.highScore = defaults.integer(forKey: "highScore")
        self.soundEnabled = defaults.object(forKey: "soundEnabled") as? Bool ?? true
        self.reducedMotion = defaults.bool(forKey: "reducedMotion")
        defaults.set(playerId, forKey: "playerId")
    }

    func saveSettings() {
        defaults.set(playerName, forKey: "playerName")
        defaults.set(soundEnabled, forKey: "soundEnabled")
        defaults.set(reducedMotion, forKey: "reducedMotion")
    }

    func record(_ result: GameResult) {
        highScore = max(highScore, result.score)
        defaults.set(highScore, forKey: "highScore")
    }

    func loadLeaderboard() async {
        do {
            leaderboard = try await leaderboardService.fetch(playerId: playerId)
            boardStatus = leaderboard?.entries.isEmpty == true ? "Launch the first verified orbit run." : "Live pilots loaded."
        } catch {
            boardStatus = "Scores will sync when the relay clears."
        }
    }

    func submit(_ result: GameResult) async {
        let cleanName = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        let submission = ScoreSubmission(
            playerId: playerId,
            playerName: cleanName.isEmpty ? "Comet Pilot" : cleanName,
            score: result.score,
            streak: result.streak,
            secondsSurvived: result.secondsSurvived
        )
        do {
            leaderboard = try await leaderboardService.submit(submission)
            boardStatus = "Run transmitted."
        } catch {
            boardStatus = "Run saved locally; relay retry pending."
        }
    }
}
