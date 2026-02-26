import SwiftUI

/// バブルビューコンポーネント
/// 色付きバブルの表示、アニメーション、タップ検知を担当
struct BubbleView: View {
    var body: some View {
        Circle()
            .fill(Color.blue)
        // TODO: バブルの描画（グラデーション、影、ハイライト）
        // TODO: 出現アニメーション（フェードイン、拡大）
        // TODO: 破裂アニメーション（縮小、消失）
        // TODO: タップ検知処理
    }
}

#Preview {
    BubbleView()
        .frame(width: 100, height: 100)
}
