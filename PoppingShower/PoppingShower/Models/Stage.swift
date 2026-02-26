import Foundation

/// ステージのデータモデル
/// ステージのお題、難易度、クリア条件を管理
struct Stage: Identifiable, Codable {
    let id: Int
    // TODO: ゲームモード（色と数、パターン、音階）
    // TODO: レベル（1〜3）
    // TODO: お題データ（色と数、パターン配列、メロディ配列）
    // TODO: クリア条件（目標スコア、制限時間）
    // TODO: スター獲得条件（1〜3スター）
}
