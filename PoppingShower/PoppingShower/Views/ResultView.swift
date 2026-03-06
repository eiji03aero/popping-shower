import SwiftUI

/// クリア画面
/// スコア、スター数、写真を表示するビュー
struct ResultView: View {
    @StateObject private var viewModel: ResultViewModel
    @Environment(\.dismiss) private var dismiss

    let onPlayAgain: () -> Void
    let onNextStage: (Stage) -> Void

    init(stage: Stage, score: Int, stars: Int,
         onPlayAgain: @escaping () -> Void = {},
         onNextStage: @escaping (Stage) -> Void = { _ in }) {
        _viewModel = StateObject(wrappedValue: ResultViewModel(
            stage: stage,
            score: score,
            stars: stars
        ))
        self.onPlayAgain = onPlayAgain
        self.onNextStage = onNextStage
    }

    var body: some View {
        ZStack {
            // 背景色
            AppColors.backgroundBase
                .ignoresSafeArea()

            // SparkleEffectView（スター数2以上の場合に表示）
            if viewModel.finalStars >= 2 {
                SparkleEffectView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .ignoresSafeArea()
            }

            VStack(spacing: 24) {
                Spacer()

                // 1. "クリア！" タイトル
                Text("クリア！")
                    .font(AppFonts.title())
                    .foregroundStyle(AppColors.textPrimary)

                // 2. スターエリア（3つ）
                HStack(spacing: 16) {
                    ForEach(1...3, id: \.self) { index in
                        starView(index: index)
                    }
                }

                // 3. スコア表示
                Text("スコア: \(viewModel.score)")
                    .font(AppFonts.body())
                    .foregroundStyle(AppColors.textSecondary)

                // 4. 写真エリア（showPhoto が true になったら表示）
                if viewModel.showPhoto {
                    photoAreaView
                        .transition(.opacity.combined(with: .scale(scale: 0.8)))
                }

                // 5. 褒めメッセージ（showMessage が true になったら表示）
                if viewModel.showMessage {
                    Text(praiseMessage)
                        .font(AppFonts.heading())
                        .foregroundStyle(AppColors.textPrimary)
                        .transition(.opacity)
                }

                Spacer()

                // 6. ボタンエリア（showButtons が true になったら表示）
                if viewModel.showButtons {
                    buttonAreaView
                        .transition(.opacity)
                }
            }
            .padding()
        }
        .navigationBarHidden(true)
        .onAppear { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
    }

    // MARK: - Private Views

    private func starView(index: Int) -> some View {
        Image(systemName: index <= viewModel.displayedStars ? "star.fill" : "star")
            .foregroundStyle(index <= viewModel.displayedStars ? Color.yellow : Color.gray.opacity(0.3))
            .font(.system(size: 48))
            .scaleEffect(index <= viewModel.displayedStars ? 1.0 : 0.8)
            .animation(.interpolatingSpring(stiffness: 300, damping: 15), value: viewModel.displayedStars)
    }

    private var photoAreaView: some View {
        Group {
            if let photo = viewModel.displayPhoto {
                Image(uiImage: photo)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(AppColors.accentPrimary)
            }
        }
        .frame(width: 200, height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(frameColor, lineWidth: frameLineWidth)
        )
    }

    private var frameColor: Color {
        switch viewModel.finalStars {
        case 3: return Color(hex: "#FFC700")  // ゴールド
        case 2: return Color(hex: "#C0C0C0")  // シルバー
        default: return AppColors.accentSuccess  // 緑
        }
    }

    private var frameLineWidth: CGFloat {
        viewModel.finalStars == 3 ? 4 : 2
    }

    private var praiseMessage: String {
        switch viewModel.finalStars {
        case 3: return "かんぺき！すごいね！"
        case 2: return "よくできたね！"
        default: return "がんばったね！"
        }
    }

    private var buttonAreaView: some View {
        VStack(spacing: 12) {
            // 「もう一度」ボタン
            Button {
                onPlayAgain()
                dismiss()
            } label: {
                Text("もう一度")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .font(.system(size: 20, weight: .bold))
            }

            // 「次のステージへ」ボタン（nextStage がある場合のみ表示）
            if let nextStage = viewModel.nextStage {
                Button {
                    onNextStage(nextStage)
                    dismiss()
                } label: {
                    Text("次のステージへ")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(hex: "#33B352"))
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .font(.system(size: 20, weight: .bold))
                }
            }

            // 「もどる」ボタン
            Button {
                dismiss()
            } label: {
                Text("もどる")
                    .foregroundStyle(Color.gray)
                    .font(.system(size: 16))
            }
        }
        .padding(.horizontal, 32)
        .padding(.bottom, 32)
    }
}

#Preview {
    ResultView(
        stage: Stage.colorNumberLevel1Stages[0],
        score: 1500,
        stars: 3
    )
}
