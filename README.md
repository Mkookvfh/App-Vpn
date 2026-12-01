# CART3R VPN

Flutter Android starter for a black/crimson VPN client interface.

## Current state
- App UI and WireGuard config file import/validation.
- No VPN tunnel is established in this initial commit; Connect is intentionally disabled until native WireGuard integration is added and tested.
- A valid server and authorized WireGuard profile are required. This app does not provide free internet or bypass carrier billing.
- Treat imported configuration files as secret because they contain private keys.

## Build APK from Android using GitHub Actions
1. Open Actions in this repository.
2. Select Build CART3R VPN APK.
3. Run workflow.
4. Download artifact cart3r-vpn-debug-apk from the completed run.

## Local Flutter build
Run flutter pub get, then flutter build apk --debug.

## iOS
iOS requires macOS/Xcode, an Apple Network Extension Packet Tunnel target, entitlements, signing and provisioning. This initial version is Android UI only.
