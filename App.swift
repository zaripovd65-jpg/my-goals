import SwiftUI
import WebKit

@main
struct MyGoalsApp: App {
    var body: some Scene {
        WindowGroup { Web().ignoresSafeArea().preferredColorScheme(.dark) }
    }
}

struct Web: UIViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        let saved = UserDefaults.standard.string(forKey: "goals") ?? "{}"
        let quoted = String(data: try! JSONEncoder().encode(saved), encoding: .utf8)!
        config.userContentController.addUserScript(WKUserScript(
            source: "window.saved=\(quoted);", injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController.add(context.coordinator, name: "save")
        let view = WKWebView(frame: .zero, configuration: config)
        view.navigationDelegate = context.coordinator
        view.isOpaque = false
        view.backgroundColor = UIColor(red: 0.07, green: 0.06, blue: 0.10, alpha: 1)
        let url = Bundle.main.url(forResource: "index", withExtension: "html")!
        view.loadFileURL(url, allowingReadAccessTo: url)
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {}

    class Coordinator: NSObject, WKScriptMessageHandler, WKNavigationDelegate {
        func userContentController(_ c: WKUserContentController, didReceive message: WKScriptMessage) {
            if let text = message.body as? String { UserDefaults.standard.set(text, forKey: "goals") }
        }

        func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction,
                     decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if let url = action.request.url, url.scheme == "shortcuts" {
                UIApplication.shared.open(url)
                decisionHandler(.cancel)
            } else {
                decisionHandler(.allow)
            }
        }
    }
}
