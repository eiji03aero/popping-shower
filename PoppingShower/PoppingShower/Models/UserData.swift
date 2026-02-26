import Foundation

/// ユーザーデータのモデル
/// 進捗状況、スター獲得状況、設定情報を管理
struct UserData: Codable {
    // TODO: ステージ進捗（どこまでクリアしたか）
    // TODO: 各ステージのスター数
    // TODO: 音量設定
    // TODO: 難易度設定（オプション）
    // TODO: 写真データ（パスまたはData）

    // デフォルト値を提供
    static let `default` = UserData()

    private init() {
        // TODO: デフォルト値の初期化
    }
}
