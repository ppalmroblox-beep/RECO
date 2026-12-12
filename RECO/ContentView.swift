//  RECO — ContentView.swift
//  © 2026 RECO STUDIO

import SwiftUI
import WebKit

final class WebState: ObservableObject {
    @Published var loading = true
    @Published var firstLoadDone = false
    @Published var failed = false
    weak var webView: WKWebView?

    func reload() {
        failed = false
        loading = true
        if let w = webView {
            if w.url == nil { w.load(URLRequest(url: RECOConfig.startURL)) } else { w.reload() }
        }
    }
}

struct ContentView: View {
    @StateObject private var state = WebState()

    var body: some View {
        ZStack {
            RECOConfig.bg.ignoresSafeArea()
            RECOWebView(state: state)
                .ignoresSafeArea(.container, edges: .bottom)
                .opacity(state.firstLoadDone ? 1 : 0)

            if !state.firstLoadDone && !state.failed {
                SplashView()
                    .transition(.opacity)
            }
            if state.failed {
                OfflineView { state.reload() }
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.35), value: state.firstLoadDone)
        .animation(.easeInOut(duration: 0.25), value: state.failed)
    }
}

// MARK: - Splash

struct SplashView: View {
    @State private var pulse = false
    var body: some View {
        ZStack {
            RECOConfig.bg.ignoresSafeArea()
            RadialGradient(colors: [Color(red: 0.55, green: 0.36, blue: 0.96).opacity(0.35), .clear],
                           center: .top, startRadius: 10, endRadius: 420)
                .ignoresSafeArea()
            VStack(spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 30, style: .continuous)
                        .fill(LinearGradient(colors: [Color(red: 0.55, green: 0.36, blue: 0.96).opacity(0.45),
                                                      Color(red: 0.43, green: 0.16, blue: 0.85).opacity(0.15)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .overlay(RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .stroke(Color(red: 0.65, green: 0.55, blue: 0.98).opacity(0.35), lineWidth: 1))
                        .frame(width: 96, height: 96)
                        .shadow(color: Color(red: 0.55, green: 0.36, blue: 0.96).opacity(0.6), radius: pulse ? 28 : 14)
                    Image(systemName: "speedometer")
                        .font(.system(size: 40, weight: .semibold))
                        .foregroundColor(Color(red: 0.93, green: 0.91, blue: 1))
                }
                .scaleEffect(pulse ? 1.04 : 1)
                Text("RECO")
                    .font(.system(size: 30, weight: .heavy, design: .rounded))
                    .tracking(6)
                    .foregroundStyle(LinearGradient(colors: [.white, Color(red: 0.77, green: 0.71, blue: 0.99)],
                                                    startPoint: .top, endPoint: .bottom))
                Text("NETWORK BOOSTER")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .tracking(4)
                    .foregroundColor(Color(red: 0.43, green: 0.41, blue: 0.56))
                ProgressView()
                    .tint(Color(red: 0.77, green: 0.71, blue: 0.99))
                    .padding(.top, 10)
            }
        }
        .onAppear { withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { pulse = true } }
    }
}

// MARK: - Offline

struct OfflineView: View {
    var retry: () -> Void
    var body: some View {
        ZStack {
            RECOConfig.bg.ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "wifi.exclamationmark")
                    .font(.system(size: 44, weight: .semibold))
                    .foregroundColor(Color(red: 0.77, green: 0.71, blue: 0.99))
                Text("เชื่อมต่อไม่ได้")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(.white)
                Text("ตรวจสอบอินเทอร์เน็ต แล้วลองใหม่อีกครั้ง")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.66, green: 0.64, blue: 0.78))
                Button(action: retry) {
                    Label("ลองใหม่", systemImage: "arrow.clockwise")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 200, height: 52)
                        .background(LinearGradient(colors: [Color(red: 0.65, green: 0.55, blue: 0.98),
                                                            Color(red: 0.43, green: 0.16, blue: 0.85)],
                                                   startPoint: .topLeading, endPoint: .bottomTrailing))
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .padding(.top, 8)
            }
            .padding(30)
        }
    }
}

// MARK: - WebView

struct RECOWebView: UIViewRepresentable {
    @ObservedObject var state: WebState

    func makeCoordinator() -> Coordinator { Coordinator(state: state) }

