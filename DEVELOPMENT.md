# Athena Development Guide

Practical guide for developing Athena locally.

## Environment Setup

### Prerequisites

- macOS 13.0+
- Xcode 15.0+
- Git
- Command Line Tools: `xcode-select --install`
- Cocoapods (optional): `sudo gem install cocoapods`

### First-Time Setup

```bash
# Clone repository
git clone <repo-url>
cd Athena

# Make setup script executable
chmod +x setup.sh

# Run setup (creates Swift Package + workspace)
./setup.sh

# Open workspace
open Athena.xcworkspace
```

## Project Structure Reference

```
Athena/
├── AthenaCore/
│   ├── Package.swift          # Swift Package manifest
│   ├── Sources/
│   │   ├── AthenaCore/        # Core types
│   │   ├── AthenaStorage/     # SQLite + encryption
│   │   ├── AthenaEmbeddings/  # BGE embeddings
│   │   ├── AthenaRetrieval/   # Hybrid search
│   │   └── AthenaMultimodal/  # OCR + audio + video
│   └── Tests/                 # Unit tests
│
├── iOS/
│   └── Athena/
│       ├── Athena.xcodeproj
│       ├── Athena/
│       │   ├── App.swift
│       │   ├── Views/
│       │   ├── ViewModels/
│       │   ├── Models/
│       │   └── Services/
│       └── AthenaTests/
│
├── macOS/
│   └── Athena/
│       ├── Athena.xcodeproj
│       ├── Athena/
│       │   ├── App.swift
│       │   ├── Views/
│       │   ├── ViewModels/
│       │   ├── Models/
│       │   └── Services/
│       └── AthenaTests/
│
├── Athena.xcworkspace/
├── ARCHITECTURE.md
├── BUILD_GUIDE.md
├── README.md
└── .gitignore
```

## Workflow

### 1. Feature Development Workflow

**Starting a new feature**:

```bash
# Create feature branch
git checkout -b feat/my-feature

# Make changes to AthenaCore or app code
# Edit files in:
#   - AthenaCore/Sources/*/
#   - iOS/Athena/Athena/
#   - macOS/Athena/Athena/
```

**Testing locally**:

```bash
# Build AthenaCore package
cd AthenaCore
swift build

# Run AthenaCore tests
swift test

# In Xcode: Select iOS or macOS target, build and run
#   Cmd + B = Build
#   Cmd + R = Run
```

**Committing**:

```bash
# Review changes
git status
git diff

# Stage files (specific, not *)
git add AthenaCore/Sources/AthenaCore/Types.swift
git add iOS/Athena/Athena/Views/ContentView.swift

# Commit with descriptive message
git commit -m "feat: add document permission model to AthenaCore"

# Push to feature branch
git push -u origin feat/my-feature

# Create pull request on GitHub/GitLab
```

### 2. Testing Workflow

**Unit tests** (AthenaCore):

```bash
cd AthenaCore
swift test --verbose
```

**iOS app testing**:

In Xcode:
1. Select iOS target
2. Cmd + U (Run tests)
3. Or Cmd + Shift + U for Test Navigator

**macOS app testing**:

In Xcode:
1. Select macOS target
2. Cmd + U (Run tests)

**Manual testing**:

1. Select target (iOS Simulator or macOS)
2. Cmd + R (Run)
3. Interact with app
4. View logs in Console

### 3. Module Development Order

Recommended order for implementing features:

1. **AthenaCore** — Types, protocols, enums
2. **AthenaStorage** — Database schema and CRUD
3. **AthenaEmbeddings** — Model loading and embedding generation
4. **AthenaRetrieval** — Search algorithms
5. **AthenaMultimodal** — Processing pipelines
6. **iOS App UI** — Views and ViewModels
7. **macOS App UI** — Views and ViewModels

### 4. Debugging

**Enable logging**:

```swift
// In Athena.swift or main App.swift
import os

let logger = Logger(subsystem: "com.athena", category: "Debug")

logger.debug("User opened app")
logger.info("Indexed 42 documents")
logger.warning("Cloud AI disabled")
logger.error("Storage initialization failed: \(error)")
```

**View logs**:

In Xcode Console (View → Debug Area → Show Console):
- Filter by category
- Search for messages

**Breakpoints**:

1. Click line number to add breakpoint
2. Run app (Cmd + R)
3. Xcode pauses at breakpoint
4. Step through with Cmd + Step Over

