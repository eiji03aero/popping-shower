import Foundation
import CoreGraphics

/// ゲーム定数
/// ゲームロジックで使用する定数を定義
enum GameConstants {
    // MARK: - バブル
    static let bubbleSize: CGFloat = 80.0
    /// バブルサイズのランダム変動幅（±）
    static let bubbleSizeVariance: CGFloat = 8.0
    /// バブル同士の最小間隔（重複防止用）
    static let bubbleMinSpacing: CGFloat = 20.0
    /// 画面端からの余白
    static let bubbleEdgePadding: CGFloat = 40.0

    // MARK: - スコア
    static let correctScore = 10
    /// 幼児向け設計: 不正解時の減点なし（0固定）
    static let missScore = 0
    /// ノーミスボーナス（全正解でクリア時）
    static let noMissBonus = 50

    // MARK: - スター閾値（色と数モード用、スコア絶対値）
    /// ★2: このスコア以上で2スター
    static let star2DefaultThreshold = 50
    /// ★3: このスコア以上かつノーミスで3スター
    static let star3DefaultThreshold = 100

    // MARK: - アニメーション
    static let bubbleAppearDuration = 0.3
    static let bubblePopDuration = 0.2
}
