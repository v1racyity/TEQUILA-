# PROJECT VICE

**VICE Core 0.1 — iOS feasibility research prototype**

PROJECT VICE is an experimental, local-first research project exploring what a native iPhone application can measure and render using Apple's public iOS APIs.

> This is not a GTA VI port or Xbox emulator. It does not include game files, console firmware, protected assets, or DRM circumvention.

## Initial goals

- Report basic iPhone/iOS runtime capabilities.
- Detect whether a Metal device is available.
- Establish a clean Swift package for reusable research code.
- Keep experiments local; no cloud game streaming.
- Document platform and performance limits honestly.

## Current status

**Stage 0 — source foundation.** This is not yet an installable iPhone app.

## Device reality

An iPhone 15 uses an A16-class mobile chip and has different hardware, memory, graphics APIs, and operating-system constraints from an Xbox Series X|S. Running a modern Xbox game would require rights-holder authorization, access to the game's source/build pipeline, and extensive engineering. This repository does not provide that capability.

## Layout

- `Sources/ViceCore/` — public-API capability report.
- `Tests/ViceCoreTests/` — unit tests.

## Build

On a Mac with Xcode / Swift Package Manager:

```sh
swift test
```

Building, signing, and installing an iOS app requires an Apple development environment and appropriate signing.

## VICE Graphics 0.2

`Sources/ViceCore/VICEGraphicsViewController.swift` contains an iOS-only MetalKit view controller. Add `VICEGraphicsViewController` to an iOS app target and present it to run a local animated triangle test. The renderer uses Apple's public Metal API and does not load external game assets.

This source file is conditionally compiled only when UIKit and MetalKit are available. The Swift package remains a reusable core; an actual iOS app target, Xcode build, signing, and on-device testing are still required.

## VICE iOS example app

Starter SwiftUI sources are in `Examples/iOS/`:

- `VICEApp.swift` — app entry point.
- `VICEHomeView.swift` — launch screen and Metal test navigation.

These are source files for an Xcode iOS app target, not a complete signed Xcode project. To run on iPhone, create an iOS App project in Xcode on a Mac, add the files under `Sources/ViceCore/` and `Examples/iOS/` to the app target, set the deployment target to iOS 17 or later, then build and sign with your Apple developer account. The Swift package alone cannot be installed as an app.
