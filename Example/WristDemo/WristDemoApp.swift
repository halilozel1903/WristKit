import SwiftUI

@main
struct WristDemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(scene: ScreenshotScene.current)
        }
    }
}
