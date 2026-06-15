import XCTest
@testable import CometPivot

final class LeaderboardDecodingTests: XCTestCase {
    func testDecodesFreshAnonymousPlayerResponse() throws {
        let json = """
        {
          "playerId": "fresh-player",
          "entries": [],
          "playerBest": null
        }
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let response = try decoder.decode(LeaderboardResponse.self, from: json)

        XCTAssertEqual(response.playerId, "fresh-player")
        XCTAssertTrue(response.entries.isEmpty)
        XCTAssertNil(response.playerBest)
    }

    func testDecodesPopulatedLeaderboard() throws {
        let json = """
        {
          "playerId": "player-2",
          "entries": [
            {
              "id": "entry-1",
              "playerName": "Ava",
              "score": 420,
              "streak": 18,
              "secondsSurvived": 72,
              "submittedAt": "2026-06-15T18:36:00Z"
            }
          ],
          "playerBest": null
        }
        """.data(using: .utf8)!

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let response = try decoder.decode(LeaderboardResponse.self, from: json)

        XCTAssertEqual(response.entries.first?.score, 420)
        XCTAssertEqual(response.entries.first?.playerName, "Ava")
    }
}
