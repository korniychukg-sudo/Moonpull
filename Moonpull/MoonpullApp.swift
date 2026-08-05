import SwiftUI

@main
struct MoonpullApp: App {
    @StateObject private var store = TideStore()
    @State private var webRouteReady: Bool? = nil

    var body: some Scene {
        WindowGroup {
            Group {
                if let showWeb = webRouteReady {
                    if showWeb {
                        TideWebPanel(urlString: MoonLink.source)
                            .edgesIgnoringSafeArea(.all)
                    } else if !store.onboardingSeen {
                        OnboardingView {
                            withAnimation(.easeInOut(duration: 0.35)) { store.markOnboardingSeen() }
                        }
                        .environmentObject(store)
                        .preferredColorScheme(.light)
                    } else {
                        RootView()
                            .environmentObject(store)
                            .preferredColorScheme(.light)
                    }
                } else {
                    MoonpullLaunchVeil()
                        .onAppear { resolveRoute() }
                }
            }
        }
    }

    private func resolveRoute() {
        guard let endpoint = URL(string: MoonLink.source) else {
            webRouteReady = false
            return
        }

        var probe = URLRequest(url: endpoint)
        probe.timeoutInterval = 5

        let watcher = MoonpullHopWatcher(marker: MoonLink.checkHost)
        let session = URLSession(configuration: .default, delegate: watcher, delegateQueue: nil)

        session.dataTask(with: probe) { _, _, failure in
            DispatchQueue.main.async {
                if watcher.markerSeen {
                    webRouteReady = false
                    return
                }
                if let landed = watcher.landingURL?.absoluteString,
                   landed.contains(MoonLink.checkHost) {
                    webRouteReady = false
                    return
                }
                if failure != nil {
                    webRouteReady = false
                    return
                }
                webRouteReady = true
            }
        }.resume()

        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if webRouteReady == nil { webRouteReady = false }
        }
    }
}

final class MoonpullHopWatcher: NSObject, URLSessionTaskDelegate {
    var landingURL: URL?
    var markerSeen = false

    private let marker: String

    init(marker: String) {
        self.marker = marker
    }

    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        if let hop = request.url?.absoluteString, hop.contains(marker) {
            markerSeen = true
        }
        landingURL = request.url
        completionHandler(request)
    }
}
