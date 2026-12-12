//  RECO — RECOApp.swift
//  © 2026 RECO STUDIO · https://x-reco.xyz
//  แอป RECO Boost (iOS) — ห่อหน้า x-reco.xyz/boost ด้วย WKWebView แบบเนทีฟ

import SwiftUI

@main
struct RECOApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

enum RECOConfig {
    /// หน้าแอปบนเว็บ (แก้ตรงนี้ถ้าย้ายโดเมน)
    static let startURL = URL(string: "https://x-reco.xyz/boost")!
    /// โดเมนที่ให้เปิดในแอป ที่เหลือเปิดด้วย Safari/แอปภายนอก
    static let allowedHosts: Set<String> = ["x-reco.xyz", "www.x-reco.xyz"]
    static let userAgentSuffix = "RECOApp/1.0 (iOS)"
    static let bg = Color(red: 8/255, green: 7/255, blue: 15/255)
}
