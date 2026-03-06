import Foundation
import SwiftUI

/// ゲームモードの列挙型
enum GameMode: String, Codable, CaseIterable {
    case colorNumber = "ColorNumber"  // 色と数モード
    case pattern = "Pattern"          // パターン認識モード
    case music = "Music"              // 音階バブルモード

    /// モードの表示名
    var displayName: String {
        switch self {
        case .colorNumber: return "色と数"
        case .pattern: return "パターン"
        case .music: return "音階"
        }
    }

    /// モードの説明文
    var description: String {
        switch self {
        case .colorNumber: return "色と数を覚えよう"
        case .pattern: return "順番を覚えよう"
        case .music: return "音を楽しもう"
        }
    }

    /// モードのアイコン（絵文字）
    var icon: String {
        switch self {
        case .colorNumber: return "🎨"
        case .pattern: return "🔷"
        case .music: return "🎵"
        }
    }

    /// モードのアイコン名（Assets.xcassetsのimageset名）
    var iconName: String {
        switch self {
        case .colorNumber: return "ModeColorNumber"
        case .pattern: return "ModePattern"
        case .music: return "ModeMusic"
        }
    }
}
