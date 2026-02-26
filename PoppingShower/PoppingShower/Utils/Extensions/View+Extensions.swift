import SwiftUI

/// Viewの拡張
/// よく使うViewモディファイアをまとめる
extension View {
    // TODO: カスタムフォントの適用
    // TODO: 影の追加（統一スタイル）
    // TODO: グラデーション背景の適用
    // TODO: タップアニメーションの追加

    /// 例: カスタムシャドウ
    func customShadow() -> some View {
        self.shadow(color: .black.opacity(0.2), radius: 5, x: 0, y: 2)
    }
}
