# FaceFlip

A two-player guess-the-person game for one iPhone, played with people you know.
See [SPEC.md](SPEC.md) for the v1 spec and build order.

## Layout

- `GameEngine/`: game rules as a plain Swift package. No SwiftUI or SwiftData, injectable randomness.
- `FaceFlip/`: the iOS app (iOS 18+, iPhone, portrait).
- `FaceFlip/Debug/`: the debug board of 24 generated avatars. Debug builds only.

## Run

Needs Xcode 16 or later. Open `FaceFlip.xcodeproj`, choose your team under
Signing & Capabilities, then run on a device.

## Test

Press Cmd-U in Xcode, or run `swift test --package-path GameEngine`.

GitHub Actions (`.github/workflows/ios.yml`) builds the app, runs the tests and
saves simulator screenshots on every push that changes more than Markdown files.
