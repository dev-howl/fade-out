# Signing and notarization

The release workflow builds a universal `arm64` and `x86_64` app. It applies a Developer ID signature when the certificate is configured; otherwise it applies an ad-hoc signature. It is not notarized.

## In-app updates

Fade Out checks the repository's latest GitHub Release directly. A release is updateable when its tag contains a newer semantic version and it includes a DMG whose name ends in `-universal.dmg`. The app downloads that DMG, verifies its HTTP response, bundle identifier, version, and code-signing integrity, then installs and relaunches itself. No appcast or Sparkle key is required.

Tag releases with an increasing version such as `v1.3.1`. The version in the app bundle must match the tag without the leading `v`.

The release workflow accepts `APPLE_CERTIFICATE_BASE64`, `APPLE_CERTIFICATE_PASSWORD`, `APPLE_TEAM_ID`, and `KEYCHAIN_PASSWORD` repository secrets. When present, it signs every release with the stable Developer ID identity. This is required for macOS to preserve System Audio Recording permission across app updates. Without these secrets, the workflow falls back to ad-hoc signing and macOS may treat each update as a different application identity. Releases are not notarized.

The generated DMG contains both `FadeOut.app` and an `Applications` shortcut so installation is a standard drag-and-drop operation.

For distribution, configure an Apple Developer ID Application certificate in CI, build with the `Developer ID` signing identity and hardened runtime, then submit the ZIP with `xcrun notarytool submit --wait`. Staple the resulting ticket with `xcrun stapler staple FadeOut.app`, verify with `spctl --assess --type execute -v FadeOut.app`, and create the final ZIP from the stapled app. Keep credentials in encrypted repository secrets. Do not publish a download as signed until verification succeeds.

The bundle identifier is `com.howldev.fadeout`. Use it unchanged for the app, permission state, and launch-at-login registration. The audio capture usage string is in `Info.plist`.
