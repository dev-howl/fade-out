# Signing and notarization

The release workflow builds a universal `arm64` and `x86_64` app, ZIP, drag-and-drop DMG, and package. If Developer ID signing secrets are configured, it signs the app with that identity; otherwise it applies an ad-hoc signature. Releases are not notarized, so macOS may require approval on first launch.

## In-app updates

Fade Out uses Sparkle 2.10.1. Its update feed is published as `appcast.xml` on each GitHub Release, and the app checks the latest release feed. Update archives are verified with the EdDSA public key embedded in `Info.plist` before Sparkle installs and relaunches the app.

To include the signed Sparkle update feed in a release, export the Sparkle private key from the maintainer Mac and save its file contents as the GitHub Actions secret `SPARKLE_PRIVATE_KEY` before tagging:

```sh
DerivedData/SourcePackages/artifacts/sparkle/Sparkle/bin/generate_keys -x /private/tmp/fadeout-sparkle-private-key
gh secret set SPARKLE_PRIVATE_KEY < /private/tmp/fadeout-sparkle-private-key
```

Never commit the exported private key. Keep a secure backup; future releases need the same key. Tag releases with an increasing version such as `v1.2.0`. The workflow uses the tag for the visible version and the GitHub run number for Sparkle's monotonically increasing build version.

For stable Developer ID signing, configure `APPLE_CERTIFICATE_BASE64`, `APPLE_CERTIFICATE_PASSWORD`, `APPLE_TEAM_ID`, and `KEYCHAIN_PASSWORD` as repository secrets. Keep the certificate password and keychain password private. The DMG contains `FadeOut.app` and an `Applications` shortcut for drag-and-drop installation.

For distribution, configure an Apple Developer ID Application certificate in CI, build with the `Developer ID` signing identity and hardened runtime, then submit the ZIP with `xcrun notarytool submit --wait`. Staple the resulting ticket with `xcrun stapler staple FadeOut.app`, verify with `spctl --assess --type execute -v FadeOut.app`, and create the final ZIP from the stapled app. Keep credentials in encrypted repository secrets. Do not publish a download as signed until verification succeeds.

The bundle identifier is `com.howldev.fadeout`. Use it unchanged for the app, permission state, and launch-at-login registration. The audio capture usage string is in `Info.plist`.
