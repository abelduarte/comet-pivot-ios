import SpriteKit
import SwiftUI

enum AppScreen {
    case title
    case playing
    case results(GameResult)
    case leaderboard
    case settings
}

struct RootView: View {
    @StateObject private var appState = AppState()
    @State private var screen: AppScreen = .title

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.04, green: 0.03, blue: 0.09), Color(red: 0.10, green: 0.16, blue: 0.32), Color(red: 0.59, green: 0.24, blue: 0.07)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            switch screen {
            case .title:
                TitleView(appState: appState, screen: $screen)
            case .playing:
                GameContainerView(appState: appState, screen: $screen)
            case .results(let result):
                ResultsView(appState: appState, result: result, screen: $screen)
            case .leaderboard:
                LeaderboardView(appState: appState, screen: $screen)
            case .settings:
                SettingsView(appState: appState, screen: $screen)
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct TitleView: View {
    @ObservedObject var appState: AppState
    @Binding var screen: AppScreen

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            VStack(spacing: 8) {
                Text("Comet Pivot")
                    .font(.system(size: 52, weight: .black, design: .rounded))
                    .multilineTextAlignment(.center)
                Text("Ride the orbit. Bank the surge.")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.82))
            }
            VStack(spacing: 14) {
                PrimaryButton(title: "Play", systemImage: "play.fill") { screen = .playing }
                    .accessibilityLabel("Play")
                HStack(spacing: 12) {
                    SecondaryButton(title: "Leaderboard", systemImage: "chart.bar.fill") { screen = .leaderboard }
                        .accessibilityLabel("Leaderboard")
                    SecondaryButton(title: "Settings", systemImage: "slider.horizontal.3") { screen = .settings }
                        .accessibilityLabel("Settings")
                }
            }
            Text("Best \(appState.highScore)")
                .font(.title3.bold())
                .foregroundStyle(.white.opacity(0.76))
            Spacer()
        }
        .padding(24)
    }
}

struct GameContainerView: View {
    @ObservedObject var appState: AppState
    @Binding var screen: AppScreen
    @State private var scene = GameScene(size: CGSize(width: 390, height: 844))
    @State private var paused = false

    var body: some View {
        ZStack(alignment: .topTrailing) {
            SpriteKitHostView(scene: scene)
                .ignoresSafeArea()
                .accessibilityLabel("Comet playfield")
                .onAppear {
                    scene = GameScene(size: UIScreen.main.bounds.size)
                    scene.onResult = { result in
                        Task { @MainActor in
                            appState.record(result)
                            screen = .results(result)
                        }
                    }
                }
            HStack {
                Button {
                    paused.toggle()
                    scene.isPaused = paused
                } label: {
                    Image(systemName: paused ? "play.fill" : "pause.fill")
                        .font(.title3.bold())
                        .frame(width: 46, height: 46)
                }
                .buttonStyle(.borderedProminent)
                .tint(.white.opacity(0.2))
                .accessibilityLabel(paused ? "Resume" : "Pause")
            }
            .padding(.top, 52)
            .padding(.trailing, 18)
        }
    }
}

struct SpriteKitHostView: UIViewRepresentable {
    let scene: SKScene

    func makeUIView(context: Context) -> SKView {
        let view = SKView()
        view.ignoresSiblingOrder = true
        view.presentScene(scene)
        return view
    }

    func updateUIView(_ view: SKView, context: Context) {
        if view.scene !== scene {
            view.ignoresSiblingOrder = true
            view.presentScene(scene)
        }
    }
}

struct ResultsView: View {
    @ObservedObject var appState: AppState
    let result: GameResult
    @Binding var screen: AppScreen

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            Text("Orbit Stabilized")
                .font(.system(size: 42, weight: .black, design: .rounded))
            VStack(spacing: 8) {
                MetricRow(label: "Score", value: "\(result.score)")
                MetricRow(label: "Best streak", value: "\(result.streak)")
                MetricRow(label: "Surges", value: "\(result.surges)")
                MetricRow(label: "Seconds", value: "\(result.secondsSurvived)")
            }
            Text(appState.boardStatus)
                .font(.callout)
                .foregroundStyle(.white.opacity(0.75))
                .multilineTextAlignment(.center)
            PrimaryButton(title: "Submit Score", systemImage: "paperplane.fill") {
                Task { await appState.submit(result) }
            }
            .accessibilityLabel("Submit Score")
            HStack(spacing: 12) {
                SecondaryButton(title: "Restart", systemImage: "arrow.clockwise") { screen = .playing }
                    .accessibilityLabel("Restart")
                SecondaryButton(title: "Leaderboard", systemImage: "chart.bar.fill") { screen = .leaderboard }
                    .accessibilityLabel("Leaderboard")
            }
            SecondaryButton(title: "Title", systemImage: "house.fill") { screen = .title }
                .accessibilityLabel("Title")
            Spacer()
        }
        .padding(24)
    }
}

struct LeaderboardView: View {
    @ObservedObject var appState: AppState
    @Binding var screen: AppScreen

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HeaderBar(title: "Solar Board") { screen = .title }
            Text(appState.boardStatus)
                .font(.callout)
                .foregroundStyle(.white.opacity(0.72))
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(appState.leaderboard?.entries ?? []) { entry in
                        HStack {
                            Text(entry.playerName)
                                .font(.headline)
                            Spacer()
                            Text("\(entry.score)")
                                .font(.title3.bold())
                        }
                        .padding()
                        .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
            Spacer()
        }
        .padding(24)
        .task { await appState.loadLeaderboard() }
    }
}

struct SettingsView: View {
    @ObservedObject var appState: AppState
    @Binding var screen: AppScreen

    var body: some View {
        VStack(alignment: .leading, spacing: 22) {
            HeaderBar(title: "Pilot Settings") {
                appState.saveSettings()
                screen = .title
            }
            TextField("Player name", text: $appState.playerName)
                .textInputAutocapitalization(.words)
                .submitLabel(.done)
                .padding()
                .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
                .accessibilityLabel("Player Name")
            Toggle("Sound", isOn: $appState.soundEnabled)
                .accessibilityLabel("Sound")
            Toggle("Reduce Motion", isOn: $appState.reducedMotion)
                .accessibilityLabel("Reduce Motion")
            Spacer()
        }
        .padding(24)
    }
}

struct PrimaryButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.title3.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
        }
        .buttonStyle(.borderedProminent)
        .tint(.orange)
    }
}

struct SecondaryButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
        }
        .buttonStyle(.bordered)
        .tint(.white)
    }
}

struct MetricRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
            Spacer()
            Text(value).bold()
        }
        .font(.title3)
        .padding()
        .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct HeaderBar: View {
    let title: String
    let onClose: () -> Void

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 34, weight: .black, design: .rounded))
            Spacer()
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.headline.bold())
                    .frame(width: 42, height: 42)
            }
            .buttonStyle(.bordered)
            .accessibilityLabel("Title")
        }
    }
}