    func makeUIView(context: Context) -> WKWebView {
        let cfg = WKWebViewConfiguration()
        cfg.websiteDataStore = .default()
        cfg.allowsInlineMediaPlayback = true
        cfg.preferences.javaScriptCanOpenWindowsAutomatically = true

        // ส่งรหัสเครื่อง (HWID) ให้หน้าเว็บก่อนโหลด
        let hwid = DeviceID.value
        let model = DeviceID.modelName.replacingOccurrences(of: "'", with: "")
        let js = "window.RECO_HWID='\(hwid)';window.RECO_DEVICE='\(model)';window.RECO_APP=true;"
        cfg.userContentController.addUserScript(WKUserScript(source: js, injectionTime: .atDocumentStart, forMainFrameOnly: true))

        let wv = WKWebView(frame: .zero, configuration: cfg)
        wv.isOpaque = false
        wv.backgroundColor = UIColor(red: 8/255, green: 7/255, blue: 15/255, alpha: 1)
        wv.scrollView.backgroundColor = wv.backgroundColor
        wv.scrollView.contentInsetAdjustmentBehavior = .never
        wv.scrollView.bounces = true
        wv.allowsBackForwardNavigationGestures = true
        wv.navigationDelegate = context.coordinator
        wv.uiDelegate = context.coordinator
        wv.customUserAgent = nil
        wv.evaluateJavaScript("navigator.userAgent") { ua, _ in
            if let ua = ua as? String { wv.customUserAgent = ua + " " + RECOConfig.userAgentSuffix }
            wv.load(URLRequest(url: RECOConfig.startURL))
        }

        let refresh = UIRefreshControl()
        refresh.tintColor = UIColor(red: 0.77, green: 0.71, blue: 0.99, alpha: 1)
        refresh.addTarget(context.coordinator, action: #selector(Coordinator.pull(_:)), for: .valueChanged)
        wv.scrollView.refreshControl = refresh

        state.webView = wv
        return wv
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}

    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        let state: WebState
        init(state: WebState) { self.state = state }

        @objc func pull(_ sender: UIRefreshControl) {
            state.webView?.reload()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { sender.endRefreshing() }
        }

        private func openExternal(_ url: URL) {
            UIApplication.shared.open(url, options: [:]) { ok in
                if !ok, url.scheme?.lowercased() == "happ" {
                    // ยังไม่ได้ติดตั้ง Happ → พาไป App Store
                    if let store = URL(string: "https://apps.apple.com/app/id6504287215") {
                        UIApplication.shared.open(store)
                    }
                }
            }
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            guard let url = action.request.url, let scheme = url.scheme?.lowercased() else { return decisionHandler(.allow) }
            if scheme == "about" || scheme == "blob" || scheme == "data" { return decisionHandler(.allow) }
            if scheme != "http" && scheme != "https" {
                openExternal(url); return decisionHandler(.cancel)
            }
            let host = url.host?.lowercased() ?? ""
            if action.targetFrame == nil || !RECOConfig.allowedHosts.contains(host) {
                if action.navigationType == .linkActivated || action.targetFrame == nil {
                    openExternal(url); return decisionHandler(.cancel)
                }
            }
            decisionHandler(.allow)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            state.loading = false
            state.failed = false
            state.firstLoadDone = true
        }

        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) { handle(error) }
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) { handle(error) }

        private func handle(_ error: Error) {
            let ns = error as NSError
            if ns.code == NSURLErrorCancelled { return }
            if ns.domain == "WebKitErrorDomain" && ns.code == 102 { return } // frame load interrupted (deep link)
            state.loading = false
            if !state.firstLoadDone { state.failed = true }
        }

        // window.open / target=_blank
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                     for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if let url = navigationAction.request.url { openExternal(url) }
            return nil
        }

        // alert / confirm / prompt ของหน้าเว็บ
        private func top() -> UIViewController? {
            let scene = UIApplication.shared.connectedScenes.first { $0.activationState == .foregroundActive } as? UIWindowScene
            var vc = scene?.windows.first { $0.isKeyWindow }?.rootViewController
            while let p = vc?.presentedViewController { vc = p }
            return vc
        }

        func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
            let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            a.addAction(UIAlertAction(title: "ตกลง", style: .default) { _ in completionHandler() })
            if let t = top() { t.present(a, animated: true) } else { completionHandler() }
        }

        func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
            let a = UIAlertController(title: nil, message: message, preferredStyle: .alert)
            a.addAction(UIAlertAction(title: "ยกเลิก", style: .cancel) { _ in completionHandler(false) })
            a.addAction(UIAlertAction(title: "ยืนยัน", style: .default) { _ in completionHandler(true) })
            if let t = top() { t.present(a, animated: true) } else { completionHandler(false) }
        }

        func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?,
                     initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
            let a = UIAlertController(title: nil, message: prompt, preferredStyle: .alert)
            a.addTextField { $0.text = defaultText }
            a.addAction(UIAlertAction(title: "ยกเลิก", style: .cancel) { _ in completionHandler(nil) })
            a.addAction(UIAlertAction(title: "ตกลง", style: .default) { _ in completionHandler(a.textFields?.first?.text) })
            if let t = top() { t.present(a, animated: true) } else { completionHandler(nil) }
        }
    }
}
