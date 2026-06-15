import XCTest
@testable import CometPivot

final class GameModelTests: XCTestCase {
    func testCatchingFuelIncreasesScoreAndStreak() {
        var model = CometPivotGameModel(seed: 1)
        let cargo = FallingCargo(id: UUID(), lane: .center, kind: .aquaCore, y: 0.10, speed: 0)
        model.forceCargo(cargo)

        _ = model.update(deltaTime: 0.01)

        XCTAssertEqual(model.score, 12)
        XCTAssertEqual(model.streak, 1)
        XCTAssertEqual(model.lives, 3)
    }

    func testMissingFuelCostsLifeAndResetsStreak() {
        var model = CometPivotGameModel(seed: 1)
        model.move(to: .left)
        model.forceCargo(FallingCargo(id: UUID(), lane: .left, kind: .aquaCore, y: 0.10, speed: 0))
        _ = model.update(deltaTime: 0.01)
        model.forceCargo(FallingCargo(id: UUID(), lane: .right, kind: .solarCore, y: 0.10, speed: 0))

        _ = model.update(deltaTime: 0.01)

        XCTAssertEqual(model.streak, 0)
        XCTAssertEqual(model.lives, 2)
    }

    func testEveryFifthCatchAwardsSurgeBonus() {
        var model = CometPivotGameModel(seed: 1)
        for _ in 0..<5 {
            model.forceCargo(FallingCargo(id: UUID(), lane: .center, kind: .roseCore, y: 0.10, speed: 0))
            _ = model.update(deltaTime: 0.01)
        }

        XCTAssertEqual(model.surges, 1)
        XCTAssertEqual(model.score, 106)
    }

    func testGameEndsWhenLivesReachZero() {
        var model = CometPivotGameModel(seed: 1)
        model.move(to: .left)
        for _ in 0..<3 {
            model.forceCargo(FallingCargo(id: UUID(), lane: .right, kind: .roseCore, y: 0.10, speed: 0))
            _ = model.update(deltaTime: 0.01)
        }

        XCTAssertTrue(model.isFinished)
        XCTAssertEqual(model.result.score, 0)
    }
}
