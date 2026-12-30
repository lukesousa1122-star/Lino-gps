# Supplied ZIP audit — `ios-location-spoofer-main.zip`

## What was inspected

The archive contains a SwiftUI iOS app, a Network Extension Packet Tunnel, a Go-based local HTTP(S) proxy, a bridging header and prebuilt Go artifacts, setup screens for installing/trusting a CA certificate, coordinate conversion, diagnostics, GitHub workflows and an XcodeGen project definition.

The archive's `LICENSE` is GNU Affero General Public License version 3 (AGPL-3.0). The README describes a local VPN man-in-the-middle approach: redirecting device traffic through a proxy, asking the user to install and trust a custom CA certificate, and rewriting responses associated with Wi-Fi positioning. The README itself notes App Store/TestFlight rejection and a requirement to sideload with a paid developer account.

## Security and technical assessment

This is not a public iOS Core Location provider API. It does not give a normal app a documented right to set another app's `CLLocation` values. It attempts to influence one particular location-estimation path by intercepting encrypted network responses. Its coverage depends on OS internals, Apple endpoints, certificate trust, TLS behavior and target applications. It cannot guarantee that Maps, weather, social, navigation or all location-based apps will receive the chosen coordinates.

Installing a trusted root certificate creates a high-impact trust relationship: software with the corresponding private key can impersonate TLS servers for traffic routed through the proxy. This creates a substantial privacy and security risk. The archive's packet-tunnel proxy and certificate-install workflow were therefore **not copied or integrated** into Juno. Juno does not install a root CA, intercept TLS, or claim system-wide spoofing.

## Reuse and licensing

The archive declares AGPL-3.0. No source files, Go binaries, generated bindings, assets, or substantial code were copied into Juno. The coordinate transform was independently implemented from the documented mathematical transform rather than copying the supplied source file. The supplied archive should remain separately attributed and distributed under its own licence if anyone chooses to build or modify it.

If future work intentionally incorporates any AGPL-covered code, the project owner must review AGPL-3.0 obligations (including source-code availability for modified network-interacting versions) and obtain legal advice before distribution.

## Concepts reflected safely in Juno

- Explicit location-simulation compatibility explanations.
- Clear separation of real device location from app-local preview.
- Coordinate entry and conversion.
- Saved locations, route concepts and diagnostics-oriented status.
- Developer GPX testing guidance.

## Not adopted

- Packet tunnel / VPN interception.
- TLS man-in-the-middle proxy.
- Root CA generation, installation or trust instructions.
- Private or undocumented Core Location manipulation.
- Claims of reliable system-wide location override.
