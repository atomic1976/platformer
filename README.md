
# PiPlumber Xcode Production Tightened

This package is a tightened iPhone SpriteKit/SwiftUI scaffold for a side-scrolling platformer.

## What changed
- cleaner physics layer helpers via `PhysicsLayers` and `SKPhysicsBody.configure(...)`
- dedicated animation controller to avoid ad hoc action switching
- cleaner contact routing in `GameScene`
- more explicit spawn/reset handling
- improved controller support for thumbstick + d-pad
- boss animation state changes at low health
- shared Xcode scheme retained

## Important limitation
This environment does **not** include macOS or Xcode, so I could not literally run an Xcode build here.
The project has been tightened to be more Xcode-ready, but the final compile verification still has to happen on a Mac with Xcode.

## Open in Xcode
Open:

`PiPlumberXcode.xcodeproj`

Then in Xcode:
1. Set your Signing Team.
2. Replace the sample bundle identifier.
3. Enable Game Center for your target if needed.
4. Build for an iPhone simulator or device.

## Main files
- `PiPlumberXcode/App`
- `PiPlumberXcode/UI`
- `PiPlumberXcode/Game`
- `PiPlumberXcode/Services`
