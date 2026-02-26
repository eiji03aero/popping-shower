import Foundation
import UIKit
import Photos

/// 写真管理サービス
/// PhotosKitを使って写真の選択・保存・読み込みを行う
class PhotoService {
    // TODO: カメラロールからの写真選択
    // TODO: 写真データの保存（FileManager）
    // TODO: 写真データの読み込み
    // TODO: 複数写真の管理
    // TODO: 写真のリサイズ（パフォーマンス対策）

    func selectPhoto(completion: @escaping (UIImage?) -> Void) {
        // TODO: 実装（PHPickerViewController）
    }

    func savePhoto(_ image: UIImage, id: String) {
        // TODO: 実装
    }

    func loadPhoto(id: String) -> UIImage? {
        // TODO: 実装
        return nil
    }
}
