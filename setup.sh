#!/bin/bash

# Athena Xcode Project Setup Script
# Run this on your Mac mini M4 to scaffold the entire project

set -e

PROJECT_ROOT=$(pwd)
echo "🚀 Setting up Athena project in $PROJECT_ROOT"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Step 1: Create AthenaCore Swift Package
echo -e "${BLUE}Creating AthenaCore Swift Package...${NC}"
mkdir -p AthenaCore/Sources

cd AthenaCore

# Create Package.swift
cat > Package.swift << 'EOF'
// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "AthenaCore",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(name: "AthenaCore", targets: ["AthenaCore"]),
        .library(name: "AthenaStorage", targets: ["AthenaStorage"]),
        .library(name: "AthenaEmbeddings", targets: ["AthenaEmbeddings"]),
        .library(name: "AthenaRetrieval", targets: ["AthenaRetrieval"]),
        .library(name: "AthenaMultimodal", targets: ["AthenaMultimodal"]),
    ],
    dependencies: [
        .package(url: "https://github.com/sqlite/sqlite.swift.git", from: "0.14.1"),
    ],
    targets: [
        // Core module
        .target(
            name: "AthenaCore",
            path: "Sources/AthenaCore",
            dependencies: []
        ),
        
        // Storage module
        .target(
            name: "AthenaStorage",
            path: "Sources/AthenaStorage",
            dependencies: [
                .product(name: "SQLite", package: "sqlite.swift"),
                "AthenaCore"
            ]
        ),
        
        // Embeddings module
        .target(
            name: "AthenaEmbeddings",
            path: "Sources/AthenaEmbeddings",
            dependencies: ["AthenaCore"]
        ),
        
        // Retrieval module
        .target(
            name: "AthenaRetrieval",
            path: "Sources/AthenaRetrieval",
            dependencies: [
                "AthenaCore",
                "AthenaStorage",
                "AthenaEmbeddings"
            ]
        ),
        
        // Multimodal module
        .target(
            name: "AthenaMultimodal",
            path: "Sources/AthenaMultimodal",
            dependencies: ["AthenaCore"]
        ),
    ]
)
EOF

echo -e "${GREEN}✓ Package.swift created${NC}"

# Create source directories
mkdir -p Sources/AthenaCore
mkdir -p Sources/AthenaStorage
mkdir -p Sources/AthenaEmbeddings
mkdir -p Sources/AthenaRetrieval
mkdir -p Sources/AthenaMultimodal

# Create module entry points
cat > Sources/AthenaCore/AthenaCore.swift << 'EOF'
import Foundation

/// Athena Core module - shared functionality
public struct Athena {
    public static let version = "0.1.0"
    
    public enum Environment {
        case development
        case testing
        case production
    }
    
    public static var environment: Environment = .development
    
    /// Initialize Athena with configuration
    public static func initialize(environment: Environment = .development) {
        Self.environment = environment
    }
}
EOF

cat > Sources/AthenaStorage/AthenaStorage.swift << 'EOF'
import Foundation
import AthenaCore

/// Storage module - SQLite, encryption, persistence
public struct AthenaStorage {
    public init() {}
}
EOF

cat > Sources/AthenaEmbeddings/AthenaEmbeddings.swift << 'EOF'
import Foundation
import AthenaCore

/// Embeddings module - Core ML embeddings, BGE models
public struct AthenaEmbeddings {
    public init() {}
}
EOF

cat > Sources/AthenaRetrieval/AthenaRetrieval.swift << 'EOF'
import Foundation
import AthenaCore
import AthenaStorage
import AthenaEmbeddings

/// Retrieval module - hybrid search, reranking, vector search
public struct AthenaRetrieval {
    public init() {}
}
EOF

cat > Sources/AthenaMultimodal/AthenaMultimodal.swift << 'EOF'
import Foundation
import AthenaCore

/// Multimodal module - OCR, speech, video, audio processing
public struct AthenaMultimodal {
    public init() {}
}
EOF

cd "$PROJECT_ROOT"
echo -e "${GREEN}✓ AthenaCore Swift Package scaffolded${NC}"

# Step 2: Create iOS App
echo -e "${BLUE}Creating iOS app project...${NC}"
mkdir -p iOS/Athena/Athena

# Step 3: Create macOS App
echo -e "${BLUE}Creating macOS app project...${NC}"
mkdir -p macOS/Athena/Athena

# Step 4: Create the Xcode workspace
echo -e "${BLUE}Creating Xcode workspace...${NC}"

cat > Athena.xcworkspace/contents.xcworkspacedata << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<Workspace version = "1.0">
   <FileRef location = "group:AthenaCore">
   </FileRef>
   <FileRef location = "group:iOS/Athena">
   </FileRef>
   <FileRef location = "group:macOS/Athena">
   </FileRef>
</Workspace>
EOF

echo -e "${GREEN}✓ Xcode workspace created${NC}"

# Step 5: Create iOS project via xcodeproj
echo -e "${BLUE}Creating iOS project structure...${NC}"

cat > create_ios_project.swift << 'EOF'
import Foundation

let iosPath = "iOS/Athena"
let projectName = "Athena"

// Create directory structure
try FileManager.default.createDirectory(atPath: "\(iosPath)/\(projectName)", withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: "\(iosPath)/\(projectName)/Views", withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: "\(iosPath)/\(projectName)/Models", withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: "\(iosPath)/\(projectName)/ViewModels", withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: "\(iosPath)/\(projectName)/Services", withIntermediateDirectories: true)

print("iOS project structure created")
EOF

swift create_ios_project.swift 2>/dev/null || echo "Note: Manual iOS project creation needed in Xcode"
rm -f create_ios_project.swift

# Step 6: Create macOS project via xcodeproj
echo -e "${BLUE}Creating macOS project structure...${NC}"

cat > create_macos_project.swift << 'EOF'
import Foundation

let macosPath = "macOS/Athena"
let projectName = "Athena"

// Create directory structure
try FileManager.default.createDirectory(atPath: "\(macosPath)/\(projectName)", withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: "\(macosPath)/\(projectName)/Views", withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: "\(macosPath)/\(projectName)/Models", withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: "\(macosPath)/\(projectName)/ViewModels", withIntermediateDirectories: true)
try FileManager.default.createDirectory(atPath: "\(macosPath)/\(projectName)/Services", withIntermediateDirectories: true)

print("macOS project structure created")
EOF

swift create_macos_project.swift 2>/dev/null || echo "Note: Manual macOS project creation needed in Xcode"
rm -f create_macos_project.swift

# Create .gitignore
cat > .gitignore << 'EOF'
# Xcode
build/
DerivedData/
*.xcworkspace/xcuserdata/
*.playground
*.pbxuser
*.perspective
*.perspectivev3
*.xcworkspace/

# Swift Package Manager
.build/
*.resolved

# CocoaPods
Pods/
Podfile.lock

# MacOS
.DS_Store
.AppleDouble
.LSOverride

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# Secrets
.env
*.pem
*.key
Secrets/

# Logs
*.log
EOF

echo -e "${GREEN}✓ .gitignore created${NC}"

# Final summary
echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}✓ Athena project scaffold created!${NC}"
echo -e "${GREEN}================================${NC}"
echo ""
echo "Next steps:"
echo "1. Open Athena.xcworkspace in Xcode"
echo "2. Create iOS and macOS projects in Xcode (File > New > Project)"
echo "   - iOS: SwiftUI + iOS 16+"
echo "   - macOS: SwiftUI + macOS 13+"
echo "3. Add AthenaCore as a dependency to both apps"
echo "4. Start building!"
echo ""
