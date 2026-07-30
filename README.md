# OpenShield VPN

Flutter Android demo that connects to live public OpenVPN relays from
[VPN Gate](https://www.vpngate.net/).

Built with feature-first layout and `flutter_bloc` for state management.

> **Demo only.** VPN Gate relays are volunteer-run and not private. Do not use
> them for banking, accounts, or other sensitive traffic.

## Features

- Fetch and rank live VPN Gate OpenVPN servers
- Prefer reachable TCP / port-443 relays when possible
- Home screen with tap-to-connect circle control
- Connected session timer inside the circle + stop to disconnect
- Server list screen with search (AppBar server icon)
- Selected server details: IP, hostname, country, protocol, port, ping, speed, sessions, score
- Traffic metrics while connected
- Automatic timeout / next-relay retry for flaky public servers
- Android VPN + notification permission handling

## Platform

| Platform | Status |
|----------|--------|
| Android  | Supported (physical device recommended) |
| iOS      | Not wired for VPN extensions in this demo |
| Web      | UI only — no system VPN |

Minimum Android SDK: **24**  
Target SDK: **34**

## Stack

| Area | Choice |
|------|--------|
| UI | Flutter / Material 3 |
| State | `flutter_bloc` + `equatable` |
| VPN engine | [`openvpn_flutter`](https://github.com/nizwar/openvpn_flutter) (`android_16kb` branch) |
| Server list | VPN Gate CSV API via `http` + `csv` |
| Permissions | `permission_handler` |

## Project structure

```text
lib/
├── main.dart
└── features/
    └── vpn/
        ├── data/
        │   ├── datasources/
        │   │   └── vpn_gate_datasource.dart
        │   └── models/
        │       └── vpn_server_model.dart
        └── presentation/
            ├── bloc/
            │   ├── bloc.dart
            │   ├── events.dart
            │   └── state.dart
            ├── screen/
            │   ├── home_screen.dart
            │   └── vpn_list_screen.dart
            └── widgets/
                ├── vpn_metric_card.dart
                └── vpn_server_details_card.dart
```

## Getting started

### Requirements

- Flutter SDK (`^3.12` / project uses a recent stable)
- Android device or emulator with Google APIs
- USB debugging enabled for a physical phone

### Install & run

```sh
flutter pub get
flutter run
```

Or install a debug APK:

```sh
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

### First connect

1. Open the app and wait for the server list to load.
2. Tap the **server** icon (top-right) to pick a relay, or use the default.
3. Tap the **circle** to connect.
4. Accept the public-relay warning once.
5. Allow **VPN** permission (and notifications on Android 13+).

Tap the circle again while connected to disconnect.

## Useful commands

```sh
flutter analyze
flutter test
flutter build apk --debug
```

## Android notes

- `android:extractNativeLibs="true"` and JNI legacy packaging for OpenVPN native libs
- OpenVPN service uses `foregroundServiceType="specialUse"` for Android 14+
- App package: `com.example.vpn`
- Display name: **OpenShield**

## Production path

For a real product, replace `VpnGateDataSource` with your own backend that
issues per-device credentials for servers you operate (for example WireGuard or
OpenVPN profiles you control). Do not ship shared public-relay credentials.

## License

App code follows this repository’s license. Upstream VPN engine pieces include
GPL-licensed OpenVPN components via `openvpn_flutter` / ics-openvpn.
