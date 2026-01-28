import SwiftUI
import SwiftData

@main
struct RetireRightApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                HomeView() //root of navigation stack
            }
            
            .preferredColorScheme(nil) // enables changing between light and dark mode
            .background(Color.canvasBG.ignoresSafeArea())
            .modelContainer(for: RetirementPlan.self)
        }
    }
}
