import SwiftUI

@main
struct APKRunnerApp: App {
    @StateObject private var library = APKLibrary()
    var body: some Scene {
        WindowGroup {
            ContentView().environmentObject(library).preferredColorScheme(.dark)
        }
    }
}
