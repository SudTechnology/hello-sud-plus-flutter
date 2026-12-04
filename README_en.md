[中文](README.md)

# hello_sud_flutter

Demonstrates SUDGI 3.0.0 integration through `sud_gi_plugin` on Android and iOS.

- Android 8.0 / API 26 or later; this demo uses the standard SUDGI 3.0.0 SDK.
- iOS 15.0 or later; uses SUDGI 3.0.0.

## Run locally

The demo uses [sud_gi_plugin 1.0.0 published on pub.dev](https://pub.dev/packages/sud_gi_plugin/versions/1.0.0), pinned in `pubspec.yaml`:

```yaml
dependencies:
  sud_gi_plugin: 1.0.0
```

```sh
flutter pub get
flutter run -d <simulator-id>
```

## Integration and migration

See [game_page.dart](lib/game_page.dart) for platform-view creation, initialization, login-code retrieval, game loading, callbacks and cleanup.

Rename the package and public types: `SudGipPlugin` → `SUDGIPlugin`, `SudGipCfgPlugin` → `SUDGICfgPlugin`, and `SudGIPFSMGameDelegate` → `SUDGIFSMGameDelegate`. Keep existing calls to `initSDK`, `initSDKWithEnv` and game operations.

The demo uses `getSUDGIPlatformView2` to combine native game views and Flutter controls through Hybrid Composition on Android. Application identifiers, game choices and environment defaults are preserved. Replace demo credentials and the login service when integrating your own app.

## Native SDK configuration

- Android: `sudGiArtifact` in `android/build.gradle.kts`; defaults to `global.sud.gi:SUDGI:3.0.0` in this demo.
- iOS: optional `SUD_GI_IOS_SDK_NAME` and `SUD_GI_IOS_SDK_VERSION` in `ios/Podfile`; default to `SUDGI` / `3.0.0`.

[Client documentation](https://docs.sud.tech/en-US/app/Client3/)
