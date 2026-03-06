import Foundation
import Combine
import UIKit

/// 設定画面のロジックを管理するViewModel
/// 写真管理、音量設定、データリセットを担当
/// 設計: docs/designs/02_data_design.md, 03_screen_design.md 準拠
final class SettingsViewModel: ObservableObject {
    // MARK: - Published

    /// 効果音の音量（0.0〜1.0）
    @Published var soundVolume: Double = 1.0

    /// パパの写真（未設定時は nil）
    @Published var fatherPhoto: UIImage?

    /// ママの写真（未設定時は nil）
    @Published var motherPhoto: UIImage?

    // MARK: - Dependencies

    private let storageService: StorageService
    private let photoService: PhotoService

    // MARK: - Internal

    private var userData: UserData

    // MARK: - Init

    /// 初期化時に StorageService と PhotoService からデータを読み込む
    /// - Parameters:
    ///   - storageService: 永続化サービス（テスト時はモックを注入可能）
    ///   - photoService: 写真管理サービス（テスト時はモックを注入可能）
    init(
        storageService: StorageService = StorageService(),
        photoService: PhotoService = PhotoService()
    ) {
        self.storageService = storageService
        self.photoService = photoService
        self.userData = storageService.loadUserData()

        // 初期値の反映
        soundVolume = userData.soundVolume
        fatherPhoto = Self.loadPhoto(for: .father, from: userData, photoService: photoService)
        motherPhoto = Self.loadPhoto(for: .mother, from: userData, photoService: photoService)
    }

    // MARK: - Volume

    /// 音量を更新し、AudioService と StorageService に反映する
    /// - Parameter value: 0.0〜1.0 の音量
    func updateVolume(_ value: Double) {
        let clamped = max(0, min(1, value))
        soundVolume = clamped
        AudioService.shared.soundEffectVolume = Float(clamped)

        userData.soundVolume = clamped
        storageService.saveUserData(userData)
    }

    // MARK: - Photo

    /// 親の写真を更新し、PhotoService と StorageService に保存する
    /// - Parameters:
    ///   - parentType: パパ or ママ
    ///   - image: 設定する画像（nil の場合は削除扱い、未実装の場合は何もしない）
    func updatePhoto(parentType: ParentType, image: UIImage?) {
        guard let image else {
            // 写真削除は後続タスクで対応
            return
        }

        let id = parentType.rawValue
        guard photoService.savePhoto(image, id: id) else { return }

        let imageFileName = "parent_photo_\(id).jpg"
        let photo = ParentPhoto(id: id, imageFileName: imageFileName, parentType: parentType, createdAt: Date())

        // UserData の parentPhotos を更新（既存を置換 or 追加）
        userData.parentPhotos.removeAll { $0.parentType == parentType }
        userData.parentPhotos.append(photo)
        storageService.saveUserData(userData)

        switch parentType {
        case .father:
            fatherPhoto = image
        case .mother:
            motherPhoto = image
        }
    }

    // MARK: - Private Helpers

    private static func loadPhoto(for parentType: ParentType, from userData: UserData, photoService: PhotoService) -> UIImage? {
        guard let photo = userData.parentPhotos.first(where: { $0.parentType == parentType }) else {
            return nil
        }
        return photoService.loadPhoto(id: photo.id)
    }
}
