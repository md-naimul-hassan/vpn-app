# OpenShield VPN

An Android Flutter demo that fetches live public OpenVPN relays from
[VPN Gate](https://www.vpngate.net/) and connects through `openvpn_flutter`.

## Run

Use a physical Android device or emulator with Google APIs:

```sh
flutter pub get
flutter run
```

The first connection asks for Android's VPN permission and, on Android 13+,
notification permission.

## Important

VPN Gate relays are operated by volunteers and intended for academic/demo use.
They may be slow, unavailable, or retain logs. Do not use them for sensitive
traffic. For production, replace `VpnGateService` with an authenticated backend
that issues per-device credentials for servers you control.
# vpn-app
