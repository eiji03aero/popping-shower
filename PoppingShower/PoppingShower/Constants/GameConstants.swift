import Foundation
import CoreGraphics

/// ゲーム定数
/// ゲームロジックで使用する定数を定義
enum GameConstants {
    // TODO: バブルサイズ
    static let bubbleSize: CGFloat = 80.0

    // TODO: スコア係数
    static let correctScore = 10
    static let missScore = -5

    // TODO: スター獲得条件（スコア比率）
    static let star1Threshold = 0.5 // 50%以上
    static let star2Threshold = 0.75 // 75%以上
    static let star3Threshold = 0.95 // 95%以上

    // TODO: アニメーション時間
    static let bubbleAppearDuration = 0.3
    static let bubblePopDuration = 0.2

    // TODO: その他ゲームバランス定数
}
