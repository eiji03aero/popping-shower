import Foundation

/// ログ出力ヘルパー
/// デバッグ用のログ出力を統一管理
class Logger {
    // TODO: ログレベルの定義（debug, info, warning, error）
    // TODO: ログ出力機能
    // TODO: リリースビルドではログを無効化

    static func debug(_ message: String) {
        #if DEBUG
        print("[DEBUG] \(message)")
        #endif
    }

    static func info(_ message: String) {
        #if DEBUG
        print("[INFO] \(message)")
        #endif
    }

    static func error(_ message: String) {
        print("[ERROR] \(message)")
    }
}
