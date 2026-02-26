import Foundation

/// ステージのデータモデル
/// 色と数モード用のステージ定義（MVP: レベル1）
struct Stage: Identifiable, Codable {
    let id: String
    let world: Int
    let stageNumber: Int
    let mode: GameMode
    let title: String
    let targetColor: BubbleColor
    let targetCount: Int
    let availableColors: [BubbleColor]
    let totalBubbles: Int
    let timeLimit: Int?
    let star2ScoreThreshold: Int
    let star3ScoreThreshold: Int

    /// 色の分布（targetColor: N個、他色: 残り）
    /// 例: targetCount=2, totalBubbles=5 → targetColor 2個 + 他色 3個
    var colorDistribution: [BubbleColor: Int] {
        var dist: [BubbleColor: Int] = [targetColor: targetCount]
        let others = availableColors.filter { $0 != targetColor }
        let otherCount = totalBubbles - targetCount
        if others.isEmpty {
            return dist
        }
        let perOther = otherCount / others.count
        let remainder = otherCount % others.count
        for (i, c) in others.enumerated() {
            dist[c] = perOther + (i < remainder ? 1 : 0)
        }
        return dist
    }
}

// MARK: - レベル1ステージデータ

extension Stage {
    /// 色と数モード レベル1（2色・2〜3個）のステージ一覧
    static let colorNumberLevel1Stages: [Stage] = [
        Stage(
            id: "color_1_1",
            world: 1,
            stageNumber: 1,
            mode: .colorNumber,
            title: "赤を見つけよう",
            targetColor: .red,
            targetCount: 2,
            availableColors: [.red, .blue],
            totalBubbles: 5,
            timeLimit: nil,
            star2ScoreThreshold: 50,
            star3ScoreThreshold: 100
        ),
        Stage(
            id: "color_1_2",
            world: 1,
            stageNumber: 2,
            mode: .colorNumber,
            title: "青を見つけよう",
            targetColor: .blue,
            targetCount: 3,
            availableColors: [.red, .blue],
            totalBubbles: 6,
            timeLimit: nil,
            star2ScoreThreshold: 60,
            star3ScoreThreshold: 120
        ),
        Stage(
            id: "color_1_3",
            world: 1,
            stageNumber: 3,
            mode: .colorNumber,
            title: "赤を3つ",
            targetColor: .red,
            targetCount: 3,
            availableColors: [.red, .blue],
            totalBubbles: 7,
            timeLimit: nil,
            star2ScoreThreshold: 70,
            star3ScoreThreshold: 140
        ),
        Stage(
            id: "color_1_4",
            world: 1,
            stageNumber: 4,
            mode: .colorNumber,
            title: "黄を見つけよう",
            targetColor: .yellow,
            targetCount: 2,
            availableColors: [.red, .yellow],
            totalBubbles: 5,
            timeLimit: nil,
            star2ScoreThreshold: 50,
            star3ScoreThreshold: 100
        ),
        Stage(
            id: "color_1_5",
            world: 1,
            stageNumber: 5,
            mode: .colorNumber,
            title: "緑を3つ",
            targetColor: .green,
            targetCount: 3,
            availableColors: [.blue, .green],
            totalBubbles: 6,
            timeLimit: nil,
            star2ScoreThreshold: 60,
            star3ScoreThreshold: 120
        )
    ]
}
