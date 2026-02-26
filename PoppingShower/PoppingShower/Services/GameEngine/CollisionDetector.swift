import Foundation
import CoreGraphics

/// タップとバブルの当たり判定
/// 円形の当たり判定でタップされたバブルを特定する
final class CollisionDetector {

    /// タップ位置からヒットしたバブルを返す（手前＝配列の後ろを優先）
    /// - Parameters:
    ///   - point: タップ座標
    ///   - bubbles: 表示中のバブル一覧
    /// - Returns: ヒットしたバブル、なければ nil
    func detectTappedBubble(at point: CGPoint, in bubbles: [Bubble]) -> Bubble? {
        let visible = bubbles.filter { $0.state == .visible }
        for bubble in visible.reversed() {
            if isPointInCircle(point: point, center: bubble.position, radius: bubble.size / 2) {
                return bubble
            }
        }
        return nil
    }

    /// 円形当たり判定
    private func isPointInCircle(point: CGPoint, center: CGPoint, radius: CGFloat) -> Bool {
        let dx = point.x - center.x
        let dy = point.y - center.y
        return dx * dx + dy * dy <= radius * radius
    }
}
