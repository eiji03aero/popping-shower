import Foundation
import SwiftUI
import Combine

/// メロディチャレンジモード専用のゲームロジックViewModel
/// お手本メロディを聴いて、同じ順番で7音階バブルをタップするゲームを管理する
///
/// 設計の特徴:
/// - 7音階バブルを固定配置（MusicFreePlayViewModelと同じレイアウト）
/// - ゲーム開始時にお手本メロディを自動再生
/// - 不正解時はミスカウント増加のみ（ステップリセットなし = 幼児向け優しい設計）
/// - replayMelody() でお手本を再再生可能
/// - お手本再生中（isPlayingMelody）はタップ無効
final class MelodyChallengeViewModel: ObservableObject {

    // MARK: - Published

    /// ゲームの現在の状態
    @Published private(set) var gameState: GameState = .playing
    /// 画面に表示するバブルの配列（7音階固定）
    @Published private(set) var bubbles: [Bubble] = []
    /// 現在のスコア
    @Published private(set) var score: Int = 0
    /// ミス回数
    @Published private(set) var missCount: Int = 0
    /// フィードバックメッセージ（正解・不正解の一時表示用）
    @Published private(set) var feedbackMessage: String?
    /// クリア時のスター数（1〜3）
    @Published private(set) var finalStars: Int = 0
    /// 現在何音目をタップすべきか（0始まり）
    @Published private(set) var currentStepIndex: Int = 0
    /// お手本メロディ再生中フラグ（trueの間はタップ無効）
    @Published private(set) var isPlayingMelody: Bool = false

    // MARK: - Properties

    /// 対象ステージ
    let stage: Stage

    // MARK: - Computed Properties

    /// 音階シーケンス（stage.patternSequenceから取得）
    var melodySequence: [BubbleColor] { stage.patternSequence ?? [] }

    /// シーケンスの総ステップ数
    var totalSteps: Int { melodySequence.count }

    /// ステージのタイトル
    var stageTitle: String { stage.title }

    // MARK: - Dependencies

    private let audioService: AudioService
    private let scoreCalculator = ScoreCalculator()

    // MARK: - Note Mapping（MusicFreePlayViewModelと同じ）

    /// 音階とカラーとラベルのマッピング（固定順序: ド〜シ）
    private let noteMap: [(note: String, label: String, color: BubbleColor)] = [
        (SoundFiles.noteDo, "ド", .red),
        (SoundFiles.noteRe, "レ", .orange),
        (SoundFiles.noteMi, "ミ", .yellow),
        (SoundFiles.noteFa, "ファ", .green),
        (SoundFiles.noteSo, "ソ", .cyan),
        (SoundFiles.noteLa, "ラ", .blue),
        (SoundFiles.noteSi, "シ", .purple),
    ]

    // MARK: - Init

    init(stage: Stage = Stage.musicLevel1Stages[0], audioService: AudioService = .shared) {
        self.stage = stage
        self.audioService = audioService
    }

    // MARK: - Public Methods

