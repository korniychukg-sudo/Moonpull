import SwiftUI
import WebKit

enum MoonLink {
    static let source = "https://moonpull.org"
    static let checkHost = "termsfeed.com"
}

struct TideWebPanel: UIViewRepresentable {
    let urlString: String

    func makeUIView(context: Context) -> WKWebView {
        let settings = WKWebViewConfiguration()
        settings.allowsInlineMediaPlayback = true
        if #available(iOS 10.0, *) {
            settings.mediaTypesRequiringUserActionForPlayback = []
        }

        let panel = WKWebView(frame: .zero, configuration: settings)
        panel.allowsBackForwardNavigationGestures = true
        panel.scrollView.bounces = true

        if let target = URL(string: urlString) {
            panel.load(URLRequest(url: target))
        }
        return panel
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
