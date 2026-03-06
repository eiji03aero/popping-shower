import Foundation
import UIKit

/// 写真管理サービス
/// ドキュメントディレクトリへの保存・読み込みを行う
/// 設計: docs/designs/02_data_design.md 準拠（リサイズ 1024x1024、JPEG 80%）
class PhotoService {
    // MARK: - Constants

    private static let maxDimension: CGFloat = 1024
    private static let jpegCompressionQuality: CGFloat = 0.8
    private static let fileNamePrefix = "parent_photo_"
    private static let fileExtension = "jpg"

    // MARK: - File Path

    /// 指定IDのファイル名を返す（parent_photo_{id}.jpg）
    private func fileName(for id: String) -> String {
        "\(Self.fileNamePrefix)\(id).\(Self.fileExtension)"
    }

    /// ドキュメントディレクトリ内の写真ファイルURLを返す
    private func fileURL(for id: String) -> URL? {
        guard let documentsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        return documentsURL.appendingPathComponent(fileName(for: id))
    }

    // MARK: - Resize

    /// 画像を最大 1024x1024 にリサイズする（アスペクト比維持）
    private func resizeImage(_ image: UIImage, maxDimension: CGFloat = maxDimension) -> UIImage {
        let size = image.size
        guard size.width > maxDimension || size.height > maxDimension else {
            return image
        }

        let ratio = min(maxDimension / size.width, maxDimension / size.height)
        let newSize = CGSize(width: size.width * ratio, height: size.height * ratio)

        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    // MARK: - Save / Load

    /// UIImage をリサイズ・圧縮してドキュメントディレクトリに保存
    /// - Parameters:
    ///   - image: 保存する画像
    ///   - id: 一意なID（ファイル名は parent_photo_{id}.jpg）
    /// - Returns: 保存に成功した場合 true
    @discardableResult
    func savePhoto(_ image: UIImage, id: String) -> Bool {
        let resized = resizeImage(image)
        guard let jpegData = resized.jpegData(compressionQuality: Self.jpegCompressionQuality) else {
            #if DEBUG
            print("[PhotoService] JPEG エンコード失敗: id=\(id)")
            #endif
            return false
        }

        guard let url = fileURL(for: id) else {
            #if DEBUG
            print("[PhotoService] ドキュメントディレクトリ取得失敗")
            #endif
            return false
        }

        do {
            try jpegData.write(to: url)
            return true
        } catch {
            #if DEBUG
            print("[PhotoService] 保存失敗: \(error)")
            #endif
            return false
        }
    }

    /// 保存済み画像を読み込んで UIImage を返す
    /// - Parameter id: 写真のID
    /// - Returns: 読み込んだ画像。存在しない・読み込み失敗時は nil
    func loadPhoto(id: String) -> UIImage? {
        guard let url = fileURL(for: id) else { return nil }
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }

        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    /// 指定IDの写真ファイルが存在するか
    func photoExists(id: String) -> Bool {
        guard let url = fileURL(for: id) else { return false }
        return FileManager.default.fileExists(atPath: url.path)
    }

    /// 指定IDの写真を削除する
    /// - Returns: 削除に成功した場合 true
    @discardableResult
    func deletePhoto(id: String) -> Bool {
        guard let url = fileURL(for: id) else { return false }
        guard FileManager.default.fileExists(atPath: url.path) else { return true }

        do {
            try FileManager.default.removeItem(at: url)
            return true
        } catch {
            #if DEBUG
            print("[PhotoService] 削除失敗: \(error)")
            #endif
            return false
        }
    }
}
