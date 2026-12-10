# TVPulsar Flutter reconstruction (starter)

This project was created by inspecting the APK supplied in this chat. It rebuilds a browse UI in Flutter and incorporates the supplied APK's visual artwork and channel metadata.

## Included
- Flutter screen with search, category chips, responsive channel cards.
- Channel metadata JSON (478 entries); stream URL fields intentionally omitted.
- Artwork and channel logo resources extracted from the user-provided APK.
- Android manifest launcher + Android TV Leanback launcher declarations.

## Build
Install Flutter SDK and Android Studio/Android SDK. Open this directory in Android Studio or:
```sh
flutter pub get
flutter build apk --release
```
APK output: `build/app/outputs/flutter-apk/app-release.apk`

## Scope / limitations
This is a UI and asset reconstruction, not the APK's original source project. The uploaded APK is a compiled release/debug artifact; original source, backend, private APIs, account systems, and server configuration cannot be recovered perfectly from it. Channel records omit stream endpoints. Add only media URLs you own or have permission to use. Playback, remote-control navigation and TV layout still need device testing.
