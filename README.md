<div align="center">
  <img src="Assets.xcassets/AppIcon.appiconset/icon-256.png" width="96" height="96" alt="Fade Out app icon">

  <h1>Fade Out</h1>
  <p><strong>Fade out the noise.</strong></p>
  <p>A small, native menu bar mixer for macOS. Lower one app without changing the others.</p>

  <a href="https://github.com/dev-howl/fade-out/releases/latest"><img alt="Download for macOS" src="https://img.shields.io/badge/Download-macOS-334155?style=for-the-badge&amp;logo=apple"></a>
  <a href="https://github.com/dev-howl/fade-out/blob/main/LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/License-MIT-15803d?style=for-the-badge"></a>

  <p><a href="https://github.com/dev-howl/fade-out/releases/latest">Latest release</a> · <a href="#features">Features</a> · <a href="#build-from-source">Build from source</a></p>
</div>

---

## Features

| | |
| --- | --- |
| **Per-app volume** | Lower one app without touching the others. Saved levels take effect the next time that app plays audio. |
| **Master volume and mute** | Control overall volume, or mute a noisy call with one click. App icons make each row easy to find. |
| **Choose your output** | Pick the output device Fade Out routes adjusted apps through. |
| **Levels that stick** | Levels are saved by bundle ID, so your preferred mix returns when those apps play again. Optionally launch at login. |
| **No driver, no account** | There is no audio driver, system extension, account, or dependency to install. |
| **Secure updates** | Check manually or let Fade Out install updates automatically. |
| **Accessible** | Keyboard and VoiceOver labels, plus light and dark appearance. |
| **Zero cost at 100%** | When master and app levels are both unchanged, no tap is created and audio stays on its normal system route. |

## Get started

1. Download the universal DMG from the [latest release](https://github.com/dev-howl/fade-out/releases/latest) and drag Fade Out to **Applications**.
2. Open Fade Out and click its icon in the menu bar. Start playback in an app and it appears in the list.
3. Lower the app's slider. Fade Out explains the **System Audio Recording** permission first, then macOS asks you to allow it.

## Downloads

| Platform | Installer | Requirements |
| --- | --- | --- |
| macOS | [Universal DMG](https://github.com/dev-howl/fade-out/releases/latest) | macOS 14.2+, Apple silicon or Intel |

Releases also include an app zip and an unsigned installer package. Homebrew cask `fade-out` is planned and is not available yet.

Release builds are not Developer ID signed or notarized, so macOS requires explicit approval the first time you open the app. Every build embeds the same designated requirement, so macOS can retain your privacy approval across updates.

## How it works

Core Audio reports processes that are actively running output. When you lower one, Fade Out creates a private process tap, places it in an aggregate device with your chosen output, and applies a smooth gain ramp in a C audio callback. The original process output is suppressed only while the tap is being read. Returning a row and the master to 100% tears the tap down. The app uses HAL property listeners, not a polling loop.

Fade Out currently supports output formats that Core Audio exposes as 32-bit floating-point PCM with matching tap and output channel counts and sample rates. Some devices or protected audio may be unavailable.

## Privacy and security

- The first adjustment triggers the macOS **System Audio Recording** permission request. It is needed to capture and replay sound from adjusted apps.
- Audio is processed on your Mac. It is not recorded to a file or sent anywhere.
- There is no account, sign-in, or analytics.
- Updates come directly from this repository's GitHub releases. No separate update feed is required.

## FAQ

**Why is an app missing?** It appears when Core Audio reports active output. Start playback, then check the menu again. Some protected or unusual audio paths may not be tappable.

**Why did an adjustment fail?** Check System Settings → Privacy & Security → Screen & System Audio Recording and allow Fade Out. Quit and reopen the app after changing the permission. A device whose format cannot be safely copied into the aggregate output is rejected with an error in the menu.

**Why does changing the output picker affect only adjusted apps?** At 100%, an app stays on its normal system route. Fade Out routes only sound passing through an active tap.

**What happens when headphones disconnect or the Mac sleeps?** The app listens for device changes and rebuilds active taps. It stops taps on sleep and recreates them after wake. If a device disappears, it falls back to the current default output.

## Build from source

### Requirements

- macOS 14.2 or later.
- Xcode 16 or later.

### Run the app

Open `FadeOut.xcodeproj` itself in Xcode, select the `FadeOut App` scheme, and Run. Do not open `Package.swift`; it contains only the reusable audio core and test harness.

For a command-line build:

```sh
xcodebuild -project FadeOut.xcodeproj -scheme "FadeOut App" -configuration Release \
  CODE_SIGNING_ALLOWED=NO build
```

### Architecture

- **App:** `Sources/FadeOutApp` is the SwiftUI menu bar interface and its model.
- **Audio engine:** `Sources/FadeOutAudio` is a Swift package target that handles app monitoring, taps, output routing, and saved settings.
- **DSP:** `Sources/FadeOutDSP` is a small C library that applies the gain ramp inside the audio callback.
- **Harness:** `Sources/FadeOutHarness` checks the DSP path, settings, and app grouping without requesting capture permission.

See [the architecture notes](docs/ARCHITECTURE.md) for details.

### Tests

```sh
swift build                      # audio core
swift test                       # unit tests (Swift Testing, Xcode 16+)
swift run FadeOutHarness         # DSP path, settings and app grouping checks
sh scripts/test_dsp.sh           # planar and interleaved buffer routing
```

## Updates and releases

Fade Out checks the latest GitHub release and installs its universal DMG. You can also check manually from the app.

To prepare a release, push a tag such as `v1.0.0`. The [release workflow](.github/workflows/release.yml) runs the tests, builds the universal app for Apple silicon and Intel, creates the DMG, zip, and package, and stages a draft release. Review the draft before publishing it. See the [distribution notes](docs/DISTRIBUTION.md).

## Contributing

Issues and pull requests are welcome. Please include your macOS version, Fade Out version, and steps to reproduce for bug reports, and run the tests above before submitting a change. See [CONTRIBUTING.md](CONTRIBUTING.md) and the [Code of Conduct](CODE_OF_CONDUCT.md).

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for the full text.

Made by Howl Dev.
