# Athena Architecture

Comprehensive architecture and design documentation for the Athena project.

## System Overview

```
┌─────────────────────────────────────────────────────────┐
│                    iOS / macOS App                      │
│  (SwiftUI UI, Voice Search, Chat, Permissions UI)      │
└────────────────────┬────────────────────────────────────┘
                     │
         ┌───────────▼───────────┐
         │   Shared Swift Package│
         │      AthenaCore       │
         └───────────┬───────────┘
                     │
    ┌────────────────┼────────────────┐
    │                │                │
    │                │                │
┌───▼────┐  ┌───────▼──────┐  ┌──────▼──────┐
│Storage │  │  Embeddings  │  │  Multimodal │
│Manager │  │   Manager    │  │ Processor   │
└────┬───┘  └───────┬──────┘  └──────┬──────┘
     │              │                │
     │        ┌─────▼────────┐       │
     │        │ Retrieval    │       │
     │        │ Engine       │       │
     │        │ (Hybrid)     │       │
     │        └─────┬────────┘       │
     │              │                │
     └──────────────┼────────────────┘
                    │
        ┌───────────▼────────────┐
        │   Local Data Store     │
        │ SQLite + Vectors       │
        │ Encrypted at Rest      │
        └────────────────────────┘
```

## Module Breakdown

### 1. AthenaCore

**Purpose**: Core types, protocols, and shared functionality

**Components**:
- `Types.swift` — Document types, enums, result structures
- `Athena.swift` — Main entry point, configuration
- `Protocols.swift` — (Future) Common interfaces

**Responsibilities**:
- Define domain types
- Configuration management
- Privacy rules enforcement
- Metrics collection

### 2. AthenaStorage

**Purpose**: Persistent data storage with privacy and encryption

**Components**:
- `StorageManager.swift` — SQLite database management
- `EncryptionManager.swift` — (Future) On-device encryption
- `Schema.swift` — (Future) Database schema definitions

**Database Schema**:

```sql
-- Documents table
documents (
    id TEXT PRIMARY KEY,
    filename TEXT,
    type TEXT,
    path TEXT,
    size INTEGER,
    status TEXT,           -- pending, processing, indexed, failed
    createdAt DATETIME,
    updatedAt DATETIME,
    metadata TEXT
)

-- Text chunks
chunks (
    id TEXT PRIMARY KEY,
    documentId TEXT,
    chunkIndex INTEGER,
    content TEXT,
    startOffset INTEGER,
    endOffset INTEGER
)

-- Vector embeddings
embeddings (
    id TEXT PRIMARY KEY,
    chunkId TEXT,
    embedding BLOB,        -- Float16 or Float32 array
    dimension INTEGER,
    model TEXT
)

-- Full-text search (FTS5)
search_index USING fts5 (
    chunkId UNINDEXED,
    content,
    sourceFile UNINDEXED
)

-- Privacy audit log
privacy_events (
    id TEXT PRIMARY KEY,
    eventType TEXT,
    details TEXT,
    timestamp DATETIME
)

-- Performance diagnostics
diagnostics (
    id TEXT PRIMARY KEY,
    queryTime REAL,
    retrievalTime REAL,
    embeddingTime REAL,
    memoryUsed INTEGER,
    timestamp DATETIME
)
```

### 3. AthenaEmbeddings

**Purpose**: Local embedding generation using Core ML

**Models**:
- **Text Embeddings**: BGE-small-en-v1.5 (384-dim)
- **Image/Video Embeddings**: MobileCLIP-S1/S2 (512-dim)

**Components**:
- `EmbeddingManager.swift` — Core ML model management
- `EmbeddingCache.swift` — In-memory cache for frequent queries
- `Normalization.swift` — (Future) Vector normalization utilities

**Operations**:
- Load Core ML models
- Generate embeddings (single/batch)
- Normalize vectors
- Cache embeddings
- Compute similarity scores

### 4. AthenaRetrieval

**Purpose**: Hybrid search combining keyword and semantic retrieval

