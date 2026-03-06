import Foundation

// MARK: - ParentType

/// 両親の種類（パパ or ママ）
enum ParentType: String, Codable, CaseIterable {
    case father = "father"
    case mother = "mother"
}

// MARK: - ParentPhoto

/// 両親の写真
/// 設計: docs/designs/02_data_design.md の ParentPhoto に準拠
struct ParentPhoto: Codable, Equatable {
    let id: String
    let imageFileName: String
    let parentType: ParentType
    let createdAt: Date

    init(id: String, imageFileName: String, parentType: ParentType, createdAt: Date = Date()) {
        self.id = id
        self.imageFileName = imageFileName
        self.parentType = parentType
        self.createdAt = createdAt
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        imageFileName = try container.decode(String.self, forKey: .imageFileName)
        parentType = try container.decode(ParentType.self, forKey: .parentType)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? Date()
    }

    enum CodingKeys: String, CodingKey {
        case id
        case imageFileName
        case parentType
        case createdAt
    }
}

// MARK: - StageResult

/// ステージのクリア結果
/// 設計: docs/designs/02_data_design.md の StageResult に準拠
struct StageResult: Codable, Equatable {
    let stageId: String
    var stars: Int           // 0〜3
    var score: Int
    var cleared: Bool
    var playCount: Int
    var lastPlayedAt: Date
}

// MARK: - ModeProgress

/// ゲームモードの進捗状況
/// 設計: docs/designs/02_data_design.md の ModeProgress に準拠
struct ModeProgress: Codable {
    var stages: [StageResult]
    var currentStageIndex: Int
    var highScore: Int

    static var initial: ModeProgress {
        ModeProgress(stages: [], currentStageIndex: 0, highScore: 0)
    }
}

// MARK: - UserData

/// ユーザーデータのモデル
/// 進捗状況、スター獲得状況、設定情報を管理
/// 設計: docs/designs/02_data_design.md の UserSettings に準拠
struct UserData: Codable {
    /// 両親の写真
    var parentPhotos: [ParentPhoto]
    /// 音量 (0.0 - 1.0)
    var soundVolume: Double
    /// 色と数モードの進捗
    var colorNumberProgress: ModeProgress
    /// パターン認識モードの進捗
    var patternProgress: ModeProgress

    // MARK: - Default

    static let `default` = UserData(parentPhotos: [], soundVolume: 1.0, colorNumberProgress: .initial, patternProgress: .initial)

    // MARK: - Init

    init(parentPhotos: [ParentPhoto] = [], soundVolume: Double = 1.0, colorNumberProgress: ModeProgress = .initial, patternProgress: ModeProgress = .initial) {
        self.parentPhotos = parentPhotos
        self.soundVolume = soundVolume
        self.colorNumberProgress = colorNumberProgress
        self.patternProgress = patternProgress
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        parentPhotos = try container.decodeIfPresent([ParentPhoto].self, forKey: .parentPhotos) ?? []
        soundVolume = try container.decodeIfPresent(Double.self, forKey: .soundVolume) ?? 1.0
        colorNumberProgress = try container.decodeIfPresent(ModeProgress.self, forKey: .colorNumberProgress) ?? .initial
        patternProgress = try container.decodeIfPresent(ModeProgress.self, forKey: .patternProgress) ?? .initial
    }

    enum CodingKeys: String, CodingKey {
        case parentPhotos
        case soundVolume
        case colorNumberProgress
        case patternProgress
    }
}
