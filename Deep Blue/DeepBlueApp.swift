import SwiftUI

@main
struct DeepBlueApp: App {
    @State private var deepGateReady: Bool? = nil
    private let deepSourceLink = "https://example.com"
    private let deepCheckDomain = "example"

    @StateObject private var store = DeepStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if let ready = deepGateReady {
                    if ready {
                        DeepWebPanel(urlString: deepSourceLink)
                            .edgesIgnoringSafeArea(.bottom)
                            .background(Color.black.ignoresSafeArea())
                    } else if !store.onboardingSeen {
                        OnboardingView {
                            withAnimation(.easeInOut(duration: 0.35)) {
                                store.markOnboardingSeen()
                            }
                        }
                        .environmentObject(store)
                        .preferredColorScheme(.dark)
                    } else {
                        RootView()
                            .environmentObject(store)
                            .preferredColorScheme(.dark)
                    }
                } else {
                    DeepLaunchScreen()
                        .onAppear { checkDeepLink() }
                }
            }
        }
    }

    private func checkDeepLink() {
        guard let url = URL(string: deepSourceLink) else {
            deepGateReady = false
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        let scout = DeepRedirectScout(checkDomain: deepCheckDomain)
        let session = URLSession(configuration: .default, delegate: scout, delegateQueue: nil)
        session.dataTask(with: request) { _, response, error in
            session.finishTasksAndInvalidate()
            DispatchQueue.main.async {
                if scout.foundCheckDomain {
                    deepGateReady = false; return
                }
                if let finalURL = scout.resolvedURL?.absoluteString,
                   finalURL.contains(self.deepCheckDomain) {
                    deepGateReady = false; return
                }
                if let httpResp = response as? HTTPURLResponse,
                   let respURL = httpResp.url?.absoluteString,
                   respURL.contains(self.deepCheckDomain) {
                    deepGateReady = false; return
                }
                if error != nil {
                    deepGateReady = false; return
                }
                deepGateReady = true
            }
        }.resume()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if deepGateReady == nil { deepGateReady = false }
        }
    }
}

final class DeepRedirectScout: NSObject, URLSessionTaskDelegate {
    var resolvedURL: URL?
    var foundCheckDomain = false
    private let checkDomain: String

    init(checkDomain: String) { self.checkDomain = checkDomain }

    func urlSession(_ session: URLSession, task: URLSessionTask,
                    willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest,
                    completionHandler: @escaping (URLRequest?) -> Void) {
        if let url = request.url?.absoluteString, url.contains(checkDomain) {
            foundCheckDomain = true
        }
        resolvedURL = request.url
        completionHandler(request)
    }
}
