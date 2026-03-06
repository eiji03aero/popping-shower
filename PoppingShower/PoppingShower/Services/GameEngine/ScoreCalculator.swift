import Foundation

/// スコア計算ロジック
/// 正解数、ミス数、残り時間からスコアとスター数を計算
final class ScoreCalculator {

    /// スコアを計算する
    /// - Parameters:
    ///   - correctCount: 正解数
    ///   - missCount: 不正解数（減点なし）
    ///   - timeRemaining: 残り時間（秒、nilの場合は0として扱う）
    /// - Returns: 合計スコア
    func calculateScore(correctCount: Int, missCount: Int, timeRemaining: Int?) -> Int {
        var score = correctCount * GameConstants.correctScore
        score += missCount * GameConstants.missScore
        if missCount == 0 && correctCount > 0 {
            score += GameConstants.noMissBonus
        }
        if let remaining = timeRemaining, remaining > 0 {
            score += remaining
        }
        return max(0, score)
    }

    /// パターンモードのスコアを計算する
    /// - Parameter missCount: 不正解数
    /// - Returns: 合計スコア（完成50点 + ノーミスボーナス100点）
    func calculatePatternScore(missCount: Int) -> Int {
        var score = 50  // パターン完成基本点
        if missCount == 0 {
            score += 100  // ノーミスボーナス
        }
        return score
    }

    /// スター数を計算する（色と数モード用）
    /// - Parameters:
    ///   - score: 獲得スコア
    ///   - star2Threshold: ★2の閾値（ミスあり時の高スコア基準）
    ///   - noMiss: ノーミスかどうか
    /// - Returns: 1〜3
    /// - Note: ★3はノーミスクリアで獲得。★2はミスありでstar2Threshold以上。★1はそれ以外。
    func calculateStars(
        score: Int,
        star2Threshold: Int,
        noMiss: Bool
    ) -> Int {
        if noMiss {
            return 3
        }
        if score >= star2Threshold {
            return 2
        }
        return 1
    }
}
