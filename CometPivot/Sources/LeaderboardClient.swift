import Foundation

protocol LeaderboardServing: Sendable {
    func fetch(playerId: String) async throws -> LeaderboardResponse
    func submit(_ submission: ScoreSubmission) async throws -> LeaderboardResponse
}

struct LeaderboardClient: LeaderboardServing {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder = JSONEncoder()

    init(baseURL: URL = URL(string: "https://abel-duarte.com/api/comet-pivot")!, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = JSONDecoder()
        self.decoder.dateDecodingStrategy = .iso8601
        self.encoder.dateEncodingStrategy = .iso8601
    }

    func fetch(playerId: String) async throws -> LeaderboardResponse {
        let url = baseURL.appending(path: "leaderboard").appending(queryItems: [URLQueryItem(name: "playerId", value: playerId)])
        let (data, response) = try await session.data(from: url)
        try validate(response)
        return try decoder.decode(LeaderboardResponse.self, from: data)
    }

    func submit(_ submission: ScoreSubmission) async throws -> LeaderboardResponse {
        var request = URLRequest(url: baseURL.appending(path: "scores"))
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(submission)
        let (data, response) = try await session.data(for: request)
        try validate(response)
        return try decoder.decode(LeaderboardResponse.self, from: data)
    }

    private func validate(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else {
            throw URLError(.badServerResponse)
        }
    }
}
