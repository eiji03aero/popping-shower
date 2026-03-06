import Foundation
import Combine
import SwiftUI

/// ゲーム状態
enum GameState {
    case playing
    case paused
    case completed
}

/// ゲームロジックを管理するViewModel（色と数モード用）
final class GameViewModel: ObservableObject {
    // MARK: - Published
    @Published private(set) var gameState: GameState = .playing
    @Published private(set) var bubbles: [Bubble] = []
    @Published private(set) var score: Int = 0
    @Published private(set) var correctCount: Int = 0
    @Published private(set) var missCount: Int = 0
    @Published private(set) var feedbackMessage: String?
    @Published private(set) var finalStars: Int = 0

    // MARK: - Dependencies
    private var stage: Stage
    private let audioService: AudioService
    private let bubbleGenerator = BubbleGenerator()
    private let collisionDetector = CollisionDetector()
    private let scoreCalculator = ScoreCalculator()

    // MARK: - Internal
    private var gameBounds: CGRect = .zero

    var targetCount: Int { stage.targetCount }
    var targetColor: BubbleColor { stage.targetColor }
    var stageTitle: String { stage.title }
    var currentStage: Stage { stage }

    init(stage: Stage, audioService: AudioService = .shared) {
        self.stage = stage
        self.audioService = audioService
    }

    /// ゲームをリセットして再開できる状態にする
    func resetGame() {
        gameState = .playing
        bubbles = []
        score = 0
        correctCount = 0
        missCount = 0
        feedbackMessage = nil
        finalStars = 0
        gameBounds = .zero
    }

    /// 新しいステージを読み込んでゲームをリセットする
    func loadStage(_ newStage: Stage) {
        stage = newStage
        resetGame()
    }

    /// ゲームエリアのサイズを設定し、バブルを生成する
    func startGame(bounds: CGRect) {
        guard gameState == .playing, bubbles.isEmpty else { return }
        gameBounds = bounds
        let newBubbles = bubbleGenerator.generateBubbles(for: stage, in: bounds)
        bubbles = newBubbles
        // 出現アニメーション用に scale/opacity を 0 から 1 にする（View側で処理）
    }

    /// タップされたバブルを処理する
    func handleTap(bubble: Bubble) {
        guard gameState == .playing else { return }
        guard bubble.state == .visible else { return }

        if bubble.color == stage.targetColor {
            // 正解
            processCorrectTap(bubble: bubble)
        } else {
            // 不正解（割れない、フィードバックのみ）
            audioService.playSound(named: SoundFiles.bubblePopWrong)
            missCount += 1
            showFeedback("ちがうよ、\(stage.targetColor.displayName)をさがしてね")
        }
    }

    private func processCorrectTap(bubble: Bubble) {
        guard let index = bubbles.firstIndex(where: { $0.id == bubble.id }) else { return }
        audioService.playSound(named: SoundFiles.bubblePopCorrect)
        withAnimation(.easeOut(duration: GameConstants.bubblePopDuration)) {
            bubbles[index].state = .popping
        }
        correctCount += 1
        score = scoreCalculator.calculateScore(
            correctCount: correctCount,
            missCount: missCount,
            timeRemaining: nil
        )
        showFeedback("せいかい！")

        // 破裂アニメーション後に非表示
        DispatchQueue.main.asyncAfter(deadline: .now() + GameConstants.bubblePopDuration) { [weak self] in
            self?.bubbles[index].state = .hidden
            self?.checkCompletion()
        }
    }

    private func showFeedback(_ message: String) {
        feedbackMessage = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.feedbackMessage = nil
        }
    }

    private func checkCompletion() {
        if correctCount >= stage.targetCount {
            gameState = .completed
            audioService.playSound(named: SoundFiles.applause)
            finalStars = scoreCalculator.calculateStars(
                score: score,
                star2Threshold: stage.star2ScoreThreshold,
                noMiss: missCount == 0
            )
        }
    }
}
