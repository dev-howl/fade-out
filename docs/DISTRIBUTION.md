# Signing and notarization

The release workflow builds a universal `arm64` and `x86_64` app, ZIP, DMG, and package. It applies an ad-hoc signature so the bundle has a valid integrity seal, but the artifacts are not Developer ID signed or notarized. macOS may require approval on first launch.

## In-app updates

Fade Out uses Sparkle 2.10.1. Its update feed is published as `appcast.xml` on each GitHub Release, and the app checks the latest release feed. Update archives are verified with the EdDSA public key embedded in `Info.plist` before Sparkle installs and relaunches the app.

To include the signed Sparkle update feed in a release, export the Sparkle private key from the maintainer Mac and save its file contents as the GitHub Actions secret `SPARKLE_PRIVATE_KEY` before tagging:

```sh
DerivedData/SourcePackages/artifacts/sparkle/Sparkle/bin/generate_keys -x /private/tmp/fadeout-sparkle-private-key
gh secret set SPARKLE_PRIVATE_KEY < /private/tmp/fadeout-sparkle-private-key
```

Never commit the exported private key. Keep a secure backup; future releases need the same key. Tag releases with an increasing version such as `v1.1.0`. The workflow uses the tag for the visible version and the GitHub run number for Sparkle's monotonically increasing build version.

For distribution, configure an Apple Developer ID Application certificate in CI, build with the `Developer ID` signing identity and hardened runtime, then submit the ZIP with `xcrun notarytool submit --wait`. Staple the resulting ticket with `xcrun stapler staple FadeOut.app`, verify with `spctl --assess --type execute -v FadeOut.app`, and create the final ZIP from the stapled app. Keep credentials in encrypted repository secrets. Do not publish a download as signed until verification succeeds.

The bundle identifier is `com.howldev.fadeout`. Use it unchanged for the app, permission state, and launch-at-login registration. The audio capture usage string is in `Info.plist`.
