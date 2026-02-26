import Foundation
import SwiftUI

// MARK: - BubbleColor

/// バブルの色（AppColors.bubble* と対応）
enum BubbleColor: String, CaseIterable, Codable {
    case red
    case blue
    case yellow
    case green
    case cyan
    case purple
    case pink
    case orange

    /// SwiftUI Color への変換
    var color: Color {
        switch self {
        case .red: return AppColors.bubbleRed
        case .blue: return AppColors.bubbleBlue
        case .yellow: return AppColors.bubbleYellow
        case .green: return AppColors.bubbleGreen
        case .cyan: return AppColors.bubbleCyan
        case .purple: return AppColors.bubblePurple
        case .pink: return AppColors.bubblePink
        case .orange: return AppColors.bubbleOrange
        }
    }

    /// 幼児向け表示名（ひらがな）
    var displayName: String {
        switch self {
        case .red: return "あか"
        case .blue: return "あお"
        case .yellow: return "きいろ"
        case .green: return "みどり"
        case .cyan: return "みずいろ"
        case .purple: return "むらさき"
        case .pink: return "ピンク"
        case .orange: return "オレンジ"
        }
    }
}

// MARK: - BubbleState

/// バブルの表示状態
enum BubbleState: Equatable {
    case visible   // 表示中
    case popping   // 破裂アニメーション中
    case hidden    // 非表示（削除済み）
}

// MARK: - Bubble

/// バブルのデータモデル
struct Bubble: Identifiable {
    let id: UUID
    let color: BubbleColor
    var position: CGPoint
    let size: CGFloat
    var state: BubbleState
    var scale: CGFloat
    var opacity: Double

    init(
        id: UUID = UUID(),
        color: BubbleColor,
        position: CGPoint,
        size: CGFloat,
        state: BubbleState = .visible,
        scale: CGFloat = 1.0,
        opacity: Double = 1.0
    ) {
        self.id = id
        self.color = color
        self.position = position
        self.size = size
        self.state = state
        self.scale = scale
        self.opacity = opacity
    }
}
