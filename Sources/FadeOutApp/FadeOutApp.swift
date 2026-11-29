import AppKit
import Sparkle
import SwiftUI

@MainActor
private final class ImmediateInstallUpdateDelegate: NSObject, SPUUpdaterDelegate {
    func updater(_ updater: SPUUpdater,
                 willInstallUpdateOnQuit item: SUAppcastItem,
                 immediateInstallationBlock immediateInstallHandler: @escaping () -> Void) -> Bool {
        // The user already asked Fade Out to update. Once the verified archive has
        // downloaded, install it immediately and let Sparkle relaunch the app.
        DispatchQueue.main.async { immediateInstallHandler() }
        return true
    }
}

@MainActor
final class UpdateController: ObservableObject {
    static let websiteURL = URL(string: "https://leon-bishop.github.io/fade-out/")!

    let updaterController: SPUStandardUpdaterController
    private let updaterDelegate: ImmediateInstallUpdateDelegate
    @Published private(set) var automaticallyUpdates: Bool
    @Published private(set) var isChecking = false
    @Published private(set) var updateMessage: String?

    init(startingUpdater: Bool = true) {
        let delegate = ImmediateInstallUpdateDelegate()
        let controller = SPUStandardUpdaterController(
            startingUpdater: startingUpdater,
            updaterDelegate: delegate,
            userDriverDelegate: nil
        )
        updaterDelegate = delegate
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
            let feed = String(decoding: data, as: UTF8.self)
            guard let httpResponse = response as? HTTPURLResponse,
                  (200..<300).contains(httpResponse.statusCode),
                  feed.contains("<rss") else {
                updateMessage = "Your app is up to date."
                return
            }

            let latestBuild = Self.firstMatch(in: feed,
                                              pattern: #"<sparkle:version>([^<]+)</sparkle:version>"#)
                .flatMap(Int.init) ?? 0
            let currentBuild = (Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String)
                .flatMap(Int.init) ?? 0
            guard latestBuild > currentBuild else {
                updateMessage = "Your app is up to date."
                return
            }

            // A manual click is the user's consent to complete this update. Sparkle
            // downloads in the background, verifies the EdDSA signature, and the
            // delegate above immediately installs and relaunches when ready.
            updaterController.updater.automaticallyChecksForUpdates = true
            updaterController.updater.automaticallyDownloadsUpdates = true
            automaticallyUpdates = true
            updateMessage = "Downloading the update. Fade Out will install it and relaunch automatically."
            updaterController.updater.checkForUpdatesInBackground()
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

    private static func firstMatch(in text: String, pattern: String) -> String? {
        guard let expression = try? NSRegularExpression(pattern: pattern),
              let match = expression.firstMatch(in: text,
                                                range: NSRange(text.startIndex..., in: text)),
              let range = Range(match.range(at: 1), in: text) else { return nil }
        return String(text[range])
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
