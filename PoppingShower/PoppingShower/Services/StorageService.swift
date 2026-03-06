import Foundation

/// ローカルストレージサービス
/// UserDefaultsを使って進捗、スター、設定情報を保存・読み込み
class StorageService {
    // MARK: - UserDefaults Keys

    private enum Keys {
        static let userSettings = "user_settings"
    }

    // MARK: - UserData

    /// UserData を JSON エンコードして UserDefaults に保存
    func saveUserData(_ userData: UserData) {
        let encoder = JSONEncoder()
        do {
            let data = try encoder.encode(userData)
            UserDefaults.standard.set(data, forKey: Keys.userSettings)
        } catch {
            // エンコード失敗時は何もしない（既存データを保持）
            assertionFailure("UserData encode failed: \(error)")
        }
    }

    /// UserDefaults から読み込み、失敗時は UserData.default を返す
    func loadUserData() -> UserData {
        guard let data = UserDefaults.standard.data(forKey: Keys.userSettings) else {
            return UserData.default
        }
        let decoder = JSONDecoder()
        do {
            return try decoder.decode(UserData.self, from: data)
        } catch {
            assertionFailure("UserData decode failed: \(error)")
            return UserData.default
        }
    }

    // MARK: - Stage Progress

    /// ステージ結果を保存（upsert方式、スター・スコアはベストを保持）
    func saveStageResult(_ result: StageResult, for mode: GameMode) {
        var userData = loadUserData()
        switch mode {
        case .colorNumber:
            // upsert: stageId が一致するものを更新、なければ追加
            if let index = userData.colorNumberProgress.stages.firstIndex(where: { $0.stageId == result.stageId }) {
                // スター数はベストを保持
                var updated = result
                updated.stars = max(userData.colorNumberProgress.stages[index].stars, result.stars)
                updated.score = max(userData.colorNumberProgress.stages[index].score, result.score)
                updated.playCount = userData.colorNumberProgress.stages[index].playCount + 1
                userData.colorNumberProgress.stages[index] = updated
            } else {
                var newResult = result
                newResult.playCount = 1
                userData.colorNumberProgress.stages.append(newResult)
            }
            // ハイスコア更新
            userData.colorNumberProgress.highScore = max(userData.colorNumberProgress.highScore, result.score)
        case .pattern:
            // upsert: stageId が一致するものを更新、なければ追加
            if let index = userData.patternProgress.stages.firstIndex(where: { $0.stageId == result.stageId }) {
                // スター数はベストを保持
                var updated = result
                updated.stars = max(userData.patternProgress.stages[index].stars, result.stars)
                updated.score = max(userData.patternProgress.stages[index].score, result.score)
                updated.playCount = userData.patternProgress.stages[index].playCount + 1
                userData.patternProgress.stages[index] = updated
            } else {
                var newResult = result
                newResult.playCount = 1
                userData.patternProgress.stages.append(newResult)
            }
            // ハイスコア更新
            userData.patternProgress.highScore = max(userData.patternProgress.highScore, result.score)
        default:
            break
        }
        saveUserData(userData)
    }

    /// ステージ結果を読み込む
    func loadStageResult(stageId: String, for mode: GameMode) -> StageResult? {
        let userData = loadUserData()
        switch mode {
        case .colorNumber:
            return userData.colorNumberProgress.stages.first(where: { $0.stageId == stageId })
        case .pattern:
            return userData.patternProgress.stages.first(where: { $0.stageId == stageId })
        default:
            return nil
        }
    }

    /// 全データをリセット
    func resetAllData() {
        saveUserData(UserData.default)
    }
}
