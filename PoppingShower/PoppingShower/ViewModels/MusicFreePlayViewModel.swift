import Foundation
import SwiftUI
import Combine

/// 音階フリープレイモード専用のゲームロジックViewModel
/// 7つの音階バブルを固定配置し、タップすると音が鳴ってバブルが割れ、
/// すぐ復活するエンドレスなロジックを管理する
final class MusicFreePlayViewModel: ObservableObject {
    // MARK: - Published

    @Published private(set) var bubbles: [Bubble] = []

    // MARK: - Dependencies

    private let audioService = AudioService.shared

    // MARK: - Note Mapping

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

    // MARK: - Public Methods

    /// バブルの色からノートラベルを返す
    /// - Parameter bubble: 対象のバブル
    /// - Returns: 音階ラベル文字列（例: "ド"）。マッピングに存在しない場合は nil
    func noteLabel(for bubble: Bubble) -> String? {
        noteMap.first(where: { $0.color == bubble.color })?.label
    }

    /// ゲーム開始: 7つのバブルを固定レイアウトで生成する
    /// - Parameter bounds: GeometryReader から渡される表示領域（CGRect）
    func startGame(bounds: CGRect) {
        guard bubbles.isEmpty else { return }

        let size = GameConstants.bubbleSize
        let width = bounds.width
        let height = bounds.height

        // レイアウト定義
        // 上段（y=30%）: ド・レ・ミ を3等分横並び
        // 中段（y=55%）: ファ・ソ を2等分横並び
        // 下段（y=75%）: ラ・シ を2等分横並び
        let positions: [CGPoint] = [
            // 上段: 3バブル（インデックス0,1,2）
            CGPoint(x: width * 0.20, y: height * 0.30),
            CGPoint(x: width * 0.50, y: height * 0.30),
            CGPoint(x: width * 0.80, y: height * 0.30),
            // 中段: 2バブル（インデックス3,4）
            CGPoint(x: width * 0.33, y: height * 0.55),
            CGPoint(x: width * 0.67, y: height * 0.55),
            // 下段: 2バブル（インデックス5,6）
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
    }

    /// タップ処理: 音を鳴らして → バブルを割って → 復活させる
    /// - Parameter bubble: タップされたバブル
    func handleTap(bubble: Bubble) {
        guard bubble.state == .visible else { return }
        guard let index = bubbles.firstIndex(where: { $0.id == bubble.id }) else { return }
        guard index < noteMap.count else { return }

        // 1. 音を鳴らす
        audioService.playNote(note: noteMap[index].note)

        // 2. popアニメーション開始
        withAnimation(.easeOut(duration: GameConstants.bubblePopDuration)) {
            bubbles[index].state = .popping
        }

        // 3. アニメーション完了後に hidden へ
        let popDuration = GameConstants.bubblePopDuration
        DispatchQueue.main.asyncAfter(deadline: .now() + popDuration) { [weak self] in
            self?.bubbles[index].state = .hidden

            // 4. 0.2秒後にバブルを復活させる
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                withAnimation(.easeIn(duration: GameConstants.bubbleAppearDuration)) {
                    self?.bubbles[index].state = .visible
                }
            }
        }
    }
}
