import SwiftUI

/// 音楽モードのサブモード選択画面
/// 「自由にあそぶ（フリープレイ）」と「メロディチャレンジ」を選択する
struct MusicSelectView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // ヘッダー
            headerView

            Spacer()

            // タイトル
            Text("おんがくモードを えらんでね！")
                .font(.title2)
                .bold()
                .foregroundStyle(AppColors.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
                .padding(.bottom, 40)

            // サブモード選択ボタン
            VStack(spacing: 24) {
                // 自由にあそぶボタン
                NavigationLink(destination: MusicModeView()) {
                    modeButton(
                        emoji: "🎵",
                        title: "じゆうにあそぶ",
                        description: "すきなおとをならしてあそぼう！",
                        backgroundColor: Color.purple.opacity(0.2),
                        borderColor: Color.purple.opacity(0.5)
                    )
                }

                // メロディチャレンジボタン
                NavigationLink(destination: MelodyChallengeView(stage: Stage.musicLevel1Stages[0])) {
                    modeButton(
                        emoji: "🌟",
                        title: "メロディチャレンジ",
                        description: "おてほんのメロディをまねしよう！",
                        backgroundColor: Color.orange.opacity(0.2),
                        borderColor: Color.orange.opacity(0.5)
                    )
                }
            }
            .padding(.horizontal, 32)

            Spacer()
        }
        .background(AppColors.backgroundBase)
        .navigationTitle("おんがくモード")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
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
            Text("おんがくモード")
                .font(.title2)
                .bold()
                .foregroundStyle(AppColors.textPrimary)
            Spacer()
            // レイアウト均等化のためのダミー
            Image(systemName: "chevron.left")
                .font(.title2)
                .opacity(0)
        }
        .padding()
        .background(AppColors.backgroundBase)
    }

    private func modeButton(
        emoji: String,
        title: String,
        description: String,
        backgroundColor: Color,
        borderColor: Color
    ) -> some View {
        VStack(spacing: 12) {
            Text(emoji)
                .font(.system(size: 56))

            Text(title)
                .font(.title2)
                .bold()
                .foregroundStyle(AppColors.textPrimary)

            Text(description)
                .font(.subheadline)
                .foregroundStyle(AppColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 16)
        .background(backgroundColor)
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(borderColor, lineWidth: 2)
        )
    }
}

#Preview {
    NavigationStack {
        MusicSelectView()
    }
}
