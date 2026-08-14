import Foundation

/// Core types and enums for Athena

// MARK: - Document Types

/// Supported document types in Athena
public enum DocumentType: String, Codable {
    case text = "text"
    case pdf = "pdf"
    case image = "image"
    case audio = "audio"
    case video = "video"
    case note = "note"
    case contact = "contact"
    case reminder = "reminder"
    case event = "event"
    
    public var extensions: [String] {
        switch self {
        case .text:
            return ["txt", "md", "markdown"]
        case .pdf:
            return ["pdf"]
        case .image:
            return ["jpg", "jpeg", "png", "heic", "tiff", "gif"]
        case .audio:
            return ["m4a", "mp3", "wav", "m4b"]
        case .video:
            return ["mp4", "mov", "m4v", "mkv"]
        case .note:
            return ["note"]
        case .contact:
            return ["vcf", "contact"]
        case .reminder:
            return ["reminder"]
        case .event:
            return ["ics", "event"]
        }
    }
}

// MARK: - Privacy & Permissions

/// Privacy-related enums
public enum PrivacyLevel: Int, Codable {
    case none = 0
    case local = 1
    case encrypted = 2
}

public enum AccessLevel: String, Codable {
    case none
    case approved
    case monitoring
    case denied
}

// MARK: - Search & Retrieval

/// Retrieval mode for search
public enum RetrievalMode: String, Codable {
    case keywordOnly = "keyword"
    case vectorOnly = "vector"
    case hybrid = "hybrid"
    case withReranking = "reranking"
}

/// Query result from retrieval
public struct SearchResult: Codable {
    public let documentID: String
    public let sourceFile: String
    public let content: String
    public let relevanceScore: Float
    public let embedding: [Float]?
    public let metadata: [String: String]
    public let chunk: Int
    public let timestamp: Date
    
    public init(
        documentID: String,
        sourceFile: String,
        content: String,
        relevanceScore: Float,
        embedding: [Float]? = nil,
        metadata: [String: String] = [:],
        chunk: Int = 0,
        timestamp: Date = Date()
    ) {
        self.documentID = documentID
        self.sourceFile = sourceFile
        self.content = content
        self.relevanceScore = relevanceScore
        self.embedding = embedding
        self.metadata = metadata
        self.chunk = chunk
        self.timestamp = timestamp
    }
}

// MARK: - Processing Status

/// Status of document processing
public enum ProcessingStatus: String, Codable {
    case pending = "pending"
    case processing = "processing"
    case indexed = "indexed"
    case failed = "failed"
    case removed = "removed"
}

/// Processing result with metadata
public struct ProcessingResult: Codable {
    public let documentID: String
    public let status: ProcessingStatus
    public let chunksCreated: Int
    public let embeddingsCreated: Int
    public let error: String?
    public let processingTime: TimeInterval
    
    public init(
        documentID: String,
        status: ProcessingStatus,
        chunksCreated: Int = 0,
        embeddingsCreated: Int = 0,
        error: String? = nil,
        processingTime: TimeInterval = 0
    ) {
        self.documentID = documentID
        self.status = status
        self.chunksCreated = chunksCreated
        self.embeddingsCreated = embeddingsCreated
        self.error = error
        self.processingTime = processingTime
    }
}

// MARK: - Diagnostics

/// Performance metrics
public struct PerformanceMetrics: Codable {
    public let queryTime: TimeInterval
    public let retrievalTime: TimeInterval
    public let embeddingTime: TimeInterval
    public let memoryUsed: UInt64
    public let timestamp: Date
    
    public init(
        queryTime: TimeInterval = 0,
        retrievalTime: TimeInterval = 0,
        embeddingTime: TimeInterval = 0,
        memoryUsed: UInt64 = 0,
        timestamp: Date = Date()
    ) {
        self.queryTime = queryTime
        self.retrievalTime = retrievalTime
        self.embeddingTime = embeddingTime
        self.memoryUsed = memoryUsed
        self.timestamp = timestamp
    }
}

// MARK: - Configuration

/// Athena configuration
public struct AthenaConfig: Codable {
    public var privacyLevel: PrivacyLevel
    public var retrievalMode: RetrievalMode
    public var enableCloudAI: Bool
    public var enableDiagnostics: Bool
    public var maxLocalModel: String?
    public var chunkSize: Int
    public var vectorDimension: Int
    public var topK: Int
    
    public init(
        privacyLevel: PrivacyLevel = .encrypted,
        retrievalMode: RetrievalMode = .hybrid,
        enableCloudAI: Bool = false,
        enableDiagnostics: Bool = true,
        maxLocalModel: String? = nil,
        chunkSize: Int = 512,
        vectorDimension: Int = 384,
        topK: Int = 5
    ) {
        self.privacyLevel = privacyLevel
        self.retrievalMode = retrievalMode
        self.enableCloudAI = enableCloudAI
        self.enableDiagnostics = enableDiagnostics
        self.maxLocalModel = maxLocalModel
        self.chunkSize = chunkSize
        self.vectorDimension = vectorDimension
        self.topK = topK
    }
}
