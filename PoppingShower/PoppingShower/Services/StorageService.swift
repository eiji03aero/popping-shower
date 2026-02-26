import Foundation

/// ローカルストレージサービス
/// UserDefaultsを使って進捗、スター、設定情報を保存・読み込み
class StorageService {
    // TODO: UserDefaultsのキー定義
    // TODO: ステージ進捗の保存・読み込み
    // TODO: スター獲得状況の保存・読み込み
    // TODO: 設定情報の保存・読み込み
    // TODO: データリセット機能

    func saveUserData(_ userData: UserData) {
        // TODO: 実装
    }

    func loadUserData() -> UserData {
        // TODO: 実装
        return UserData.default
    }

    func resetAllData() {
        // TODO: 実装
    }
}
