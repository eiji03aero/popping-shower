//
//  PoppingShowerApp.swift
//  PoppingShower
//
//  Created by Eiji Osakabe on 2026/02/26.
//

import SwiftUI

/// Popping Showerアプリのエントリーポイント
@main
struct PoppingShowerApp: App {
    @State private var navigationPath = NavigationPath()
    @State private var showSplash = true
    @State private var splashOpacity: Double = 0

    var body: some Scene {
        WindowGroup {
            ZStack {
                NavigationStack(path: $navigationPath) {
                    ModeSelectView()
                        .navigationDestination(for: AppRoute.self) { route in
                            switch route {
                            case .colorNumberMode:
                                ColorNumberModeView()
                            case .patternMode:
                                PatternModeView()
                            case .musicMode:
                                MusicSelectView()
                            case .result(let stage, let score, let stars):
                                ResultView(stage: stage, score: score, stars: stars)
                            }
                        }
                }

                if showSplash {
                    SplashView()
                        .opacity(splashOpacity)
                        .ignoresSafeArea()
                        .zIndex(1)
                }
            }
            .onAppear {
                // フェードイン
                withAnimation(.easeIn(duration: 0.4)) {
                    splashOpacity = 1
                }
                // 1800ms後にフェードアウト開始
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                    withAnimation(.easeOut(duration: 0.4)) {
                        splashOpacity = 0
                    }
                }
                // 2200ms後にビュー階層から除去
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                    showSplash = false
                }
            }
        }
    }
}
