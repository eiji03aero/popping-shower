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
    var body: some Scene {
        WindowGroup {
            ModeSelectView()
        }
    }
}
