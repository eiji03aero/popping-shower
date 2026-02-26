import Foundation
import CoreGraphics

/// バブル生成ロジック
/// ランダム位置・色でバブルを生成し、重複チェックを行う
final class BubbleGenerator {

    /// ステージに応じたバブルを生成する
    /// - Parameters:
    ///   - stage: ステージ定義（色分布・総数を含む）
    ///   - bounds: 配置可能な領域（通常はゲームエリアのサイズ）
    /// - Returns: 生成されたバブル配列
    func generateBubbles(for stage: Stage, in bounds: CGRect) -> [Bubble] {
        let distribution = stage.colorDistribution
        var colorQueue: [BubbleColor] = []
        for (color, count) in distribution {
            colorQueue.append(contentsOf: Array(repeating: color, count: count))
        }
        colorQueue.shuffle()

        let padding = GameConstants.bubbleEdgePadding
        let minSpacing = GameConstants.bubbleMinSpacing
        let baseSize = GameConstants.bubbleSize
        let variance = GameConstants.bubbleSizeVariance

        let usableRect = bounds.insetBy(dx: padding, dy: padding)
        var positions: [CGPoint] = []
        let maxAttempts = 500

        for _ in 0..<stage.totalBubbles {
            var found = false
            for _ in 0..<maxAttempts {
                let x = CGFloat.random(in: usableRect.minX...usableRect.maxX)
                let y = CGFloat.random(in: usableRect.minY...usableRect.maxY)
                let candidate = CGPoint(x: x, y: y)

                let size = baseSize + CGFloat.random(in: -variance...variance)
                if !overlaps(candidate, size: size, with: positions, minSpacing: minSpacing) {
                    positions.append(candidate)
                    found = true
                    break
                }
            }
            if !found {
                // フォールバック: 重複を許容して配置
                let x = CGFloat.random(in: usableRect.minX...usableRect.maxX)
                let y = CGFloat.random(in: usableRect.minY...usableRect.maxY)
                positions.append(CGPoint(x: x, y: y))
            }
        }

        var bubbles: [Bubble] = []
        for (i, color) in colorQueue.enumerated() {
            guard i < positions.count else { break }
            let pos = positions[i]
            let size = baseSize + CGFloat.random(in: -variance...variance)
            let bubble = Bubble(
                color: color,
                position: pos,
                size: size,
                state: .visible,
                scale: 0,
                opacity: 0
            )
            bubbles.append(bubble)
        }
        return bubbles
    }

    /// 既存位置との重複をチェック（既存は baseSize で近似）
    private func overlaps(
        _ point: CGPoint,
        size: CGFloat,
        with existing: [CGPoint],
        minSpacing: CGFloat
    ) -> Bool {
        let myRadius = size / 2 + minSpacing / 2
        let existingRadius = GameConstants.bubbleSize / 2 + minSpacing / 2
        for existingPoint in existing {
            let dx = point.x - existingPoint.x
            let dy = point.y - existingPoint.y
            let distSq = dx * dx + dy * dy
            let minDistSq = (myRadius + existingRadius) * (myRadius + existingRadius)
            if distSq < minDistSq {
                return true
            }
        }
        return false
    }
}
