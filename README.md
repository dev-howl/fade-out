<div align="center">
  <img src="assets/fade-out-icon.png" width="96" height="96" alt="Fade Out app icon">

  <h1>Fade Out</h1>
  <p><strong>Fade out the noise.</strong></p>
  <p>A native per-app audio mixer for macOS and Windows. Lower one app without touching the others.</p>

  <a href="https://github.com/dev-howl/fade-out/releases/latest"><img alt="Download for macOS" src="https://img.shields.io/badge/Download-macOS-334155?style=for-the-badge&amp;logo=apple"></a>
  <a href="https://github.com/dev-howl/fade-out/releases/latest"><img alt="Download for Windows" src="https://img.shields.io/badge/Download-Windows-2563eb?style=for-the-badge"></a>

  <p><a href="https://github.com/dev-howl/fade-out/releases/latest">Latest release</a> · <a href="#features">Features</a> · <a href="#screenshots">Screenshots</a> · <a href="#build-from-source">Build from source</a></p>
</div>

---

<div align="center">
  <img src="docs/screenshots/light-list.png" width="300" alt="Fade Out list view in light mode">
  &nbsp;&nbsp;
  <img src="docs/screenshots/dark-list.png" width="285" alt="Fade Out list view in dark mode">
</div>

## Features

| | |
| --- | --- |
| **Per-app volume** | Lower one app without changing the others. Saved levels take effect the next time that app plays audio. |
| **Master control** | A master slider sits above the mixer and scales everything at once. |
| **One-click mute** | Mute a noisy call or tab with a single button next to its slider. |
| **App groups** | Group related apps, such as browsers or chat apps, and control each group with one slider. |
| **Two layouts** | Switch between a vertical list and a compact horizontal mixer. |
| **Light and dark** | Both appearances are supported, with keyboard and VoiceOver labels. |
| **Remembers your levels** | Levels are saved per app, with optional launch at login. |
| **Secure updates** | Check manually or let Fade Out install trusted updates automatically. |
| **Output device picker** | Choose which output device adjusted audio plays through (macOS). |

No audio driver, system extension, account, or extra dependency is required.

## Get started

1. Install Fade Out and open it from the menu bar (macOS) or system tray (Windows).
2. Start playing audio in an app. It appears in the mixer as soon as the system reports active output.
3. Drag the app's slider to lower it, or press the speaker button to mute it. On macOS, the first adjustment asks for **System Audio Recording** permission. Fade Out explains why before the system prompt appears.

## Screenshots

### Light

| List | Compact |
| --- | --- |
| <img src="docs/screenshots/light-list.png" width="300" alt="List view with Brave Browser, Safari, Discord and WhatsApp sliders"> | <img src="docs/screenshots/light-compact.png" width="300" alt="Compact horizontal mixer with vertical sliders"> |

| Grouped list | Grouped compact |
| --- | --- |
| <img src="docs/screenshots/light-list-groups.png" width="300" alt="List view with Browsers and Comms groups"> | <img src="docs/screenshots/light-compact-groups.png" width="300" alt="Compact view with Browsers and Comms groups"> |

### Dark

| List | Compact |
| --- | --- |
| <img src="docs/screenshots/dark-list.png" width="285" alt="Dark mode list view"> | <img src="docs/screenshots/dark-compact.png" width="300" alt="Dark mode compact mixer"> |

### Updates

| Light | Dark |
| --- | --- |
| <img src="docs/screenshots/light-updates.png" width="300" alt="Updates popover in light mode with Check for updates and automatic install toggle"> | <img src="docs/screenshots/dark-updates.png" width="320" alt="Updates popover in dark mode"> |

## Downloads

