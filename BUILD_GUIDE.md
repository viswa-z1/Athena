# Athena Build Guide

Complete instructions for setting up and building Athena on your Mac mini M4.

## Prerequisites

- macOS 13.0+
- Xcode 15.0+ (with Command Line Tools)
- Git
- Apple Developer Account (optional, for TestFlight/App Store)

## Initial Setup

### 1. Clone and Setup

```bash
git clone <repo-url> Athena
cd Athena
chmod +x setup.sh
./setup.sh
```

This creates:
- `AthenaCore/` — Shared Swift Package with 5 modules
- `iOS/Athena/` — iOS app directory
- `macOS/Athena/` — macOS app directory
- `Athena.xcworkspace/` — Xcode workspace

### 2. Create iOS Project in Xcode

```bash
open Athena.xcworkspace
```

In Xcode:
1. File → New → Project
2. iOS → App
3. Product Name: `Athena`
4. Organization Identifier: `com.athena`
5. Interface: SwiftUI
6. Language: Swift
7. Destination: `iOS/Athena`

Configure:
- Min iOS: 16.0
- Add AthenaCore dependency (File → Add Packages → Local)

### 3. Create macOS Project in Xcode

In Xcode:
1. File → New → Project
2. macOS → App
3. Product Name: `Athena`
4. Organization Identifier: `com.athena`
5. Interface: SwiftUI
6. Language: Swift
7. Destination: `macOS/Athena`

Configure:
- Min macOS: 13.0
- Add AthenaCore dependency

### 4. Add AthenaCore to Workspace

For each project:
1. Project → Targets → Build Phases → Link Binary With Libraries
2. Add → Add Other → Select AthenaCore/

Or via Package Dependency:
1. File → Add Packages
2. Local → Select `AthenaCore/` folder
3. Add to target

## Project Structure Reference

```
Athena/
├── AthenaCore/
│   ├── Package.swift
│   └── Sources/
│       ├── AthenaCore/              # Core types, enums, protocols
│       ├── AthenaStorage/           # SQLite, FTS5, vector DB
│       ├── AthenaEmbeddings/        # Core ML embeddings (BGE)
│       ├── AthenaRetrieval/         # Hybrid search, reranking
│       └── AthenaMultimodal/        # OCR, speech, audio, video
│
├── iOS/
│   └── Athena/
│       ├── Athena.xcodeproj
│       └── Athena/
│           ├── App.swift            # @main
│           ├── ContentView.swift
│           ├── Views/
│           ├── ViewModels/
│           ├── Services/
│           └── Models/
│
├── macOS/
│   └── Athena/
│       ├── Athena.xcodeproj
│       └── Athena/
│           ├── App.swift            # @main
│           ├── ContentView.swift
│           ├── Views/
│           ├── ViewModels/
│           ├── Services/
│           └── Models/
│
├── Athena.xcworkspace/
├── .gitignore
├── README.md
└── BUILD_GUIDE.md
```

## Building

### iOS (Simulator)

```bash
xcodebuild -workspace Athena.xcworkspace \
  -scheme Athena \
  -configuration Debug \
  -sdk iphonesimulator \
  -arch arm64
```

### iOS (Device)

Requires Apple Developer Program membership.

```bash
xcodebuild -workspace Athena.xcworkspace \
  -scheme Athena \
  -configuration Release \
  -sdk iphoneos \
  -arch arm64
```

### macOS

```bash
xcodebuild -workspace Athena.xcworkspace \
  -scheme Athena \
  -configuration Debug \
  -sdk macosx
```

## Development Workflow

1. Make changes in shared modules → Test in `AthenaCore/`
2. Use SwiftUI previews in iOS/macOS for UI development
3. Test storage layer with `AthenaStorage` tests
4. Build both iOS and macOS periodically

## Testing

### Run AthenaCore tests

```bash
cd AthenaCore
swift test
```

### Run iOS app tests

```bash
xcodebuild test -workspace Athena.xcworkspace \
  -scheme Athena \
  -configuration Debug \
  -sdk iphonesimulator
```

## Troubleshooting

### "AthenaCore not found"

- File → Add Packages → Local → Select AthenaCore/
- Or manually link in Build Phases

### Simulator not starting

```bash
xcrun simctl erase all
open -a Simulator
```

### Build errors after git pull

```bash
xcodebuild clean -workspace Athena.xcworkspace
rm -rf DerivedData
```

## Next Steps

1. ✅ Run `setup.sh` on Mac mini
2. ✅ Create iOS + macOS projects in Xcode
3. ✅ Add AthenaCore dependency
4. → Implement AthenaStorage (SQLite schema)
5. → Implement AthenaEmbeddings (Core ML models)
6. → Build iOS UI (Permission Center, Chat, Voice Search)
7. → Build macOS UI (Folder watcher, Dashboard)
