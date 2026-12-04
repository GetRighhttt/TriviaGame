import SwiftUI

/// Starts the trivia app with its launch screen.
///
/// - Author: Stefan Bayne
/// - Since: 2022-11-14
@main
struct TriviaApp: App {
    var body: some Scene {
        WindowGroup {
            SplashScreen()
        }
    }
}