| Platform | Installer | Requirements |
| --- | --- | --- |
| macOS | [Universal DMG](https://github.com/dev-howl/fade-out/releases/latest) | macOS 14.2+, Apple silicon or Intel |
| Windows | [`FadeOut-Windows-x64.zip`](https://github.com/dev-howl/fade-out/releases/latest) | Windows 10 version 1809+, 64-bit |

Release builds for macOS are not Developer ID signed or notarized, so macOS asks you to approve the app the first time you open it. Every build embeds the same designated requirement, so macOS can keep your privacy approval across updates. The Windows build is self-contained and does not need a separate .NET installation. A Homebrew cask (`fade-out`) is planned but not available yet.

## How it works

Core Audio reports which processes are actively playing audio. When you lower one, Fade Out creates a private process tap, places it in an aggregate device with your chosen output, and applies a smooth gain ramp in a C audio callback. The original output of that process is suppressed only while the tap is being read. Setting an app and the master back to 100% tears the tap down, and apps at 100% stay on their normal system route. Fade Out uses HAL property listeners, not a polling loop.

On Windows, Fade Out uses the Windows Audio Session APIs through NAudio to control the master endpoint and per-app audio sessions. It follows the current default output device, keeps inactive app sessions visible, groups browser processes, and can run from the system tray.

## Privacy and security

- Audio is processed on your device. It is never recorded to a file or sent anywhere.
- There is no account, no sign-up, and no audio driver or system extension to install.
- On macOS, the **System Audio Recording** permission is needed to capture and replay sound from adjusted apps. Fade Out explains this before macOS shows its prompt.
- Updates come directly from this repository's GitHub releases. No separate update feed is required.
- Levels are saved locally by app bundle ID.

## FAQ

**Why is an app missing?** It appears when the system reports active output. Start playback, then check the mixer again. Some protected or unusual audio paths cannot be tapped.

**Why did an adjustment fail?** On macOS, open System Settings → Privacy & Security → Screen & System Audio Recording and allow Fade Out. Quit and reopen the app after changing the permission. A device whose format cannot be copied safely into the aggregate output is rejected with an error in the menu.

**Why does the output picker only affect adjusted apps?** At 100%, an app stays on its normal system route. Fade Out routes only sound that passes through an active tap.

**What happens when headphones disconnect or the Mac sleeps?** Fade Out listens for device changes and rebuilds active taps. It stops taps on sleep and recreates them after wake. If a device disappears, it falls back to the current default output.

Fade Out currently supports output formats that Core Audio exposes as 32-bit floating-point PCM with matching tap and output channel counts and sample rates. Some devices or protected audio may be unavailable.

## Build from source

### macOS

Requires Xcode 16 or later.

```sh
git clone https://github.com/dev-howl/fade-out.git
cd fade-out
```

Open `FadeOut.xcodeproj` in Xcode, select the `FadeOut App` scheme, and press Run. Do not open `Package.swift`; it contains only the reusable audio core and test harness.

For a command-line build:

```sh
xcodebuild -project FadeOut.xcodeproj -scheme "FadeOut App" -configuration Release \
  CODE_SIGNING_ALLOWED=NO build
```

### Windows

The native Windows companion lives in [`windows/FadeOut.Windows`](windows/FadeOut.Windows). The Windows workflow publishes a self-contained `win-x64` executable as `FadeOut-Windows-x64.zip`.

### Architecture

- **macOS app:** Native menu bar app built from `FadeOut.xcodeproj`, with the reusable audio engine in `Sources` and tests in `Tests`.
- **Audio engine:** A Swift package (`Package.swift`) with a C audio callback that applies the gain ramp.
- **Windows app:** .NET tray app using NAudio and the Windows Audio Session APIs.

See the [architecture notes](docs/ARCHITECTURE.md) and [distribution notes](docs/DISTRIBUTION.md) for more detail.

### Tests

```sh
swift build
swift test
swift run FadeOutHarness   # checks the DSP path, settings, and app grouping without capture permission
sh scripts/test_dsp.sh     # checks planar and interleaved buffer routing
```

The tests use Swift Testing (Xcode 16+).

## Updates and releases

Fade Out checks the latest GitHub release and installs its universal DMG, either when you choose **Check for updates** or automatically if **Install updates automatically** is on. Both live in the updates popover.

The release workflow builds the universal app, DMG, and package. Release builds are universal for Apple silicon and Intel.

## Contributing

Issues and pull requests are welcome. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and the [code of conduct](CODE_OF_CONDUCT.md) first. For bug reports, include your operating system, app version, and steps to reproduce.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE) for the full text.

<div align="center">
  <sub>Made by <a href="https://github.com/dev-howl">Howl Dev</a></sub>
</div>
