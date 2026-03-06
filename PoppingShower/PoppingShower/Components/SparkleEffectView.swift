import SwiftUI

/// キラキラエフェクト（MVP版）
/// クリア画面で使用する簡易キラキラパーティクル
/// 07_effect_spec SparkleEffect の基本仕様に準拠
struct SparkleEffectView: View {
    private let particleCount = 18
    private let sparkleColors: [Color] = [
        Color(hex: "#FFC700"),  // ゴールド
        Color(hex: "#FFE66D"),  // 明るい黄
        .white
    ]

    @State private var particles: [SparkleParticle] = []
    @State private var isVisible = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    Image(systemName: "sparkles")
                        .font(.system(size: particle.size))
                        .foregroundStyle(particle.color)
                        .opacity(isVisible ? particle.opacity : 0)
                        .scaleEffect(isVisible ? 1.0 : 0)
                        .rotationEffect(.degrees(particle.rotation))
                        .position(particle.position)
                }
            }
            .onAppear {
                particles = (0..<particleCount).map { _ in
                    SparkleParticle(
                        position: CGPoint(
                            x: CGFloat.random(in: 40..<max(80, geo.size.width - 40)),
                            y: CGFloat.random(in: 80..<max(120, geo.size.height - 80))
                        ),
                        size: CGFloat.random(in: 6...14),
                        color: sparkleColors.randomElement() ?? sparkleColors[0],
                        opacity: Double.random(in: 0.6...1.0),
                        rotation: Double.random(in: 0...360)
                    )
                }
                AudioService.shared.playSound(named: SoundFiles.sparkle)
                withAnimation(.easeOut(duration: 0.25)) {
                    isVisible = true
                }
            }
        }
        .allowsHitTesting(false)
    }
}

private struct SparkleParticle: Identifiable {
    let id = UUID()
    let position: CGPoint
    let size: CGFloat
    let color: Color
    let opacity: Double
    let rotation: Double
}

#Preview {
    SparkleEffectView()
        .frame(width: 300, height: 200)
        .background(Color.gray.opacity(0.3))
}