**Components**:
- `HybridRetrieval.swift` — Main retrieval engine
- `Reranker.swift` — (Future) Cross-encoder reranking
- `QueryExpander.swift` — (Future) Query expansion

**Retrieval Modes**:
1. **Keyword-Only** — SQLite FTS5 (fast, low accuracy)
2. **Vector-Only** — Cosine similarity on embeddings (semantic, slower)
3. **Hybrid** — Combine both with rank fusion
4. **With Reranking** — Hybrid + cross-encoder reranking (best quality, slowest)

**Rank Fusion Algorithm** (Reciprocal Rank Fusion):
```
score(d) = Σ 1 / (k + rank(d))
where k = 60 (constant)
```

### 5. AthenaMultimodal

**Purpose**: Process diverse content types to text for indexing

**Components**:
- `OCRProcessor.swift` — Vision framework OCR
- `AudioProcessor.swift` — Speech transcription
- `VideoProcessor.swift` — Keyframe extraction
- `Chunker.swift` — Text/media chunking

**Supported Types**:
- **Text**: Plain text, Markdown
- **PDFs**: Text extraction with layout preservation
- **Images**: JPEG, PNG, HEIC, TIFF (Vision OCR)
- **Audio**: M4A, MP3, WAV (Speech Recognition)
- **Video**: MP4, MOV, M4V (extract audio + keyframes)
- **Apple Apps**: Photos, Calendar, Reminders, Contacts (via Share Extension, App Intents)

**Processing Pipeline**:
```
Raw Input
    │
    ├─→ Document Type Detection
    │
    ├─→ Format-Specific Processing
    │   ├─ Text: Direct
    │   ├─ PDF: PDFKit → OCR if needed
    │   ├─ Image: Vision → OCR
    │   ├─ Audio: Speech Recognition
    │   └─ Video: Extract audio + keyframes → Process
    │
    ├─→ Chunking (512 tokens, 50 token overlap)
    │
    ├─→ Embedding Generation
    │
    └─→ Store in SQLite + Vector Index
```

## Data Flow

### Indexing

```
1. File Added to Monitored Folder
   │
   ├─→ FileWatch Agent detects change
   │
2. Document Import
   │
   ├─→ Create unique document ID
   ├─→ Store metadata in SQLite
   ├─→ Set status = "pending"
   │
3. Content Extraction
   │
   ├─→ Multimodal Processor extracts text
   ├─→ Handle errors, fallback to filename
   │
4. Chunking
   │
   ├─→ Split text into overlapping chunks
   ├─→ Store chunks in SQLite
   │
5. Embedding Generation
   │
   ├─→ Batch embed chunks
   ├─→ Normalize embeddings
   ├─→ Store as Float16 to save space
   │
6. Indexing
   │
   ├─→ Create FTS5 index entries
   ├─→ Update vector index
   ├─→ Set status = "indexed"
   │
7. Logging
   └─→ Log privacy event, timing metrics
```

### Retrieval / Search

```
1. User Query
   │
   ├─→ "What are the privacy features?"
   │
2. Query Preprocessing
   │
   ├─→ Normalize (lowercase, tokenize)
   ├─→ Optional: Query expansion
   │
3. Hybrid Search
   │
   ├─→ Parallel:
   │   ├─ Keyword Search (FTS5 BM25)
   │   └─ Vector Search (embed query, cosine similarity)
   │
4. Rank Fusion
   │
   ├─→ Combine results with reciprocal rank fusion
   │
5. Optional: Reranking
   │
   ├─→ Cross-encoder reranking (MiniLM)
   ├─→ Sort by reranker scores
   │
6. Result Assembly
   │
   ├─→ Gather full context (chunks + metadata)
   ├─→ Add citations (source files)
   ├─→ Compute relevance scores
   │
7. Return to UI
   └─→ Top-K results displayed
```

### Generation (Future)