**Memory debugging**:

In Xcode: Debug → Memory Graph (or Cmd + Option + Ctrl + M)
- View memory allocation
- Find memory leaks
- Monitor performance

## Code Style & Conventions

### Swift Style

Follow Apple Swift API Design Guidelines:

```swift
// ✅ Good
class DocumentManager {
    func importDocument(from url: URL) throws -> Document {
        // implementation
    }
}

// ❌ Bad
class DocMgr {
    func import(url: URL) throws -> Doc {
        // implementation
    }
}
```

### Naming

- **Classes/Structs/Enums**: PascalCase
- **Functions/Variables**: camelCase
- **Constants**: camelCase (or SCREAMING_SNAKE_CASE for configuration)
- **Booleans**: Prefix with `is` or `has` (`isEnabled`, `hasPermission`)

### Documentation

Document public APIs with doc comments:

```swift
/// Searches documents for relevant content.
///
/// - Parameters:
///   - query: The search query string
///   - topK: Number of results to return (default: 5)
/// - Returns: Array of search results ranked by relevance
/// - Throws: `StorageError` if database is unavailable
public func search(query: String, topK: Int = 5) async throws -> [SearchResult] {
    // implementation
}
```

### Error Handling

Use specific error types:

```swift
enum StorageError: Error {
    case databaseUnavailable
    case documentNotFound
    case insertFailed
}

func getDocument(_ id: String) throws -> Document {
    guard let doc = database[id] else {
        throw StorageError.documentNotFound
    }
    return doc
}
```

## Key Directories

| Path | Purpose |
|------|---------|
| `AthenaCore/` | Shared Swift Package |
| `AthenaCore/Sources/AthenaCore/` | Core types |
| `AthenaCore/Sources/AthenaStorage/` | Database logic |
| `AthenaCore/Sources/AthenaEmbeddings/` | ML models |
| `AthenaCore/Sources/AthenaRetrieval/` | Search algorithms |
| `AthenaCore/Sources/AthenaMultimodal/` | Content processing |
| `iOS/Athena/Athena/` | iOS app code |
| `macOS/Athena/Athena/` | macOS app code |

## Common Tasks

### Add a new Swift file to AthenaCore

```bash
# Create file
touch AthenaCore/Sources/AthenaCore/NewFile.swift

# Add to git
git add AthenaCore/Sources/AthenaCore/NewFile.swift

# File automatically included in package
```

### Add a dependency to AthenaCore

Edit `AthenaCore/Package.swift`:

```swift
let package = Package(
    // ...
    dependencies: [
        .package(url: "https://github.com/user/repo.git", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "AthenaStorage",
            dependencies: [
                .product(name: "ProductName", package: "repo"),
            ]
        ),
    ]
)
```

### Update AthenaCore in iOS/macOS app

In Xcode (after editing AthenaCore):
1. File → Add Packages
2. Select local AthenaCore folder
3. Add to target

Or rebuild via command line:

```bash
cd AthenaCore
swift build
```

### Run specific test

In Xcode:
1. Test Navigator (Cmd + 6)
2. Right-click test
3. Click "Run"

Or CLI:

```bash
cd AthenaCore
swift test --filter TestClassName/testMethodName
```

## Performance Tips

1. **Profile regularly**: Product → Profile (Cmd + I)
2. **Use release builds for testing**: Change build configuration
3. **Monitor memory**: Debug → Memory Graph
4. **Avoid main thread blocking**: Use `async/await` for heavy work
5. **Cache expensive operations**: Use EmbeddingCache

## Troubleshooting

### "Cannot find module 'AthenaCore'"

1. File → Add Packages → Local
2. Select `AthenaCore/` folder
3. Add to target

### Build fails with Swift version mismatch

```bash
# Check Swift version
swift --version

# Must be Swift 5.9+
# Update Xcode if needed
```

### Simulator won't start

```bash
# Reset all simulators
xcrun simctl erase all

# Restart simulator
open -a Simulator
```

### Database locked error

```bash
# Close all instances
# Delete derived data
rm -rf ~/Library/Developer/Xcode/DerivedData/Athena-*

# Rebuild
```

## Getting Help

- **Swift Docs**: https://docs.swift.org
- **Apple Frameworks**: https://developer.apple.com/documentation
- **Xcode Help**: Help → Xcode Help

---

Happy coding! 🚀
