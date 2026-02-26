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

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $navigationPath) {
                ModeSelectView()
                    .navigationDestination(for: AppRoute.self) { route in
                        switch route {
                        case .colorNumberMode:
                            ColorNumberModeView()
                        case .patternMode:
                            PatternModeView()
                        case .musicMode:
                            MusicModeView()
                        case .result:
                            ResultView()
                        }
                    }
            }
        }
    }
}
