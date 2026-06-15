import Foundation

enum OrbitLane: Int, CaseIterable, Sendable {
    case left
    case center
    case right
}

enum CargoKind: String, CaseIterable, Sendable, Codable, Equatable {
    case aquaCore
    case solarCore
    case roseCore
    case voidRock
}

struct FallingCargo: Identifiable, Sendable, Equatable {
    let id: UUID
    let lane: OrbitLane
    let kind: CargoKind
    var y: Double
    let speed: Double
}

struct GameResult: Sendable, Equatable {
    let score: Int
    let streak: Int
    let surges: Int
    let secondsSurvived: Int
}

struct CometPivotGameModel: Sendable {
    private(set) var lane: OrbitLane = .center
    private(set) var score = 0
    private(set) var streak = 0
    private(set) var bestStreak = 0
    private(set) var surges = 0
    private(set) var lives = 3
    private(set) var elapsed: Double = 0
    private(set) var cargo: [FallingCargo] = []
    private var spawnClock: Double = 0
    private var randomState: UInt64

    var isFinished: Bool { lives <= 0 || elapsed >= 90 }
    var secondsSurvived: Int { Int(elapsed.rounded(.down)) }

    init(seed: UInt64 = 0xC0FFEE) {
        self.randomState = seed
    }

    mutating func move(to lane: OrbitLane) {
        self.lane = lane
    }

    mutating func update(deltaTime: Double) -> GameResult? {
        guard !isFinished else { return result }
        let clampedDelta = min(max(deltaTime, 0), 1.0 / 20.0)
        elapsed += clampedDelta
        spawnClock -= clampedDelta

        if spawnClock <= 0 {
            spawnCargo()
            spawnClock = max(0.34, 0.82 - elapsed * 0.0065)
        }

        for index in cargo.indices {
            cargo[index].y -= cargo[index].speed * clampedDelta
        }

        resolveCargo()
        cargo.removeAll { $0.y < -0.12 }

        return isFinished ? result : nil
    }

    mutating func forceCargo(_ fallingCargo: FallingCargo) {
        cargo.append(fallingCargo)
    }

    var result: GameResult {
        GameResult(score: score, streak: bestStreak, surges: surges, secondsSurvived: secondsSurvived)
    }

    private mutating func spawnCargo() {
        let lane = OrbitLane(rawValue: Int(nextRandom() % 3)) ?? .center
        let hazardRoll = nextRandom() % 9
        let kind: CargoKind = hazardRoll == 0 ? .voidRock : CargoKind.allCases[Int(nextRandom() % 3)]
        cargo.append(FallingCargo(id: UUID(), lane: lane, kind: kind, y: 1.12, speed: 0.48 + elapsed * 0.0045))
    }

    private mutating func resolveCargo() {
        var remaining: [FallingCargo] = []
        for item in cargo {
            if item.y <= 0.12 && item.y >= -0.08 {
                if item.lane == lane {
                    applyCatch(item.kind)
                } else if item.kind != .voidRock {
                    applyMiss()
                }
            } else {
                remaining.append(item)
            }
        }
        cargo = remaining
    }

    private mutating func applyCatch(_ kind: CargoKind) {
        if kind == .voidRock {
            applyMiss()
            return
        }
        streak += 1
        bestStreak = max(bestStreak, streak)
        let baseScore = 10 + min(streak, 20) * 2
        let surgeBonus: Int
        if streak.isMultiple(of: 5) {
            surges += 1
            surgeBonus = 22 + surges * 4
        } else {
            surgeBonus = 0
        }
        score += baseScore + surgeBonus
    }

    private mutating func applyMiss() {
        streak = 0
        lives -= 1
    }

    private mutating func nextRandom() -> UInt64 {
        randomState = randomState &* 6364136223846793005 &+ 1442695040888963407
        return randomState
    }
}
