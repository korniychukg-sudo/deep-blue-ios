import SwiftUI

@main
struct BelowlightApp: App {
    @StateObject private var store = BelowStore()

    var body: some Scene {
        WindowGroup {
            Group {
                if !store.onboardingSeen {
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
            }
        }
    }
}
