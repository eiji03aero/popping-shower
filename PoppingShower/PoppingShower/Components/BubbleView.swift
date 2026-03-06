import SwiftUI

/// バブルビューコンポーネント
/// グラデーション円・出現/破裂アニメーション・タップ検知を担当
struct BubbleView: View {
    let bubble: Bubble
    let onTap: () -> Void
    var label: String? = nil

    @State private var appeared = false

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            bubble.color.color.opacity(1.0),
                            bubble.color.color.opacity(0.85)
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: bubble.size / 2
                    )
                )
                .frame(width: bubble.size, height: bubble.size)

            if let label = label {
                Text(label)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .scaleEffect(displayScale)
        .opacity(displayOpacity)
        .position(bubble.position)
        .onTapGesture {
            if bubble.state == .visible {
                onTap()
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: GameConstants.bubbleAppearDuration)) {
                appeared = true
            }
        }
    }

    private var displayScale: CGFloat {
        switch bubble.state {
        case .visible:
            return appeared ? 1 : 0
        case .popping, .hidden:
            return 0
        }
    }

    private var displayOpacity: Double {
        switch bubble.state {
        case .visible:
            return appeared ? 1 : 0
        case .popping, .hidden:
            return 0
        }
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.2)
        BubbleView(
            bubble: Bubble(
                color: .red,
                position: CGPoint(x: 150, y: 150),
                size: 80,
                state: .visible,
                scale: 1,
                opacity: 1
            ),
            onTap: {}
        )
    }
    .frame(width: 300, height: 300)
}
