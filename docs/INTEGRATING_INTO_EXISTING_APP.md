# Integrating PIKD into an existing Flutter app

For Magnum's full PIKD campaign experience, use the turnkey facade. Your app
authenticates the user, supplies tenant configuration, presents a PIKD entry
point, and receives control again when PIKD closes. The SDK owns fixed-campaign
Explore, Mechanics, AR/Collect, Leaderboard, and My Collections.

## 1. Add the turnkey package

```yaml
dependencies:
  pikd_flutter_magnum_experience: 0.8.0-beta.15
  pikd_flutter_qr: 0.8.0-beta.15
```

Run `flutter pub get`. The QR package provides the optional QR fallback.

## 2. Complete platform setup

### Android

- Set `minSdk` to 24 or later and use JDK 17.
- Keep `google()` and `mavenCentral()` in dependency repositories.
- Add camera and coarse/fine-location permissions. Put the camera entry directly under `<manifest>`:

  ```xml
  <uses-permission android:name="android.permission.CAMERA" />
  ```
- Configure `com.google.android.geo.API_KEY` with your Android Maps key.
- Keep your existing host activity. If you use `local_auth` or another
  FragmentActivity-based plugin, extend `FlutterFragmentActivity`:

```kotlin
package com.example.app

import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity()
```

ARCore remains optional for your app. When a user opens the AR camera, the SDK
checks whether Google Play Services for AR is ready and automatically opens
Google's standard install or update flow when needed. Do not add a separate
ARCore preflight. If the component cannot be installed or the device is not
supported, PIKD shows a recovery screen and returns the user to the experience.

### iOS

- Use Flutter 3.47.8 for the beta.15 reference build.
- Set deployment target to iOS 15.0 or later.
- Add `NSLocationWhenInUseUsageDescription` and the camera usage description to the main dictionary in `ios/Runner/Info.plist`:

  ```xml
  <key>NSCameraUsageDescription</key>
  <string>Use the camera to recognise campaign posters and scan QR codes.</string>
  ```
- Initialize Google Maps with your iOS Maps key if you use Explore.
- Verify AR on a physical device.

## 3. Open the PIKD experience

Build the launch configuration after your user has authenticated. `userRef`
must be a stable, opaque string; an integer client ID should use `toString()`.

```dart
import 'package:pikd_flutter_magnum_experience/pikd_flutter_magnum_experience.dart';
import 'package:pikd_flutter_qr/pikd_flutter_qr.dart';

Future<void> openPikd(
  BuildContext context,
  int clientId, {
  required bool isEligibleEmployee,
}) {
  return PikdMagnumExperience.open(
    context,
    configuration: PikdMagnumExperienceConfiguration(
      baseUrl: pikdBaseUrl,
      sdkKey: pikdSdkKey,
      userRef: clientId.toString(),
      // Use the language currently selected in your app.
      locale: PikdLocale.russian,
      // Use the tenant-supported API content language supplied by PIKD.
      contentLanguageRef: pikdContentLanguageRef,
      theme: appPikdTheme,
      enableMarkerScan: isEligibleEmployee,
      enableQrScan: true,
      qrScanner: const PikdMobileScannerQrScanner(),
      showMapTab: false,
    ),
  );
}
```

The returned `Future` completes when the user closes PIKD. There is no global
initialization step, so the current user is explicit on every launch. Magnum's
tenant exposes exactly one active challenge; the facade resolves it from PIKD
at launch, including its backend title. It removes the entire challenge-picker
row, opens Mechanics directly to that challenge's detail, removes campaign
comments, hides leaderboard avatars, and uses localized participant labels for
non-current ranks. It exposes My Collections as a direct item grid. A new active
challenge requires
no host-app rebuild.

Read employee eligibility from the authenticated host session. If eligibility
also controls rewards, enforce it in the campaign backend. The example enables
QR fallback for users who can open the challenge.

The Magnum facade displays a nonblank completion message from the server in
the collect success dialog. When the message is absent, it displays the standard
collection confirmation.

Your PIKD banner or launch button remains host-app UI. Localize that entry point
with your app, while keeping `PIKD` as the product name.

## 4. Apply your theme

Pass a `PikdTheme` in the launch configuration. It applies to the complete
PIKD route, including navigation, sheets, detail views, and AR controls. Map
cards use `mapSurface` and `onMapSurface` if your brand needs a specific
on-map contrast treatment.

```dart
final appPikdTheme = PikdTheme.pikdDefault().copyWith(
  colors: PikdColors.dark.copyWith(
    primary: const Color(0xFFF50F64),
    onPrimary: const Color(0xFFFFFFFF),
    activeAccent: const Color(0xFFFA91AF),
    mapSurface: const Color(0xCCFFFFFF),
    onMapSurface: const Color(0xFF2D2F32),
  ),
  typography: PikdTypography.poppins.withFontFamily('Your licensed font'),
  brandName: 'Your brand',
);
```

Only set a font family that your application has legally bundled. PIKD does not
redistribute commercial fonts; the turnkey package includes Manrope as a
fallback.

## 5. Use primitives only when you need custom composition

The facade is the recommended path for the full PIKD journey. If you need only
selected capabilities or want to build your own PIKD screens, the lower-level
packages remain available:

```yaml
dependencies:
  pikd_flutter_api: 0.8.0-beta.15
  pikd_flutter_ui: 0.8.0-beta.15
  pikd_flutter_ar: 0.8.0-beta.15
```

Those packages expose the typed API client, individual PIKD widgets, and the
native AR bridge respectively. With that path, your app owns the screen
orchestration, AR lifecycle, and collection flow.

## Prepare poster artwork

- Use clear, visually distinct designs with strong contrast and details across the image. Avoid repeated patterns and variants that differ only in small text.
- Provide the final print file, matching flat artwork, printed width in centimetres, and the collectible and fallback QR for each poster.
- Allow time before printing to register and check each design on iPhone and Android. Include the intended side-by-side layout for similar posters.

## Release checklist

- Use the production PIKD base URL and SDK key supplied for your tenant.
- Restrict Maps keys to production application IDs and signing identities.
- Verify camera and location permission-denied states.
- Verify collection success, already-collected, out-of-range, expired, and
  fully-collected responses.
- Test release builds on representative physical iOS and Android devices.
- Do not commit SDK keys, Maps keys, signing files, or local configuration.
