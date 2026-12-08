# PIKD Flutter experience demo

This runnable app shows Magnum's intended host integration: your app presents
a PIKD entry point, then `pikd_flutter_magnum_experience` owns the complete
PIKD campaign with Mechanics, QR collection in AR, Leaderboard, and My
Collections. Explore is available when the map tab is enabled.

Use it to validate your environment before adding PIKD to an existing Flutter
application. For the integration steps, see
[Integrating PIKD into an existing Flutter app](docs/INTEGRATING_INTO_EXISTING_APP.md).

## What you need

Configure these values in the demo:

- `PIKD_BASE` — the `/sdk/v1` base URL.
- `PIKD_SDK_KEY` — the tenant SDK key.
- `PIKD_USER` — a stable, opaque test-user reference.
- `PIKD_UI_LOCALE` — the PIKD interface language: `ru` or `kk`.
- `PIKD_QR_SCAN` — enables the QR scanner on the camera tab. Defaults to `true` in the demo.
- `PIKD_SHOW_MAP_TAB` — set to `true` to show Explore. The demo opens on Mechanics by default.

You provide:

- Flutter 3.47 or later with Dart 3.13 or later to reproduce the demo lockfile.
- A physical ARKit- or ARCore-capable device for AR verification.
- Your Google Maps SDK keys for Explore.
- Normal Apple and Android application signing configuration.

Android requires API 24 or later; iOS requires 15.0 or later.

## 1. Clone and configure PIKD

```bash
git clone https://github.com/eleostechorg/pikd-demo-flutter-sdk.git
cd pikd-demo-flutter-sdk
flutter pub get

cp config/pikd.example.json config/pikd.local.json
```

Fill `config/pikd.local.json` with the values above. It is ignored by Git;
do not commit it. `PIKD_USER` should be an opaque ID from your user system, not
an email address or other PII.

Magnum's facade resolves the tenant's one active challenge at launch and uses
the backend challenge name throughout the experience. A new active challenge
therefore requires no app rebuild and no challenge metadata in this file.

The demo launch card follows `PIKD_UI_LOCALE` too. In your app, replace that
card with your own localized PIKD entry point; keep `PIKD` as the product name.

## 2. Run on iOS

Enable Maps SDK for iOS for a Google Maps key and restrict it to the demo bundle
ID, `app.pikd.flutter.demo`.

```bash
cp ios/Flutter/Local.xcconfig.example ios/Flutter/Local.xcconfig
```

Edit `ios/Flutter/Local.xcconfig`:

```xcconfig
DEVELOPMENT_TEAM = YOUR_APPLE_TEAM_ID
GOOGLE_MAPS_API_KEY = YOUR_IOS_GOOGLE_MAPS_KEY
```

Connect a physical iPhone, find its identifier with `flutter devices`, then run:

```bash
FLUTTER_DEVICE_ID=YOUR_IOS_DEVICE ./scripts/run-ios.sh
```

Flutter resolves the PIKDARKit binary through Swift Package Manager. The
demo already declares iOS 15, camera/location usage descriptions, and Google
Maps initialization.

## 3. Run on Android

Enable Maps SDK for Android for a Google Maps key and restrict it to the demo
application ID, `app.pikd.flutter.demo`, and the signing certificate you use.

```bash
cp android/keys.properties.example android/keys.properties
```

Set the key in `android/keys.properties`:

```properties
MAPS_API_KEY=YOUR_ANDROID_GOOGLE_MAPS_KEY
```

Connect a physical Android device, find its identifier with `flutter devices`,
then run:

```bash
FLUTTER_DEVICE_ID=YOUR_ANDROID_DEVICE ./scripts/run-android.sh
```

The demo uses `FlutterFragmentActivity`, API 24, and the camera/location
permissions required by AR. You can retain `FlutterFragmentActivity` in an app
that also uses AndroidX FragmentActivity plugins such as `local_auth`. When AR
opens, the SDK automatically checks Google Play Services for AR and offers its
standard install/update flow where required.

## 4. Try QR collection

1. Select **Open PIKD**. Grant camera and location access when prompted.
2. Tap the camera tab and scan an eligible campaign QR code.
3. Collect the item that appears in AR. Cancel the scanner to return to your current tab.
4. Open **Mechanics**, **Leaderboard**, and **My Collections** to view the campaign and items.

## Troubleshooting

| Symptom | Check |
|---|---|
| A PIKD package cannot be resolved | Confirm pub.dev is reachable and run `flutter pub get` again. |
| Configuration-required screen | Confirm the base URL, SDK key, and user reference are set in `config/pikd.local.json`. |
| Blank or grey map | Check Maps SDK enablement and your platform-specific key restrictions. |
| Android reports missing Maps configuration | Create `android/keys.properties` and set `MAPS_API_KEY`. |
| Map loads but no collectible appears | Confirm PIKD has enabled content near your test location. |
| No Collect action | Move within the configured 5-metre collection radius. |
| AR camera does not open | Use a supported physical device and grant camera/location permissions. |
| SwiftPM or PIKDARKit error | Check the demo Flutter and Dart requirements above, then rerun the iOS script. |
| `google_maps_flutter_ios` SwiftPM warning | This is an upstream Maps-plugin warning. Flutter currently falls back to CocoaPods for that plugin. |

## Credentials and licence

Never commit PIKD SDK keys, Google Maps keys, signing material, or local
configuration files. Mobile-client credentials are extractable from a built app,
so tenant scoping, monitoring, and revocation remain important.

The PIKD SDK is proprietary software and requires a written SDK agreement with
ELEOS WORLD LTD. See [LICENSE](LICENSE).
