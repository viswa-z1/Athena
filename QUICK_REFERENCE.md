# Athena Quick Reference

Quick lookup for common development tasks.

## Commands

### Setup & Build

```bash
# Initial setup
cd Athena
chmod +x setup.sh
./setup.sh
open Athena.xcworkspace

# Build AthenaCore package
cd AthenaCore && swift build

# Run tests
swift test

# Run specific test
swift test --filter TestName
```

### Xcode Shortcuts

| Action | Shortcut |
|--------|----------|
| Build | Cmd + B |
| Run | Cmd + R |
| Test | Cmd + U |
| Debug | Cmd + Y |
| Clean | Cmd + Shift + K |
| Clean Build | Cmd + Shift + K then Cmd + B |
| Toggle Debug Area | Cmd + Shift + Y |
| Test Navigator | Cmd + 6 |
| Breakpoint Navigator | Cmd + 8 |

### Git Workflow

```bash
# Create feature branch
git checkout -b feat/my-feature

# Stage specific files (not all)
git add AthenaCore/Sources/AthenaCore/File.swift

# Commit
git commit -m "feat: add new feature to AthenaCore"

# Push
git push -u origin feat/my-feature

# Create PR on GitHub/GitLab
```

## Code Snippets

### Add logging

```swift
import os

let logger = Logger(subsystem: "com.athena", category: "Module")

logger.debug("Debug message")
logger.info("Info message")
logger.warning("Warning message")
logger.error("Error: \(error)")
```

### Create async function

```swift
public func myAsyncFunction() async throws -> String {
    // Do work
    return result
}

// Call
let result = try await myAsyncFunction()
```

### Handle errors

```swift
enum MyError: Error {
    case failed
    case notFound
}

do {
    try riskyOperation()
} catch MyError.notFound {
    print("Not found")
} catch {
    print("Other error: \(error)")
}
```

### Create SwiftUI view

```swift
struct MyView: View {
    @State private var value = ""
    
    var body: some View {
        VStack {
            Text("Hello")
            TextField("Enter text", text: $value)
            Button("Submit") {
                // Action
            }
        }
    }
}

#Preview {
    MyView()
}
```

### Create observable ViewModel

```swift
@Observable
class MyViewModel {
    var state: String = "idle"
    
    @MainActor
    func loadData() async {
        state = "loading"
        // Do work
        state = "loaded"
    }
}

// Use in view
@Environment(MyViewModel.self) var viewModel
```

## Project Layout

| Path | Contains |
|------|----------|
| `AthenaCore/Sources/AthenaCore/` | Core types, Athena.swift |
| `AthenaCore/Sources/AthenaStorage/` | StorageManager, database logic |
| `AthenaCore/Sources/AthenaEmbeddings/` | EmbeddingManager, cache |
| `AthenaCore/Sources/AthenaRetrieval/` | HybridRetrieval, Reranker |
| `AthenaCore/Sources/AthenaMultimodal/` | MultimodalProcessor, chunking |
| `iOS/Athena/Athena/` | iOS SwiftUI app |
| `macOS/Athena/Athena/` | macOS SwiftUI app |

## Module APIs

### AthenaCore

```swift
// Initialize
Athena.initialize(environment: .development)

// Access config
let config = AthenaConfig(
    privacyLevel: .encrypted,
    retrievalMode: .hybrid
)
```

### AthenaStorage

```swift
let storage = StorageManager.shared

// Insert document
try storage.insertDocument(
    id: UUID().uuidString,
    filename: "doc.pdf",
    type: .pdf
)

// Update status
try storage.updateDocumentStatus(docId, status: .indexed)

// Delete
try storage.deleteDocument(docId)

// Log event
try storage.logPrivacyEvent(type: "query_made", details: "...")
```

### AthenaEmbeddings

```swift
let embedder = EmbeddingManager.shared

// Single embedding
let embedding = try await embedder.embed(text: "Hello world")

// Batch
let embeddings = try await embedder.embedBatch(texts)

// Utilities
let normalized = EmbeddingManager.normalize(embedding)
let similarity = EmbeddingManager.cosineSimilarity(emb1, emb2)
```

### AthenaRetrieval

```swift
let retrieval = HybridRetrieval()

// Search
let results = try await retrieval.search(
    query: "What is privacy?",
    topK: 5,
    mode: .hybrid
)

// Result structure
for result in results {
    print("Source: \(result.sourceFile)")
    print("Score: \(result.relevanceScore)")
    print("Content: \(result.content)")
}
```

### AthenaMultimodal

```swift
let processor = MultimodalProcessor()

// OCR
let text = try await processor.extractTextFromImage(imageData)

// PDF
let pdfText = try await processor.extractTextFromPDFPage(pdfData, pageIndex: 0)

// Transcribe audio
let transcript = try await processor.transcribeAudio(audioURL)

// Chunk text
let chunks = processor.chunkText(text, chunkSize: 512, overlap: 50)
```

## Error Types

| Error | When | Solution |
|-------|------|----------|
| `StorageError.databaseUnavailable` | Database not initialized | Check StorageManager.shared |
| `StorageError.documentNotFound` | Document doesn't exist | Verify document ID |
| `StorageError.insertFailed` | Insert failed | Check database permissions |
| `MultimodalError.speechRecognitionUnavailable` | Speech not available | Check iOS version, permissions |
| `MultimodalError.videoProcessingUnsupported` | Video processing failed | Check video format, size |

## Testing

### Unit test template

```swift
import XCTest
@testable import AthenaCore

final class MyTests: XCTestCase {
    func testExample() async throws {
        // Arrange
        let value = "test"
        
        // Act
        let result = try await myFunction(value)
        
        // Assert
        XCTAssertEqual(result, "expected")
    }
}
```

### Run tests

```bash
# All tests
swift test

# Specific file
swift test --filter TestFileName

# Verbose
swift test --verbose
```

## Performance Profiling

### In Xcode

1. Product → Profile (Cmd + I)
2. Select instrument (CPU, Memory, etc.)
3. Run test or use app
4. View results

### Memory graph

Debug → Memory Graph (Cmd + Option + Ctrl + M)
- Red = leaked memory
- Orange = transient
- Blue = live objects

## Common Issues

| Issue | Solution |
|-------|----------|
| Module not found | Add package dependency, rebuild |
| Build error | Cmd + Shift + K (clean), rebuild |
| Simulator won't start | `xcrun simctl erase all` |
| Database locked | Delete DerivedData, rebuild |
| Tests not running | Check target membership |
| Slow compile | Check for cyclic dependencies |

## Resources

- **Apple Docs**: https://developer.apple.com/documentation
- **Swift Docs**: https://docs.swift.org
- **Swift.org**: https://swift.org
- **WWDC Videos**: https://developer.apple.com/videos

## Next Steps

1. Run `./setup.sh`
2. Create iOS project in Xcode
3. Create macOS project in Xcode
4. Add AthenaCore dependency
5. Build and run

---

**For detailed info, see ARCHITECTURE.md, BUILD_GUIDE.md, DEVELOPMENT.md**