    /// ゲームを開始する
    /// 7音階バブルを固定レイアウトで生成し、少し遅延してからお手本メロディを自動再生する
    /// - Parameter bounds: GeometryReaderから渡される表示領域（CGRect）
    func startGame(bounds: CGRect) {
        guard gameState == .playing, bubbles.isEmpty else { return }

        let size = GameConstants.bubbleSize
        let width = bounds.width
        let height = bounds.height

        // MusicFreePlayViewModelと同じレイアウト定義
        // 上段（y=30%）: ド・レ・ミ を3等分横並び
        // 中段（y=55%）: ファ・ソ を2等分横並び
        // 下段（y=75%）: ラ・シ を2等分横並び
        let positions: [CGPoint] = [
            // 上段: 3バブル（ド・レ・ミ）
            CGPoint(x: width * 0.20, y: height * 0.30),
            CGPoint(x: width * 0.50, y: height * 0.30),
            CGPoint(x: width * 0.80, y: height * 0.30),
            // 中段: 2バブル（ファ・ソ）
            CGPoint(x: width * 0.33, y: height * 0.55),
            CGPoint(x: width * 0.67, y: height * 0.55),
            // 下段: 2バブル（ラ・シ）
            CGPoint(x: width * 0.33, y: height * 0.75),
            CGPoint(x: width * 0.67, y: height * 0.75),
        ]

        bubbles = noteMap.enumerated().map { index, entry in
            Bubble(
                color: entry.color,
                position: positions[index],
                size: size,
                state: .visible
            )
        }

        // バブル配置後、1.0秒遅延してからお手本メロディを自動再生
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.playMelody()
        }
    }

    /// お手本メロディを再再生する（リプレイボタン用）
    func replayMelody() {
        guard !isPlayingMelody else { return }
        playMelody()
    }

    /// タップされたバブルを処理する（メロディシーケンス判定）
    /// - Parameter bubble: タップされたバブル
    func handleTap(bubble: Bubble) {
        // お手本再生中はタップ無効
        guard !isPlayingMelody else { return }
        guard gameState == .playing else { return }
        guard bubble.state == .visible else { return }
        guard currentStepIndex < melodySequence.count else { return }

        let expectedColor = melodySequence[currentStepIndex]

        if bubble.color == expectedColor {
            // 正解: バブルの音を鳴らして → popアニメーション → ステップを進める
            let noteFile = noteForColor(bubble.color)
            audioService.playSound(named: SoundFiles.bubblePopCorrect)
            audioService.playNote(note: noteFile)
            popBubble(bubble)
            showFeedback("せいかい！")
            score += 10
            currentStepIndex += 1

            if currentStepIndex >= melodySequence.count {
                // 全ステップ完了 → 完成処理
                DispatchQueue.main.asyncAfter(deadline: .now() + GameConstants.bubblePopDuration + 0.1) { [weak self] in
                    self?.completeMelody()
                }
            }
        } else {
            // 不正解: 間違い音を鳴らして → ミスカウント増加（ステップはリセットしない = 優しい設計）
            audioService.playSound(named: SoundFiles.bubblePopWrong)
            missCount += 1
            let expectedNote = noteMap.first(where: { $0.color == expectedColor })?.label ?? ""
            showFeedback("\(expectedNote)をならしてね")
        }
    }

    /// バブルの色からノートラベルを返す（View側での音階表示用）
    /// - Parameter bubble: 対象のバブル
    /// - Returns: 音階ラベル文字列（例: "ド"）
    func noteLabel(for bubble: Bubble) -> String? {
        noteMap.first(where: { $0.color == bubble.color })?.label
    }

    // MARK: - Private Methods

    /// お手本メロディを再生する
    private func playMelody() {
        guard !melodySequence.isEmpty else { return }
        isPlayingMelody = true

        let melodyNotes = melodySequence.map { noteForColor($0) }
        audioService.playNoteSequence(notes: melodyNotes) { [weak self] in
            DispatchQueue.main.async {
                self?.isPlayingMelody = false
            }
        }
    }

    /// メロディクリア時の完成処理
    private func completeMelody() {
        // スコア計算（ScoreCalculator.calculatePatternScoreを流用）
        let baseScore = scoreCalculator.calculatePatternScore(missCount: missCount)
        score += baseScore

        // スター数を計算
        finalStars = scoreCalculator.calculateStars(
            score: score,
            star2Threshold: stage.star2ScoreThreshold,
            noMiss: missCount == 0
        )

        // 完成演出: お手本メロディを再生してから拍手・ゲームクリア
        isPlayingMelody = true
        let completionNotes = melodySequence.map { noteForColor($0) }
        audioService.playNoteSequence(notes: completionNotes) { [weak self] in
            DispatchQueue.main.async {
                self?.isPlayingMelody = false
                self?.audioService.playSound(named: SoundFiles.applause)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    self?.gameState = .completed
                }
            }
        }
    }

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

    /// バブルの色に対応する音階ファイル名を返す
    private func noteForColor(_ color: BubbleColor) -> String {
        noteMap.first(where: { $0.color == color })?.note ?? SoundFiles.noteDo
    }
}
