import Foundation

/// ステージのデータモデル
/// 色と数モード用のステージ定義（MVP: レベル1）
struct Stage: Identifiable, Codable, Hashable {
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
    /// パターン認識モード用のシーケンス（nilの場合はColorNumberモード）
    let patternSequence: [BubbleColor]?

    init(
        id: String,
        world: Int,
        stageNumber: Int,
        mode: GameMode,
        title: String,
        targetColor: BubbleColor,
        targetCount: Int,
        availableColors: [BubbleColor],
        totalBubbles: Int,
        timeLimit: Int?,
        star2ScoreThreshold: Int,
        star3ScoreThreshold: Int,
        patternSequence: [BubbleColor]? = nil
    ) {
        self.id = id
        self.world = world
        self.stageNumber = stageNumber
        self.mode = mode
        self.title = title
        self.targetColor = targetColor
        self.targetCount = targetCount
        self.availableColors = availableColors
        self.totalBubbles = totalBubbles
        self.timeLimit = timeLimit
        self.star2ScoreThreshold = star2ScoreThreshold
        self.star3ScoreThreshold = star3ScoreThreshold
        self.patternSequence = patternSequence
    }

    /// 色の分布（targetColor: N個、他色: 残り）
    /// パターンモードの場合は patternSequence のユニークな色を均等割り
    /// 例: targetCount=2, totalBubbles=5 → targetColor 2個 + 他色 3個
    var colorDistribution: [BubbleColor: Int] {
        // パターンモード: patternSequence のユニークな色を均等割り
        if let sequence = patternSequence, !sequence.isEmpty {
            let uniqueColors = sequence.reduce(into: [BubbleColor]()) { result, color in
                if !result.contains(color) { result.append(color) }
            }
            guard !uniqueColors.isEmpty else { return [:] }
            let perColor = totalBubbles / uniqueColors.count
            let remainder = totalBubbles % uniqueColors.count
            var dist: [BubbleColor: Int] = [:]
            for (i, c) in uniqueColors.enumerated() {
                dist[c] = perColor + (i < remainder ? 1 : 0)
            }
            return dist
        }
        // ColorNumberモード: targetColor N個 + 他色均等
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
    /// パターン認識モード レベル1（2〜3色・2〜3ステップ）のステージ一覧
    static let patternLevel1Stages: [Stage] = [
        Stage(
            id: "pattern_1_1",
            world: 1,
            stageNumber: 1,
            mode: .pattern,
            title: "じゅんばんにタップ",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .blue],
            totalBubbles: 6,
            timeLimit: nil,
            star2ScoreThreshold: 50,
            star3ScoreThreshold: 150,
            patternSequence: [.red, .blue]
        ),
        Stage(
            id: "pattern_1_2",
            world: 1,
            stageNumber: 2,
            mode: .pattern,
            title: "じゅんばんにタップ",
            targetColor: .blue,
            targetCount: 0,
            availableColors: [.blue, .red],
            totalBubbles: 6,
            timeLimit: nil,
            star2ScoreThreshold: 50,
            star3ScoreThreshold: 150,
            patternSequence: [.blue, .red]
        ),
        Stage(
            id: "pattern_1_3",
            world: 1,
            stageNumber: 3,
            mode: .pattern,
            title: "じゅんばんにタップ",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .blue],
            totalBubbles: 6,
            timeLimit: nil,
            star2ScoreThreshold: 50,
            star3ScoreThreshold: 150,
            patternSequence: [.red, .blue, .red]
        ),
        Stage(
            id: "pattern_1_4",
            world: 1,
            stageNumber: 4,
            mode: .pattern,
            title: "じゅんばんにタップ",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .blue, .yellow],
            totalBubbles: 9,
            timeLimit: nil,
            star2ScoreThreshold: 50,
            star3ScoreThreshold: 150,
            patternSequence: [.red, .blue, .yellow]
        ),
        Stage(
            id: "pattern_1_5",
            world: 1,
            stageNumber: 5,
            mode: .pattern,
            title: "じゅんばんにタップ",
            targetColor: .blue,
            targetCount: 0,
            availableColors: [.blue, .yellow, .red],
            totalBubbles: 9,
            timeLimit: nil,
            star2ScoreThreshold: 50,
            star3ScoreThreshold: 150,
            patternSequence: [.blue, .yellow, .red]
        )
    ]

    /// パターン認識モード レベル2（3色・3ステップ）のステージ一覧
    static let patternLevel2Stages: [Stage] = [
        Stage(
            id: "pattern_2_1",
            world: 2,
            stageNumber: 1,
            mode: .pattern,
            title: "みっつのじゅんばん",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .blue, .yellow],
            totalBubbles: 9,
            timeLimit: nil,
            star2ScoreThreshold: 80,
            star3ScoreThreshold: 200,
            patternSequence: [.red, .blue, .yellow]
        ),
        Stage(
            id: "pattern_2_2",
            world: 2,
            stageNumber: 2,
            mode: .pattern,
            title: "みっつのじゅんばん",
            targetColor: .yellow,
            targetCount: 0,
            availableColors: [.yellow, .red, .blue],
            totalBubbles: 9,
            timeLimit: nil,
            star2ScoreThreshold: 80,
            star3ScoreThreshold: 200,
            patternSequence: [.yellow, .red, .blue]
        ),
        Stage(
            id: "pattern_2_3",
            world: 2,
            stageNumber: 3,
            mode: .pattern,
            title: "みっつのじゅんばん",
            targetColor: .blue,
            targetCount: 0,
            availableColors: [.blue, .green, .red],
            totalBubbles: 9,
            timeLimit: nil,
            star2ScoreThreshold: 80,
            star3ScoreThreshold: 200,
            patternSequence: [.blue, .green, .red]
        ),
        Stage(
            id: "pattern_2_4",
            world: 2,
            stageNumber: 4,
            mode: .pattern,
            title: "みっつのじゅんばん",
            targetColor: .green,
            targetCount: 0,
            availableColors: [.green, .yellow, .blue],
            totalBubbles: 9,
            timeLimit: nil,
            star2ScoreThreshold: 80,
            star3ScoreThreshold: 200,
            patternSequence: [.green, .yellow, .blue]
        ),
        Stage(
            id: "pattern_2_5",
            world: 2,
            stageNumber: 5,
            mode: .pattern,
            title: "みっつのじゅんばん",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .yellow, .green],
            totalBubbles: 9,
            timeLimit: nil,
            star2ScoreThreshold: 80,
            star3ScoreThreshold: 200,
            patternSequence: [.red, .yellow, .green]
        )
    ]

    /// パターン認識モード レベル3（3〜4色・4〜5ステップ）のステージ一覧
    static let patternLevel3Stages: [Stage] = [
        // ステージ1: 4ステップ・3色（赤→青→黄→赤）折り返しパターン
        Stage(
            id: "pattern_3_1",
            world: 3,
            stageNumber: 1,
            mode: .pattern,
            title: "ながいじゅんばん",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .blue, .yellow],
            totalBubbles: 12,
            timeLimit: nil,
            star2ScoreThreshold: 120,
            star3ScoreThreshold: 280,
            patternSequence: [.red, .blue, .yellow, .red]
        ),
        // ステージ2: 4ステップ・3色（青→緑→青→黄）同じ色が折り返すパターン
        Stage(
            id: "pattern_3_2",
            world: 3,
            stageNumber: 2,
            mode: .pattern,
            title: "ながいじゅんばん",
            targetColor: .blue,
            targetCount: 0,
            availableColors: [.blue, .green, .yellow],
            totalBubbles: 12,
            timeLimit: nil,
            star2ScoreThreshold: 120,
            star3ScoreThreshold: 280,
            patternSequence: [.blue, .green, .blue, .yellow]
        ),
        // ステージ3: 5ステップ・3色（黄→赤→青→黄→赤）繰り返しパターン
        Stage(
            id: "pattern_3_3",
            world: 3,
            stageNumber: 3,
            mode: .pattern,
            title: "ながいじゅんばん",
            targetColor: .yellow,
            targetCount: 0,
            availableColors: [.yellow, .red, .blue],
            totalBubbles: 15,
            timeLimit: nil,
            star2ScoreThreshold: 120,
            star3ScoreThreshold: 280,
            patternSequence: [.yellow, .red, .blue, .yellow, .red]
        ),
        // ステージ4: 4ステップ・4色（赤→青→緑→紫）新色導入パターン
        Stage(
            id: "pattern_3_4",
            world: 3,
            stageNumber: 4,
            mode: .pattern,
            title: "ながいじゅんばん",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .blue, .green, .purple],
            totalBubbles: 12,
            timeLimit: nil,
            star2ScoreThreshold: 120,
            star3ScoreThreshold: 280,
            patternSequence: [.red, .blue, .green, .purple]
        ),
        // ステージ5: 5ステップ・4色（緑→オレンジ→青→緑→オレンジ）複雑な繰り返しパターン
        Stage(
            id: "pattern_3_5",
            world: 3,
            stageNumber: 5,
            mode: .pattern,
            title: "ながいじゅんばん",
            targetColor: .green,
            targetCount: 0,
            availableColors: [.green, .orange, .blue, .yellow],
            totalBubbles: 15,
            timeLimit: nil,
            star2ScoreThreshold: 120,
            star3ScoreThreshold: 280,
            patternSequence: [.green, .orange, .blue, .green, .orange]
        )
    ]

    // MARK: - 音楽チャレンジモード ステージデータ

    /// 音楽チャレンジモード レベル1（3音）のステージ一覧
    /// 音階マッピング: red=ド, orange=レ, yellow=ミ, green=ファ, cyan=ソ, blue=ラ, purple=シ
    static let musicLevel1Stages: [Stage] = [
        Stage(
            id: "music_1_1",
            world: 1,
            stageNumber: 1,
            mode: .music,
            title: "ド・レ・ミ",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .orange, .yellow, .green, .cyan, .blue, .purple],
            totalBubbles: 7,
            timeLimit: nil,
            star2ScoreThreshold: 50,
            star3ScoreThreshold: 150,
            patternSequence: [.red, .orange, .yellow]
        ),
        Stage(
            id: "music_1_2",
            world: 1,
            stageNumber: 2,
            mode: .music,
            title: "ド・ミ・ソ",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .orange, .yellow, .green, .cyan, .blue, .purple],
            totalBubbles: 7,
            timeLimit: nil,
            star2ScoreThreshold: 50,
            star3ScoreThreshold: 150,
            patternSequence: [.red, .yellow, .cyan]
        ),
        Stage(
            id: "music_1_3",
            world: 1,
            stageNumber: 3,
            mode: .music,
            title: "レ・ミ・ファ",
            targetColor: .orange,
            targetCount: 0,
            availableColors: [.red, .orange, .yellow, .green, .cyan, .blue, .purple],
            totalBubbles: 7,
            timeLimit: nil,
            star2ScoreThreshold: 50,
            star3ScoreThreshold: 150,
            patternSequence: [.orange, .yellow, .green]
        )
    ]

    /// 音楽チャレンジモード レベル2（5音）のステージ一覧
    static let musicLevel2Stages: [Stage] = [
        Stage(
            id: "music_2_1",
            world: 2,
            stageNumber: 1,
            mode: .music,
            title: "ド〜ソ",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .orange, .yellow, .green, .cyan, .blue, .purple],
            totalBubbles: 7,
            timeLimit: nil,
            star2ScoreThreshold: 80,
            star3ScoreThreshold: 200,
            patternSequence: [.red, .orange, .yellow, .green, .cyan]
        ),
        Stage(
            id: "music_2_2",
            world: 2,
            stageNumber: 2,
            mode: .music,
            title: "チューリップ",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .orange, .yellow, .green, .cyan, .blue, .purple],
            totalBubbles: 7,
            timeLimit: nil,
            star2ScoreThreshold: 80,
            star3ScoreThreshold: 200,
            patternSequence: [.red, .orange, .yellow, .red, .yellow]
        )
    ]

    /// 音楽チャレンジモード レベル3（7音）のステージ一覧
    static let musicLevel3Stages: [Stage] = [
        Stage(
            id: "music_3_1",
            world: 3,
            stageNumber: 1,
            mode: .music,
            title: "全音階",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .orange, .yellow, .green, .cyan, .blue, .purple],
            totalBubbles: 7,
            timeLimit: nil,
            star2ScoreThreshold: 120,
            star3ScoreThreshold: 280,
            patternSequence: [.red, .orange, .yellow, .green, .cyan, .blue, .purple]
        ),
        Stage(
            id: "music_3_2",
            world: 3,
            stageNumber: 2,
            mode: .music,
            title: "きらきら星",
            targetColor: .red,
            targetCount: 0,
            availableColors: [.red, .orange, .yellow, .green, .cyan, .blue, .purple],
            totalBubbles: 7,
            timeLimit: nil,
            star2ScoreThreshold: 120,
            star3ScoreThreshold: 280,
            patternSequence: [.red, .red, .cyan, .cyan, .blue, .blue, .cyan]
        )
    ]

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
            star2ScoreThreshold: 15,  // targetCount=2: ミスあり最大=20点、1ミスでも★2
            star3ScoreThreshold: 70   // 参照用: ノーミス最大スコア（2*10+50）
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
            star2ScoreThreshold: 20,  // targetCount=3: ミスあり最大=30点、1ミスでも★2
            star3ScoreThreshold: 80   // 参照用: ノーミス最大スコア（3*10+50）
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
            star2ScoreThreshold: 20,  // targetCount=3: ミスあり最大=30点、1ミスでも★2
            star3ScoreThreshold: 80   // 参照用: ノーミス最大スコア（3*10+50）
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
            star2ScoreThreshold: 15,  // targetCount=2: ミスあり最大=20点、1ミスでも★2
            star3ScoreThreshold: 70   // 参照用: ノーミス最大スコア（2*10+50）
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
            star2ScoreThreshold: 20,  // targetCount=3: ミスあり最大=30点、1ミスでも★2
            star3ScoreThreshold: 80   // 参照用: ノーミス最大スコア（3*10+50）
        )
    ]
}