```
1. User Asks Question
   │
   ├─→ Retrieve context (via hybrid search)
   │
2. Prompt Construction
   │
   ├─→ Template: "Context: {chunks}\n\nQuestion: {query}"
   │
3. Local LLM Inference
   │
   ├─→ Use llama.cpp with Metal acceleration
   ├─→ Stream tokens to UI
   │
4. Citation Generation
   │
   ├─→ Parse source references
   ├─→ Return with document references
   │
5. Logging
   └─→ Metrics, diagnostics
```

## Privacy & Security

### Privacy-First Design

**Rule**: If a feature cannot run completely on-device, it is disabled by default.

**Storage Security**:
- All data encrypted at rest (CryptoKit)
- Private keys in Keychain
- No cloud sync without explicit opt-in

**Data Minimization**:
- Only index user-approved documents
- Only access approved Apple app contexts
- Automatic document cleanup (no retention)

**Audit Trail**:
- Privacy events logged locally
- Queryable via privacy dashboard
- Exportable for transparency

### Cloud Parity Mode (Disabled by Default)

If user explicitly enables optional cloud features:
- ✅ Cloud OCR (e.g., Google Cloud Vision)
- ✅ Cloud embeddings (e.g., OpenAI embeddings)
- ✅ Cloud LLM (e.g., OpenAI, Claude)

**Requirements**:
- Explicit per-feature opt-in
- User-provided API keys (no Athena account)
- Feature flags in config
- Clear UI indicator (cloud badge)
- Can disable anytime

## Performance Optimization

### iOS Optimization Modes

**Ultra Fast** (Low Power, Restrictions):
- Keyword search only
- No embedding generation
- No reranking
- <100ms response time

**Balanced** (Default):
- Hybrid search (FTS5 + vectors)
- Lightweight embeddings (Float16)
- Optional reranking
- <500ms response time

**Deep Reasoning**:
- Full reranking
- Higher precision embeddings
- Longer context window
- <2s response time

**Charging Mode**:
- Background indexing enabled
- Heavy audio/video processing
- Large batch embedding jobs

### Memory Management

- Vector index uses Float16 (2 bytes/dim vs 4)
- Embedding cache limited to 1000 recent queries
- Streaming text processing (no full document in memory)
- LRU eviction for cache

### Caching

- Query embedding cache (1000 entries)
- Result cache (100 queries, 5-min TTL)
- Model cache (Core ML models)

## Testing Strategy

### Unit Tests

- AthenaCore type validation
- AthenaStorage CRUD operations
- AthenaEmbeddings similarity metrics
- AthenaRetrieval ranking algorithms
- AthenaMultimodal chunking

### Integration Tests

- End-to-end indexing pipeline
- Search with real documents
- Reranking with real models
- Permission framework behavior

### Performance Tests

- Indexing throughput (docs/sec)
- Query latency (p50, p95)
- Memory usage (peak, average)
- Battery impact

### Privacy Tests

- No cloud requests in offline mode
- Encryption validation
- Privacy event logging

## API Surface (Public)

### AthenaCore

```swift
Athena.initialize(environment: .production)
let config = AthenaConfig()
```

### AthenaStorage

```swift
let storage = StorageManager.shared
try storage.insertDocument(id:, filename:, type:)
try storage.updateDocumentStatus(_, status:)
try storage.deleteDocument(_)
```

### AthenaEmbeddings

```swift
let embedder = EmbeddingManager.shared
let embedding = try await embedder.embed(text:)
let embeddings = try await embedder.embedBatch(_:)
```

### AthenaRetrieval

```swift
let retrieval = HybridRetrieval()
let results = try await retrieval.search(query:, topK:, mode:)
```

### AthenaMultimodal

```swift
let processor = MultimodalProcessor()
let text = try await processor.extractTextFromImage(_:)
let chunks = processor.chunkText(_:, chunkSize:, overlap:)
```

## Future Enhancements

1. **Local LLM** — llama.cpp integration for response generation
2. **Personal Memory** — Long-term user preference learning
3. **Siri Integration** — App Intents for voice commands
4. **Sync** — Encrypted cross-device sync (iCloud)
5. **Multi-Agent** — Specialized agents for different tasks
6. **Graph Database** — Knowledge graph for better retrieval
