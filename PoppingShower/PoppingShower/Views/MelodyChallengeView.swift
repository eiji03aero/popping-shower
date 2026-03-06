import SwiftUI

/// メロディチャレンジモード画面
/// お手本メロディを聴いて、同じ順番で7音階バブルをタップするゲーム画面
struct MelodyChallengeView: View {
    @StateObject private var viewModel: MelodyChallengeViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showResult = false

    init(stage: Stage = Stage.musicLevel1Stages[0]) {
        _viewModel = StateObject(wrappedValue: MelodyChallengeViewModel(stage: stage))
    }

    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            headerView

            // お題エリア（進捗ドット + ステップ表示）
            themeView

            // フィードバックメッセージ
            if let message = viewModel.feedbackMessage {
                Text(message)
                    .font(.title2)
                    .foregroundStyle(AppColors.accentSuccess)
                    .padding(.vertical, 8)
                    .transition(.opacity)
            } else {
                // フィードバックがない時も高さを確保してレイアウト崩れを防ぐ
                Text(" ")
                    .font(.title2)
                    .padding(.vertical, 8)
            }

            // バブルゲームエリア（7音階固定配置）
            GeometryReader { geo in
                ZStack {
                    ForEach(viewModel.bubbles) { bubble in
                        if bubble.state != .hidden {
                            BubbleView(
                                bubble: bubble,
                                onTap: { viewModel.handleTap(bubble: bubble) },
                                label: viewModel.noteLabel(for: bubble)
                            )
                            .id("\(bubble.id)-\(bubble.state)")
                            // お手本再生中は半透明で視覚的フィードバック
                            .opacity(viewModel.isPlayingMelody ? 0.5 : 1.0)
                            .animation(.easeInOut(duration: 0.3), value: viewModel.isPlayingMelody)
                        }
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
                .contentShape(Rectangle())
                .onAppear {
                    if viewModel.bubbles.isEmpty {
                        viewModel.startGame(bounds: CGRect(origin: .zero, size: geo.size))
                    }
                }
            }
            .background(AppColors.backgroundSub)

            Spacer(minLength: 0)
        }
        .background(AppColors.backgroundBase)
        .navigationTitle("メロディチャレンジ")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showResult) {
            ResultView(
                stage: viewModel.stage,
                score: viewModel.score,
                stars: viewModel.finalStars,
                onPlayAgain: {
                    // TODO: ゲームリセット（MelodyChallengeViewModelにresetGame追加後に対応）
                },
                onNextStage: { nextStage in
                    showResult = false
                    // TODO: 次ステージ遷移（loadStage追加後に対応）
                }
            )
        }
        .onChange(of: viewModel.gameState) { _, newState in
            if newState == .completed {
                // SparkleEffect を少し見せてから ResultView に遷移
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    showResult = true
                }
            }
        }
        .overlay {
            if viewModel.gameState == .completed && !showResult {
                sparkleOnlyOverlay
            }
        }
    }

    // MARK: - Private Views

    private var headerView: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundStyle(AppColors.accentPrimary)
            }

            Spacer()

            Text("スコア: \(viewModel.score)")
                .font(.headline)
                .foregroundStyle(AppColors.textPrimary)

            Spacer()

            // 「もう一度聞く」ボタン
            Button {
                viewModel.replayMelody()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "speaker.wave.2.fill")
                    Text("もういちど")
                        .font(.caption)
                }
                .font(.title3)
                .foregroundStyle(AppColors.accentPrimary)
                .opacity(viewModel.isPlayingMelody ? 0.4 : 1.0)
            }
            .disabled(viewModel.isPlayingMelody)
        }
        .padding()
        .background(AppColors.backgroundBase)
    }

    private var themeView: some View {
        VStack(spacing: 12) {
            // 説明テキスト
            Text("おてほんをきいて、おなじじゅんばんでさわってね！")
                .font(.subheadline)
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            // 進捗ドット表示
            HStack(spacing: 8) {
                ForEach(0..<viewModel.totalSteps, id: \.self) { index in
                    let isDone = index < viewModel.currentStepIndex
                    let isCurrent = index == viewModel.currentStepIndex

                    Circle()
                        .fill(isDone ? AppColors.accentSuccess : (isCurrent ? AppColors.accentPrimary : Color.gray.opacity(0.3)))
                        .frame(width: isCurrent ? 16 : 12, height: isCurrent ? 16 : 12)
                        .overlay(
                            isDone ?
                            Image(systemName: "checkmark")
                                .foregroundStyle(.white)
                                .font(.system(size: 7, weight: .bold))
                            : nil
                        )
                        .scaleEffect(isCurrent ? 1.1 : 1.0)
                        .animation(.easeInOut(duration: 0.2), value: viewModel.currentStepIndex)
                }
            }

            // ステップテキスト表示（例: 3 / 7）
            Text("\(viewModel.currentStepIndex) / \(viewModel.totalSteps)")
                .font(.headline)
                .foregroundStyle(AppColors.accentPrimary)
        }
        .padding()
    }

    /// クリア直後に1秒間だけ表示するSparkleエフェクト
    private var sparkleOnlyOverlay: some View {
        SparkleEffectView()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()
            .allowsHitTesting(false)
    }
}

#Preview {
    NavigationStack {
        MelodyChallengeView()
    }
}
