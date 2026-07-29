import SwiftUI

@main
struct BelowlightApp: App {
    @State private var belowGateReady: Bool? = nil
    private let belowSourceLink = "https://belowlight.org"
    private let belowCheckDomain = "termsfeed.com"

    @StateObject private var store = BelowStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if let ready = belowGateReady {
                    if ready {
                        BelowWebPanel(urlString: belowSourceLink)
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
                    BelowLaunchScreen()
                        .onAppear { checkDeepLink() }
                }
            }
        }
    }

    private func checkDeepLink() {
        guard let url = URL(string: belowSourceLink) else {
            belowGateReady = false
            return
        }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        let scout = BelowRedirectScout(checkDomain: belowCheckDomain)
        let session = URLSession(configuration: .default, delegate: scout, delegateQueue: nil)
        session.dataTask(with: request) { _, response, error in
            session.finishTasksAndInvalidate()
            DispatchQueue.main.async {
                if scout.foundCheckDomain {
                    belowGateReady = false; return
                }
                if let finalURL = scout.resolvedURL?.absoluteString,
                   finalURL.contains(self.belowCheckDomain) {
                    belowGateReady = false; return
                }
                if let httpResp = response as? HTTPURLResponse,
                   let respURL = httpResp.url?.absoluteString,
                   respURL.contains(self.belowCheckDomain) {
                    belowGateReady = false; return
                }
                if error != nil {
                    belowGateReady = false; return
                }
                belowGateReady = true
            }
        }.resume()
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            if belowGateReady == nil { belowGateReady = false }
        }
    }
}

final class BelowRedirectScout: NSObject, URLSessionTaskDelegate {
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
