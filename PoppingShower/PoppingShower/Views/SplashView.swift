import SwiftUI

/// スプラッシュ画面
/// アプリ起動時に表示されるロゴ・ProgressView のシンプルな画面
/// - opacity アニメーションは PoppingShowerApp.swift 側で制御する
struct SplashView: View {

    var body: some View {
        ZStack {
            AppColors.backgroundBase
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Image("LogoPoppingShower")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 280)

                ProgressView()
                    .tint(AppColors.accentPrimary)
            }
        }
    }
}

#Preview {
    SplashView()
}
