import AppKit
import Sparkle
import SwiftUI

@MainActor
final class UpdateController: ObservableObject {
    static let websiteURL = URL(string: "https://leon-bishop.github.io/fade-out/")!

    let updaterController: SPUStandardUpdaterController
    @Published private(set) var automaticallyUpdates: Bool
    @Published private(set) var isChecking = false
    @Published private(set) var updateMessage: String?

    init(startingUpdater: Bool = true) {
        let controller = SPUStandardUpdaterController(
            startingUpdater: startingUpdater,
            updaterDelegate: nil,
            userDriverDelegate: nil
        )
        updaterController = controller
        automaticallyUpdates = controller.updater.automaticallyDownloadsUpdates
    }

    func checkForUpdates() async {
        guard !isChecking else { return }
        guard let feedURL = updaterController.updater.feedURL else {
            updateMessage = "The update service is not configured yet."
            return
        }

        isChecking = true
        updateMessage = nil
        defer { isChecking = false }

        do {
            var request = URLRequest(url: feedURL)
            request.cachePolicy = .reloadIgnoringLocalCacheData
            request.timeoutInterval = 12
            let (data, response) = try await URLSession.shared.data(for: request)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode),
                  String(decoding: data, as: UTF8.self).contains("<rss") else {
                updateMessage = "Your app is up to date."
                return
            }
            updaterController.checkForUpdates(nil)
        } catch {
            updateMessage = "Couldn’t reach the update service. Check your connection and try again."
        }
    }

    func setAutomaticallyUpdates(_ enabled: Bool) {
        if enabled {
            updaterController.updater.automaticallyChecksForUpdates = true
        }
        updaterController.updater.automaticallyDownloadsUpdates = enabled
        automaticallyUpdates = updaterController.updater.automaticallyDownloadsUpdates
    }

    func openWebsite() {
        NSWorkspace.shared.open(Self.websiteURL)
    }
}

@main
struct FadeOutApp: App {
    @StateObject private var model = MixerModel()
    @StateObject private var updates = UpdateController()

    var body: some Scene {
        MenuBarExtra {
            MixerView(model: model, updates: updates)
        } label: {
            Image("MenuBarIcon")
                .renderingMode(.template)
                .opacity(model.hasReducedSound ? 0.52 : 1)
                .accessibilityLabel("Fade Out")
        }
        .menuBarExtraStyle(.window)
    }
}
