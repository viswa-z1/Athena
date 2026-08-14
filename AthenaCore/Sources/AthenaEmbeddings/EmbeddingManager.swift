import Foundation
import CoreML
import AthenaCore

/// Embedding manager for BGE-small embeddings
/// Handles Core ML model loading and embedding generation
public class EmbeddingManager {
    public static let shared = EmbeddingManager()
    
    // MARK: - Properties
    
    private var model: MLModel?
    public let dimension: Int = 384
    public let modelName = "BGESmallEnV1_5"
    
    // MARK: - Initialization
    
    public init() {
        loadModel()
    }
    
    // MARK: - Model Loading
    
    private func loadModel() {
        // Try to load Core ML model
        // BGE-small produces 384-dimensional embeddings
        
        // For now, placeholder - actual model will be added during development
        // This will be a quantized Core ML conversion of BGE-small-en-v1.5
        
        print("📊 EmbeddingManager initialized (dimension: \(dimension))")
    }
    
    // MARK: - Embedding Generation
    
    /// Generate embedding for text
    public func embed(text: String) async throws -> [Float] {
        // Placeholder: returns mock embedding for now
        // Will be replaced with actual Core ML inference
        
        let mockEmbedding = Array(repeating: Float.random(in: -1.0...1.0), count: dimension)
        return mockEmbedding
    }
    
    /// Generate embeddings for multiple texts (batch)
    public func embedBatch(_ texts: [String]) async throws -> [[Float]] {
        var embeddings: [[Float]] = []
        for text in texts {
            let embedding = try await embed(text: text)
            embeddings.append(embedding)
        }
        return embeddings
    }
    
    /// Normalize embedding to unit length
    public static func normalize(_ embedding: [Float]) -> [Float] {
        let magnitude = sqrt(embedding.reduce(0) { $0 + $1 * $1 })
        guard magnitude > 0 else { return embedding }
        return embedding.map { $0 / magnitude }
    }
    
    /// Compute cosine similarity between two embeddings
    public static func cosineSimilarity(_ a: [Float], _ b: [Float]) -> Float {
        guard a.count == b.count else { return 0 }
        
        var dotProduct: Float = 0
        for i in 0..<a.count {
            dotProduct += a[i] * b[i]
        }
        
        return dotProduct
    }
}

// MARK: - Embedding Cache

/// Simple in-memory embedding cache to avoid redundant computations
public class EmbeddingCache {
    private var cache: [String: [Float]] = [:]
    private let queue = DispatchQueue(label: "com.athena.embedding-cache")
    
    public func get(_ key: String) -> [Float]? {
        queue.sync {
            cache[key]
        }
    }
    
    public func set(_ key: String, embedding: [Float]) {
        queue.async(flags: .barrier) {
            self.cache[key] = embedding
        }
    }
    
    public func clear() {
        queue.async(flags: .barrier) {
            self.cache.removeAll()
        }
    }
    
    public var count: Int {
        queue.sync {
            cache.count
        }
    }
}
