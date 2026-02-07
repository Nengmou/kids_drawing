import SwiftUI

@main
struct LittleArtistApp: App {
    @StateObject private var drawingStore = DrawingStore()
    @StateObject private var profileStore = ProfileStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(drawingStore)
                .environmentObject(profileStore)
        }
    }
}
