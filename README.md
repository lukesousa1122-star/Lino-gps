# Juno GPS — native iOS project

A native SwiftUI / MapKit application foundation. No website or web dashboard is included.

## Important scope and iOS limitation

A standard iOS application **cannot override the system-wide location** delivered by Core Location to other apps. Public APIs allow an app to read its own location, display maps, search places, persist coordinates and animate its own in-app preview. They do not provide a GPS-provider replacement API.

Xcode's **Debug → Simulate Location** and GPX routes are developer testing tools used while a development build is attached to Xcode. They are not a feature that an ordinary App Store app can invoke at runtime, and they should not be marketed as system-wide spoofing. This project therefore labels playback as an in-app preview. It does not claim that external apps receive the selected coordinate.

External GNSS/accessory workflows require compatible hardware, supported accessory protocols, OS support and acceptance by the target app. They do not create a universal iOS location override.

## Included implementation

- Native SwiftUI tab navigation and dark Juno visual system.
- Supplied ghost image retained as the 1024×1024 App Store icon asset.
- MapKit map, current-location marker, coordinate display and place/coordinate search.
- Core Location permission and live accuracy/altitude display.
- Coordinate parser with range validation.
- SwiftData models for saved places, routes, routines and location samples.
- In-app route-preview simulation state machine with start/pause/resume/stop.
- AI chat client that calls a developer-owned HTTPS proxy; no provider secret is embedded.
- StoreKit 2 product loading, verified entitlements, purchase and restore flow.
- Compatibility explanations and settings.

## Not yet production-complete

The supplied ZIP reference could not be retrieved from the provided filetourl link in this environment, so no claims are made about its contents or dependencies. Upload the ZIP directly to enable inspection and integration of applicable licensed material.

The following need real external setup/implementation before release:
- AI: deploy an HTTPS backend returning `{"reply":"..."}` and configure `JUNO_AI_ENDPOINT` in the app build configuration. The backend must authenticate, rate-limit and call the chosen model provider; store provider keys server-side.
- StoreKit: create `com.juno.gps.pro.monthly` as an auto-renewable subscription in App Store Connect, configure pricing/agreements, add StoreKit configuration for local tests, and test sandbox transactions. The requested €4.99 is a target price; Apple localizes prices.
- Account management and cloud sync are not implemented; no account is required for local features.
- Device management does not display fabricated devices. No accessory protocol or hardware specification was supplied, so device registration/remote control is not implemented.
- Route editor, road-following directions, airport-specific flight routing, scheduled background routines, import/export UI, and persistent GPS history capture are extension points, not completed features in this foundation.
- The movement mode picker and joystick are local UI controls; the current playback engine interpolates a route for preview and does not inject location into other apps.
- A complete privacy policy, support URL, App Store metadata, screenshots, legal review and production QA are required before distribution.

## Build

1. On macOS, install Xcode 15.4 or newer (Xcode 16 recommended) and the Xcode command-line tools.
2. Install XcodeGen (`brew install xcodegen`).
3. From this directory run `xcodegen generate`.
4. Open `JunoGPS.xcodeproj`, select a development Team and set a unique Bundle Identifier.
5. Build and run on an iPhone simulator or physical device.
6. Grant When In Use location permission to test the live location display.

This environment did not run Xcode or sign/build the app. A successful archive, device test and App Store submission are therefore not claimed.

## Developer GPX testing

Create a `.gpx` route file and add it to the Xcode scheme's Run → Options → Default Location, or choose **Debug → Simulate Location** while debugging. This is for testing the app under Xcode's simulated environment, not an end-user location-spoofing capability.

## Security

- Do not put AI provider keys in the app bundle, Info.plist, source control or xcconfig committed to the repository.
- Use HTTPS and server-side authentication/rate limiting for the AI proxy.
- Review location retention and provide deletion/export controls before release.
- App Store privacy disclosures must match actual data flows.

- Direct/Fly in-app preview now animates from the last real device fix to the selected destination; Walk Around creates a circular local preview path; joystick drag nudges the selected coordinate. Drive mode still requires a road route created in the route editor.
