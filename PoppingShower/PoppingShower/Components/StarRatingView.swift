import SwiftUI

/// スター評価表示コンポーネント
/// クリア画面でスター数（1〜3）を表示
struct StarRatingView: View {
    let starCount: Int // 1〜3

    var body: some View {
        HStack {
            ForEach(0..<starCount, id: \.self) { _ in
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
            }
        }
        // TODO: スターのアニメーション
        // TODO: スター数に応じたエフェクト
    }
}

#Preview {
    StarRatingView(starCount: 3)
}
