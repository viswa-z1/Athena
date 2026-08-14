# Athena Troubleshooting Guide

Common issues and solutions for Athena development.

## Setup Issues

### Issue: `setup.sh` permission denied

**Error**:
```
-bash: ./setup.sh: Permission denied
```

**Solution**:
```bash
chmod +x setup.sh
./setup.sh
```

---

### Issue: `setup.sh` not found

**Error**:
```
setup.sh: No such file or directory
```

**Solution**:
```bash
# Make sure you're in the Athena directory
cd Athena
ls -la setup.sh          # Verify it exists
chmod +x setup.sh
./setup.sh
```

---

### Issue: Swift Package creation fails

**Error**:
```
error: Package.swift is out of date
```

**Solution**:
```bash
# Update Xcode Command Line Tools
xcode-select --install

# Or update Xcode itself
# App Store → Updates
```

---

## Xcode Issues

### Issue: "Cannot find module 'AthenaCore'"

**Error**:
```
Error: cannot find module 'AthenaCore' in scope
```

**Solution**:
1. **File** → **Add Packages**
2. Click **Local**
3. Navigate to and select the `AthenaCore` folder
4. Click **Add Package**
5. Select target where you want to add it
6. Click **Add to Project**

Or:
- Check **Build Phases** → **Link Binary With Libraries**
- Verify AthenaCore is listed

---

### Issue: Module imports fail after git pull

**Error**:
```
error: module 'AthenaCore' not found
```

**Solution**:
```bash
# Clean build
xcodebuild clean -workspace Athena.xcworkspace -scheme Athena

# Reset derived data
rm -rf ~/Library/Developer/Xcode/DerivedData/Athena-*

# Rebuild
xcodebuild -workspace Athena.xcworkspace -scheme Athena
```

---

### Issue: Xcode can't find simulator

**Error**:
```
error: Unable to find a simulator device
```

**Solution**:
```bash
# Reset all simulators
xcrun simctl erase all

# Restart simulator
open -a Simulator

# Or create new simulator
open -a Simulator
# In Simulator menu: Device → Add... → Create device
```

---

### Issue: "Could not locate a Swift Package"

**Error**:
```
error: could not locate a Swift Package named 'xyz'
```

**Solution**:
1. Verify Package.swift has correct dependencies
2. Check internet connection (package downloads from GitHub)
3. Delete `.build/` folder and rebuild:

```bash
rm -rf .build
swift build
```

---

## Build Errors

### Issue: "Ambiguous use of 'sqlite3'"

**Error**:
```
error: ambiguous use of 'sqlite3'
```

**Solution**:
Ensure you're using the `sqlite.swift` wrapper, not raw `sqlite3`:

```swift
// ✅ Correct
import SQLite

let db = try Connection(":memory:")

// ❌ Wrong
import sqlite3
let db = sqlite3_open(...)
```

---

### Issue: "Cannot use var/let patterns with optional binding"

**Error**:
```
error: cannot use var/let patterns with optional binding
```

**Solution**:
Make sure guard/if let syntax is correct:

```swift
// ✅ Correct
guard let db = db else { return }

// ❌ Wrong
guard let db = db? else { return }
```

---

### Issue: Async/await compiler errors

**Error**:
```
error: 'async' function used in non-async context
```

**Solution**:
1. Ensure parent function is `async`
2. Use `await` keyword:

```swift
// ✅ Correct
func myAsyncFunction() async throws -> String {
    let result = try await someAsyncCall()
    return result
}

// ❌ Wrong
func myFunction() -> String {
    let result = try await someAsyncCall()  // Error: not async
    return result
}
```

---

## Runtime Issues

### Issue: Database locked error

**Error**:
```
SQLiteError.cantOpen: "database is locked"
```

**Solution**:
1. Close all running instances
2. Delete old database:

```bash
rm ~/Documents/athena.db
rm ~/Documents/athena.db-shm
rm ~/Documents/athena.db-wal
```

3. Rebuild and run

---

### Issue: StorageManager returns nil

**Error**:
```
StorageManager.shared.db is nil
```

**Solution**:
1. Check Documents folder exists:

```bash
ls -la ~/Documents/
```

2. Verify permissions:

```bash
# Grant read/write to Documents
chmod 755 ~/Documents
```

3. Initialize StorageManager with explicit path:

```swift
let storage = StorageManager(dbPath: "/path/to/athena.db")
```

---

### Issue: "Speech recognition unavailable"

**Error**:
```
MultimodalError.speechRecognitionUnavailable
```

**Solution**:
1. Check iOS version (iOS 14.5+)
2. Grant microphone permission in Settings
3. On simulator: Speech not fully supported, use device
4. Check region (some regions have limited support)

---

### Issue: Vision OCR returns empty

**Error**:
```
// OCR completes but no text returned
```

**Solution**:
1. Check image quality (blurry/small images fail)
2. Verify language (English is best supported)
3. Use high-contrast images
4. Try different image formats (JPEG better than PNG)
5. Test with sample image:

```bash
# Use a standard test image with clear text
# OCR works best on 300+ DPI scans
```

---

## Performance Issues

### Issue: App is slow on first launch

**Problem**: Initial indexing is taking too long

**Solution**:
1. Check document size (< 10MB for first test)
2. Use charging mode for heavy indexing
3. Index in background (iOS 13+)
4. Reduce chunk size in testing

---

### Issue: High memory usage

**Problem**: App consuming too much RAM

**Solution**:
1. Clear embedding cache:

```swift
EmbeddingCache().clear()
```

2. Reduce batch size:

```swift
// Instead of embedBatch([1000 items])
// Process in chunks of 100
```

