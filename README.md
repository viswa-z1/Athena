# Athena

**Private intelligence for your local files.**

Athena is an offline-first, Apple-native, multimodal personal AI assistant for iOS and macOS. It understands user-approved files and Apple app context, retrieves answers instantly through optimized local hybrid search, integrates with Siri, and evolves locally with the user.

**No cloud AI. No telemetry. No internet required.**

---

## 🚀 Quick Start

### On Mac mini M4

```bash
# Clone and setup
git clone <repo-url>
cd Athena
chmod +x setup.sh
./setup.sh

# Open in Xcode
open Athena.xcworkspace

# Create iOS + macOS projects in Xcode
# (See BUILD_GUIDE.md for detailed instructions)
```

## 📋 Project Structure

```
Athena/
├── AthenaCore/              # Shared Swift Package
│   ├── Package.swift
│   └── Sources/
│       ├── AthenaCore/          # Core types, config
│       ├── AthenaStorage/       # SQLite + encryption
│       ├── AthenaEmbeddings/    # BGE embeddings
│       ├── AthenaRetrieval/     # Hybrid search
│       └── AthenaMultimodal/    # OCR + audio + video
│
├── iOS/Athena/              # iOS SwiftUI App
│   ├── Athena.xcodeproj
│   └── Athena/
│
├── macOS/Athena/            # macOS SwiftUI App
│   ├── Athena.xcodeproj
│   └── Athena/
│
├── Athena.xcworkspace/      # Xcode workspace
│
├── ARCHITECTURE.md          # System design
├── BUILD_GUIDE.md           # Detailed build instructions
├── DEVELOPMENT.md           # Development workflow
└── README.md               # This file
```

## 🛠️ Tech Stack

| Layer | Technology |
|-------|------------|
| **UI** | SwiftUI (iOS 16+, macOS 13+) |
| **Embeddings** | BGE-small-en-v1.5 (Core ML, 384-dim) |
| **Image/Video** | MobileCLIP, Vision OCR |
| **Speech** | Speech Recognition (on-device) |
| **Storage** | SQLite (FTS5 + vectors) |
| **Search** | Hybrid: BM25 + cosine similarity |
| **Security** | CryptoKit, Keychain |
| **Inference** | Core ML + Metal (Metal-backed llama.cpp later) |

## 🔒 Privacy-First Architecture

### What Athena Does

✅ Process all documents, images, audio, video locally  
✅ Index with local embeddings (BGE-small)  
✅ Search via local hybrid retrieval (keyword + semantic)  
✅ Integrate with Siri (via App Intents)  
✅ Store everything encrypted at rest  
✅ Audit all data access (privacy log)  

### What Athena Does NOT Do

❌ Send data to cloud  
❌ Use cloud AI  
❌ Collect telemetry  
❌ Require internet  
❌ Upload prompts or documents  

**Rule**: If a feature cannot run completely on-device, it is disabled by default.

## 📱 Features (MVP)

### iOS

- ✅ Personal Context Permission Center (Photos, Calendar, Reminders, Contacts)
- ✅ File + Folder access
- ✅ Chat interface
- ✅ Voice search (speech recognition)
- ✅ Hybrid retrieval (keyword + semantic)
- ✅ Source citations
- ✅ Privacy dashboard
- ✅ Diagnostics export

### macOS

- ✅ Folder watcher (FSEvents)
- ✅ Accordion folder sidebar
- ✅ Dashboard (file counts, index status)
- ✅ Chat interface
- ✅ Voice search
- ✅ Background indexing
- ✅ Privacy audit log
- ✅ Larger local models (future)

## 🔄 Workflow

### Document Indexing

```
1. File added to approved folder
   ↓
2. Multimodal processor (OCR, speech, etc.)
   ↓
3. Text chunking (512 tokens, 50 overlap)
   ↓
4. Local embedding generation (BGE-small)
   ↓
5. Store in SQLite (chunks + embeddings)
   ↓
6. Create FTS5 index
   ↓
7. Ready for search
```

### Search Retrieval

```
1. User query
   ↓
2. Generate query embedding
   ↓
3. Keyword search (SQLite FTS5)
   + Vector search (cosine similarity)
   ↓
4. Rank fusion (combine results)
   ↓
5. Optional: Rerank (cross-encoder)
   ↓
6. Return top-K with citations
```

## 📚 Documentation

- **[ARCHITECTURE.md](./ARCHITECTURE.md)** — System design, modules, data flow
- **[BUILD_GUIDE.md](./BUILD_GUIDE.md)** — Step-by-step build instructions
- **[DEVELOPMENT.md](./DEVELOPMENT.md)** — Development workflow, testing, debugging

## 🧪 Testing

### AthenaCore Unit Tests

```bash
cd AthenaCore
swift test
```

### iOS/macOS Tests

In Xcode:
- Cmd + U (Run tests)
- Cmd + Shift + U (Test Navigator)

## 🚦 Build Status

- ✅ Project scaffold created
- ✅ Swift Package structure ready
- ✅ Core types defined
- ✅ Storage schema prepared
- ⏳ iOS app UI (in progress)
- ⏳ macOS app UI (in progress)
- ⏳ Full-text search (FTS5) integration
- ⏳ Vector search implementation
- ⏳ Multimodal processing pipelines
- ⏳ Core ML embeddings loading

## 🎯 Development Priority

1. **Phase 1**: Core infrastructure
   - SQLite storage with FTS5
   - BGE embeddings Core ML model
   - Hybrid retrieval engine

2. **Phase 2**: Multimodal
   - Vision OCR
   - Speech transcription
   - PDF processing

3. **Phase 3**: iOS UI
   - Permission center
   - Chat interface
   - Voice search

4. **Phase 4**: macOS UI
   - Folder watcher
   - Dashboard
   - File browser

5. **Phase 5**: Advanced
   - Local LLM (llama.cpp)
   - Personal memory
   - Siri integration

## 🔧 Requirements

- macOS 13.0+
- Xcode 15.0+
- Apple Silicon Mac (M1+, or Intel via simulator)
- Swift 5.9+

## 📖 Research Direction

**Paper Title** (Proposed):  
*Athena: Hardware-Adaptive On-Device Personal Intelligence for iOS and macOS*

**Research Questions**:
- Can local RAG work effectively on Apple devices?
- How do iOS and macOS differ for on-device AI?
- What are tradeoffs between privacy, latency, energy, memory, and quality?
- Can Apple Silicon support local personal knowledge assistants?

## 📝 License

TBD

## 🤝 Contributing

This is an academic research project. Contributions welcome via pull requests.

## 📧 Contact

For questions or collaboration, contact the research team.

---

**Made with ❤️ for Apple platforms. Privacy first. Always.**
