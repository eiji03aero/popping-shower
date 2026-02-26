import SwiftUI

/// カラーパレット定数
/// アプリ全体で使用する色を定義
///
/// 配色方針: ソフトビビッド（パステルより濃く、ビビッドより優しい）
/// - 彩度: 70-85%
/// - 明度: 60-75%
/// - 対象: 幼児（3〜5歳）向け
enum AppColors {

    // MARK: - バブルカラー（ソフトビビッド配色）

    /// 赤 - ソフトな赤、温かみ
    static let bubbleRed = Color(hex: "#FF6B7A")

    /// オレンジ - ソフトなオレンジ、親しみやすい
    static let bubbleOrange = Color(hex: "#FFAB6B")

    /// 黄 - ソフトな黄、明るく優しい
    static let bubbleYellow = Color(hex: "#FFE66B")

    /// 緑 - ソフトな緑、穏やか
    static let bubbleGreen = Color(hex: "#6BD98B")

    /// 水色 - ソフトな水色、爽やか
    static let bubbleCyan = Color(hex: "#6BCDFF")

    /// 青 - ソフトな青、落ち着き
    static let bubbleBlue = Color(hex: "#6B8FFF")

    /// 紫 - ソフトな紫、優しい神秘性
    static let bubblePurple = Color(hex: "#B86BFF")

    /// ピンク - ソフトなピンク、可愛らしい
    static let bubblePink = Color(hex: "#FF6BC2")

    /// バブルカラーの配列（ランダム選択用）
    static let bubbleColors: [Color] = [
        bubbleRed,
        bubbleOrange,
        bubbleYellow,
        bubbleGreen,
        bubbleCyan,
        bubbleBlue,
        bubblePurple,
        bubblePink
    ]

    // MARK: - UI背景色

    /// ベース背景色 - 柔らかいオフホワイト
    static let backgroundBase = Color(hex: "#F5F8FA")

    /// サブ背景色 - 淡い水色
    static let backgroundSub = Color(hex: "#E8F4F8")

    // MARK: - アクセントカラー

    /// プライマリーアクセント - 水色、メインボタン
    static let accentPrimary = Color(hex: "#6BCDFF")

    /// セカンダリーアクセント - 黄色、サブボタン
    static let accentSecondary = Color(hex: "#FFE66B")

    /// 成功カラー - 緑、正解・クリア
    static let accentSuccess = Color(hex: "#6BD98B")

    /// エラーカラー - 赤、不正解・注意
    static let accentError = Color(hex: "#FF6B7A")

    // MARK: - テキストカラー

    /// プライマリーテキスト - 濃いグレー
    static let textPrimary = Color(hex: "#2C3E50")

    /// セカンダリーテキスト - 中間グレー
    static let textSecondary = Color(hex: "#7F8C8D")

    /// テキスト（背景用） - 白
    static let textOnColor = Color.white
}

// MARK: - Color拡張（HEX対応）

extension Color {
    /// HEXカラーコードから色を生成
    /// - Parameter hex: HEXカラーコード（例: "#FF6B7A"）
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