3. Enable low power mode (iOS)

4. Use Float16 for vectors instead of Float32

---

### Issue: CPU usage spiking

**Problem**: App becoming unresponsive

**Solution**:
1. Move heavy work to background thread:

```swift
// ❌ Wrong (blocks UI)
let embeddings = try await embedder.embedBatch(texts)

// ✅ Correct
Task.detached {
    let embeddings = try await embedder.embedBatch(texts)
    // Update UI on main thread
    await MainActor.run {
        // Update UI
    }
}
```

2. Use smaller models for testing

3. Profile with Xcode Instruments (Product → Profile)

---

## Network Issues

### Issue: Package download fails

**Error**:
```
error: could not resolve package dependencies
```

**Solution**:
1. Check internet connection
2. Verify GitHub access
3. Try again (temporary network hiccup)
4. Use offline mode if needed

---

## Git Issues

### Issue: "Uncommitted changes" after editing

**Error**:
```
error: Your local changes to the following files would be overwritten
```

**Solution**:
```bash
# Stash changes
git stash

# Or commit them
git add -A
git commit -m "WIP: working changes"

# Then pull
git pull
```

---

### Issue: Cannot push branch

**Error**:
```
fatal: unable to access 'https://...': Could not resolve host
```

**Solution**:
1. Check internet connection
2. Verify git credentials:

```bash
git config --global user.email "your@email.com"
git config --global user.name "Your Name"
```

3. Try SSH instead of HTTPS:

```bash
git remote set-url origin git@github.com:user/repo.git
```

---

## macOS-Specific Issues

### Issue: FileManager permissions denied

**Error**:
```
Error: Permission denied (errno: 13)
```

**Solution**:
1. Check file permissions:

```bash
ls -la /path/to/file
```

2. Grant read/write:

```bash
chmod 644 /path/to/file
chmod 755 /path/to/directory
```

3. Request user permission (Sandbox)

---

### Issue: FSEvents not detecting folder changes

**Error**:
```
// Folder watcher not triggering
```

**Solution**:
1. Verify folder permissions:

```bash
ls -la /path/to/folder
```

2. Check FSEvents availability:

```swift
// Requires macOS 10.7+
```

3. Grant Full Disk Access:
   - System Preferences → Security & Privacy
   - Full Disk Access
   - Add Xcode and your app

---

## iOS-Specific Issues

### Issue: "App requires user permission to access Photos"

**Error**:
```
// Photos permission denied
```

**Solution**:
1. Add to Info.plist:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>Athena needs access to photos to index them.</string>
```

2. Request permission at runtime:

```swift
PHPhotoLibrary.requestAuthorization { status in
    // Handle response
}
```

---

### Issue: Share Extension not appearing

**Error**:
```
// Athena not in Share menu
```

**Solution**:
1. Verify extension is enabled:
   - Settings → Share Sheet
   - Toggle Athena on

2. Check entitlements in Xcode:
   - Target → Capabilities
   - App Groups: `group.com.athena`

3. Restart device

---

## Testing Issues

### Issue: Tests don't run

**Error**:
```
error: no tests found to execute
```

**Solution**:
1. Verify test target exists:

```bash
swift test --list-tests
```

2. Check test files:
   - Must be in Tests/ folder
   - Must end with Tests.swift
   - Must inherit from XCTestCase

3. Rebuild tests:

```bash
swift build --tests
```

---

### Issue: "Assertion failed" in test

**Error**:
```
XCTAssertEqual failed: ("actual") is not equal to ("expected")
```

**Solution**:
```swift
// Add descriptive message
XCTAssertEqual(actual, expected, "Should be equal because...")

// Use better assertion
XCTAssertTrue(condition, "Message")
XCTAssertNotNil(value, "Message")
```

---

## Getting More Help

### Enable verbose logging

```bash
# Swift build verbose
swift build --verbose

# Xcode verbose
xcodebuild build -verbose -workspace Athena.xcworkspace

# SQLite debug
sqlite3 ~/Documents/athena.db "SELECT name FROM sqlite_master WHERE type='table';"
```

### Check system info

```bash
# macOS version
sw_vers

# Xcode version
xcode-select --version

# Swift version
swift --version

# Git version
git --version
```

### View Xcode logs

```bash
# Recent build logs
~/Library/Logs/Xcode/

# View diagnostics
open ~/Library/Logs/DiagnosticMessages/
```

### Common Xcode menu items

- **Window** → **Devices and Simulators** — Manage simulators
- **Product** → **Scheme** → **Edit Scheme** — Configure build
- **Product** → **Build Settings** — Modify compilation
- **Report Navigator** (Cmd + 9) — View past builds

---

## When All Else Fails

### Nuclear option: Complete reset

```bash
# Remove everything
cd ..
rm -rf Athena

# Clone fresh
git clone <repo>
cd Athena
./setup.sh
```

### Or just reset Xcode cache

```bash
# Close Xcode first
killall Xcode

# Remove cache
rm -rf ~/Library/Developer/Xcode/DerivedData/*
rm -rf ~/Library/Caches/com.apple.dt.Xcode

# Remove preferences
rm ~/Library/Preferences/com.apple.dt.Xcode.plist

# Reopen Xcode
open -a Xcode
```

---

## Resources

- **Swift Forums**: https://forums.swift.org
- **Apple Developer Forums**: https://developer.apple.com/forums
- **Stack Overflow**: Tag `swift` + specific issue
- **GitHub Issues**: Check AthenaCore package issues

---

**Still stuck? Check DEVELOPMENT.md for general guidance, or ARCHITECTURE.md for design questions.**
