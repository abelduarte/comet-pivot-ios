import SpriteKit
import UIKit

final class GameScene: SKScene {
    var onResult: ((GameResult) -> Void)?

    private var model = CometPivotGameModel()
    private var lastUpdateTime: TimeInterval = 0
    private let worldNode = SKNode()
    private let cargoNode = SKNode()
    private let playerNode = SKShapeNode(circleOfRadius: 28)
    private let playerCoreNode = SKShapeNode(circleOfRadius: 13)
    private let scoreLabel = SKLabelNode(fontNamed: "AvenirNext-Heavy")
    private let statusLabel = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let laneNodes = OrbitLane.allCases.map { _ in SKShapeNode(rectOf: CGSize(width: 84, height: 860), cornerRadius: 30) }
    private var renderedShardIds: Set<UUID> = []
    private var finished = false

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        backgroundColor = UIColor(red: 0.04, green: 0.03, blue: 0.09, alpha: 1)
        view.ignoresSiblingOrder = true
        addChild(worldNode)
        worldNode.addChild(cargoNode)
        configureBackdrop()
        configureLanes()
        configurePlayer()
        configureHUD()
    }

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
            return
        }
        let deltaTime = currentTime - lastUpdateTime
        lastUpdateTime = currentTime

        if let result = model.update(deltaTime: deltaTime), !finished {
            finished = true
            onResult?(result)
        }

        syncNodes()
        scoreLabel.text = "Score \(model.score)   Hull \(model.lives)"
        statusLabel.text = "Streak \(model.streak)   Surges \(model.surges)"
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        updateLane(for: touches.first)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        updateLane(for: touches.first)
    }

    private func updateLane(for touch: UITouch?) {
        guard let x = touch?.location(in: self).x else { return }
        let laneWidth = size.width / 3
        let rawLane = min(2, max(0, Int(x / laneWidth)))
        model.move(to: OrbitLane(rawValue: rawLane) ?? .center)
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    private func configureBackdrop() {
        for index in 0..<26 {
            let star = SKShapeNode(circleOfRadius: CGFloat(index.isMultiple(of: 3) ? 2.4 : 1.4))
            let fraction = CGFloat(index) / 26
            let x = size.width * (0.12 + fraction * 0.76)
            let y = size.height * (0.22 + CGFloat((index * 37) % 51) / 60)
            star.position = CGPoint(x: x, y: y)
            star.fillColor = index.isMultiple(of: 2) ? .white.withAlphaComponent(0.7) : UIColor.systemTeal.withAlphaComponent(0.55)
            star.strokeColor = .clear
            star.zPosition = -40
            worldNode.addChild(star)
        }
    }

    private func configureLanes() {
        for (index, node) in laneNodes.enumerated() {
            node.fillColor = [
                UIColor.systemTeal.withAlphaComponent(0.18),
                UIColor.systemOrange.withAlphaComponent(0.16),
                UIColor.systemPink.withAlphaComponent(0.18)
            ][index]
            node.strokeColor = UIColor.white.withAlphaComponent(0.16)
            node.lineWidth = 2
            node.zPosition = -10
            worldNode.addChild(node)
        }
    }

    private func configurePlayer() {
        playerNode.fillColor = UIColor.clear
        playerNode.strokeColor = UIColor.white.withAlphaComponent(0.9)
        playerNode.lineWidth = 5
        playerNode.glowWidth = 10
        playerNode.zPosition = 50
        playerCoreNode.fillColor = UIColor.systemOrange
        playerCoreNode.strokeColor = UIColor.white.withAlphaComponent(0.5)
        playerCoreNode.lineWidth = 2
        playerCoreNode.glowWidth = 8
        playerCoreNode.zPosition = 55
        worldNode.addChild(playerNode)
        worldNode.addChild(playerCoreNode)
    }

    private func configureHUD() {
        scoreLabel.fontSize = 18
        scoreLabel.fontColor = .white
        scoreLabel.horizontalAlignmentMode = .left
        scoreLabel.zPosition = 100
        addChild(scoreLabel)

        statusLabel.fontSize = 16
        statusLabel.fontColor = UIColor.white.withAlphaComponent(0.84)
        statusLabel.horizontalAlignmentMode = .left
        statusLabel.zPosition = 100
        addChild(statusLabel)
    }

    private func syncNodes() {
        guard size.width > 0, size.height > 0 else { return }
        let laneWidth = size.width / 3
        for (index, node) in laneNodes.enumerated() {
            node.position = CGPoint(x: laneWidth * (CGFloat(index) + 0.5), y: size.height * 0.5)
            node.yScale = max(1, size.height / 760)
        }

        playerNode.position = CGPoint(x: laneX(model.lane), y: size.height * 0.14)
        playerCoreNode.position = playerNode.position
        scoreLabel.position = CGPoint(x: 20, y: size.height - 56)
        statusLabel.position = CGPoint(x: 20, y: size.height - 82)

        for item in model.cargo where !renderedShardIds.contains(item.id) {
            cargoNode.addChild(makeCargoNode(for: item))
            renderedShardIds.insert(item.id)
        }

        for node in cargoNode.children {
            guard let name = node.name, let id = UUID(uuidString: name), let item = model.cargo.first(where: { $0.id == id }) else {
                node.removeFromParent()
                continue
            }
            node.position = CGPoint(x: laneX(item.lane), y: CGFloat(item.y) * size.height)
        }
    }

    private func laneX(_ lane: OrbitLane) -> CGFloat {
        size.width / 3 * (CGFloat(lane.rawValue) + 0.5)
    }

    private func makeCargoNode(for item: FallingCargo) -> SKShapeNode {
        let node: SKShapeNode
        if item.kind == .voidRock {
            let path = CGMutablePath()
            path.move(to: CGPoint(x: -24, y: 16))
            path.addLine(to: CGPoint(x: -10, y: 28))
            path.addLine(to: CGPoint(x: 16, y: 24))
            path.addLine(to: CGPoint(x: 28, y: 0))
            path.addLine(to: CGPoint(x: 12, y: -24))
            path.addLine(to: CGPoint(x: -18, y: -26))
            path.addLine(to: CGPoint(x: -30, y: -4))
            path.closeSubpath()
            node = SKShapeNode(path: path)
        } else {
            node = SKShapeNode(circleOfRadius: 24)
        }
        node.name = item.id.uuidString
        node.fillColor = color(for: item.kind)
        node.strokeColor = .white.withAlphaComponent(0.55)
        node.lineWidth = 2
        node.glowWidth = item.kind == .voidRock ? 3 : 9
        node.zPosition = 20
        return node
    }

    private func color(for kind: CargoKind) -> UIColor {
        switch kind {
        case .aquaCore: return .systemTeal
        case .solarCore: return .systemOrange
        case .roseCore: return .systemPink
        case .voidRock: return UIColor(white: 0.12, alpha: 1)
        }
    }
}
