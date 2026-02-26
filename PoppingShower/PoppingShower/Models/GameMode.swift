import Foundation

/// ゲームモードの列挙型
enum GameMode: String, Codable {
    case colorNumber = "ColorNumber"  // 色と数モード
    case pattern = "Pattern"          // パターン認識モード
    case music = "Music"              // 音階バブルモード

    // TODO: モード名の取得
    // TODO: モード説明の取得
    // TODO: モードアイコンの取得
}
