import Foundation
import Combine
import SwiftUI

/// パターン認識モード専用のゲームロジックViewModel
/// 指定された順序でバブルをタップするゲームを管理する
final class PatternGameViewModel: ObservableObject {
    // MARK: - Published
    @Published private(set) var gameState: GameState = .playing
    @Published private(set) var bubbles: [Bubble] = []
    @Published private(set) var score: Int = 0
    @Published private(set) var missCount: Int = 0
    @Published private(set) var feedbackMessage: String?
    @Published private(set) var finalStars: Int = 0
    /// 現在何番目のステップか（0始まり）
    @Published private(set) var currentStepIndex: Int = 0

    // MARK: - Dependencies
    private var stage: Stage
    private let audioService: AudioService
    private let bubbleGenerator = BubbleGenerator()
    private let collisionDetector = CollisionDetector()
    private let scoreCalculator = ScoreCalculator()

    // MARK: - Internal
    private var gameBounds: CGRect = .zero

    // MARK: - Computed Properties（Viewから参照用）
    /// パターンシーケンス（パターンモード用）
    var patternSequence: [BubbleColor] { stage.patternSequence ?? [] }
    var stageTitle: String { stage.title }
    var currentStage: Stage { stage }
    /// シーケンスの総ステップ数
    var totalSteps: Int { stage.patternSequence?.count ?? 0 }

    // MARK: - Init

    init(stage: Stage = Stage.patternLevel1Stages[0], audioService: AudioService = .shared) {
        self.stage = stage
        self.audioService = audioService
    }

    // MARK: - Public Methods

    /// ゲームをリセットして再開できる状態にする
    func resetGame() {
        gameState = .playing
        bubbles = []
        score = 0
        missCount = 0
        feedbackMessage = nil
        finalStars = 0
        currentStepIndex = 0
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
        // 出現アニメーション: scale/opacity を 0 から 1 にする（View側で処理）
    }

    /// タップされたバブルを処理する（シーケンス判定）
    func handleTap(bubble: Bubble) {
        guard gameState == .playing else { return }
        guard bubble.state == .visible else { return }
        guard let sequence = stage.patternSequence else { return }
        guard currentStepIndex < sequence.count else { return }

        let expectedColor = sequence[currentStepIndex]

        if bubble.color == expectedColor {
            // 正解: バブルを割って次のステップへ
            audioService.playSound(named: SoundFiles.bubblePopCorrect)
            audioService.playNote(note: noteForStepIndex(currentStepIndex))
            popBubble(bubble)
            showFeedback("せいかい！")
            currentStepIndex += 1
            if currentStepIndex >= sequence.count {
                completePattern()
            }
        } else {
            // 不正解: バブルは割れない、ミスカウントのみ
            audioService.playSound(named: SoundFiles.bubblePopWrong)
            missCount += 1
            showFeedback("\(expectedColor.displayName)をさわってね")
        }
    }

    // MARK: - Private Methods

    /// バブルをpopアニメーションしてからhidden状態にする
    private func popBubble(_ bubble: Bubble) {
        guard let index = bubbles.firstIndex(where: { $0.id == bubble.id }) else { return }
        withAnimation(.easeOut(duration: GameConstants.bubblePopDuration)) {
            bubbles[index].state = .popping
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + GameConstants.bubblePopDuration) { [weak self] in
            self?.bubbles[index].state = .hidden
        }
    }

    /// フィードバックメッセージを表示し、1.5秒後にクリアする
    private func showFeedback(_ message: String) {
        feedbackMessage = message
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.feedbackMessage = nil
        }
    }

    /// パターンクリア時の処理
    private func completePattern() {
        score = scoreCalculator.calculatePatternScore(missCount: missCount)
        finalStars = scoreCalculator.calculateStars(
            score: score,
            star2Threshold: stage.star2ScoreThreshold,
            noMiss: missCount == 0
        )
        // パターンシーケンスに対応するノート配列を構築して完成メロディを再生
        let completionNotes = (stage.patternSequence ?? []).enumerated().map { index, _ in
            noteForStepIndex(index)
        }
        audioService.playNoteSequence(notes: completionNotes) { [weak self] in
            self?.audioService.playSound(named: SoundFiles.applause)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                self?.gameState = .completed
            }
        }
    }

    /// ステップインデックスに対応する音階ファイル名を返す
    private func noteForStepIndex(_ index: Int) -> String {
        let noteMapping: [String] = [
            SoundFiles.noteDo,  // 0: ド
            SoundFiles.noteRe,  // 1: レ
            SoundFiles.noteMi,  // 2: ミ
            SoundFiles.noteFa,  // 3: ファ
            SoundFiles.noteSo,  // 4: ソ
            SoundFiles.noteLa,  // 5: ラ
            SoundFiles.noteSi,  // 6: シ
        ]
        guard index >= 0, index < noteMapping.count else { return SoundFiles.noteDo }
        return noteMapping[index]
    }
}
