# Sunchaser CRM for iPhone 1.0.20 (build 23), Base44

The iPhone app is the same app as Android 1.0.20 (version code 23): the same bundle ID `com.sunchaser.crm`, the same Capacitor 8.3.4 shell and plugins (App, Browser, Filesystem, Share), and the same live screen, `https://crm.sunchaserenergy.co/client` (the Base44 CRM). The bundled offline retry screen in `mobile-shell/` is shared. A fix published on Base44 appears in both apps without a new store release.

## What changed in `ios/`

- Version 1.0.20, build 23, to match Android.
- iPhone only (`TARGETED_DEVICE_FAMILY = 1`), so App Review does not test or need screenshots for iPad.
- App icon and launch screen use the Android logo (`android/app/src/main/res/drawable/sunchaser_logo.png`) on white, like the Android adaptive icon. The source logo is 521×546 after trimming, so the 1024 icon is upscaled; supply a larger original for a sharper icon.
- `Package.swift` now includes the four Capacitor plugins Android ships.
- `Info.plist`: `arm64` instead of the obsolete `armv7`, and `ITSAppUsesNonExemptEncryption = false` (HTTPS only), so uploads skip the export-compliance question.

## Build

- Mac: `APPLE_TEAM_ID=XXXXXXXXXX bash scripts/build-base44-ios.sh` produces a signed `.ipa` in `ios/App/output/`. `--simulator` builds an unsigned check build.
- No Mac: GitHub Actions **Build iOS app** (`.github/workflows/build-ios.yml`). Every PR touching the iPhone project runs an unsigned simulator build on `macos-26`. Start it by hand with **upload = true** to sign and upload to TestFlight once these repository secrets exist: `APPLE_TEAM_ID`, `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8_BASE64`.

## Owner steps (need your Apple account)

1. Enrol in the Apple Developer Program as an organisation (needs a D-U-N-S number) or as an individual.
2. In App Store Connect, create the app with bundle ID `com.sunchaser.crm`, name "Sunchaser CRM".
3. Create an App Store Connect API key (Users and Access → Integrations, role App Manager). Add the four secrets above to the GitHub repository.
4. Run **Build iOS app** with upload = true, or build on a Mac. The build appears in TestFlight.
5. Test on a real iPhone: sign in, view invoice PDF, share a file, create a support request, sign out, offline retry.
6. Fill in the listing: screenshots (6.9" iPhone), description, privacy policy URL, App Privacy answers, age rating, a demo customer login for the reviewer.
7. Submit for review.

## App Review risks

- **Guideline 4.2 (minimum functionality).** The app loads the live website. Apple sometimes rejects such apps. Native sharing of PDFs, the offline screen and the customer-only workflow help; explain them in the review notes.
- **Guideline 5.1.1(v) (account deletion).** Apps that let people create accounts must let them start deletion inside the app. The Base44 Account tab already has "Request account deletion", which opens a support request. Apple usually accepts this if staff complete it promptly; say so in the review notes.
- The Base44 Account tab footer still says "Sunchaser CRM 1.0.19". Update it on Base44 if you want it to read 1.0.20.
- **Demo account.** Apple needs a working customer login linked to a test customer record.

Not done here: no signed build, no real-device test, no App Store Connect record. Those need the owner's Apple account.
