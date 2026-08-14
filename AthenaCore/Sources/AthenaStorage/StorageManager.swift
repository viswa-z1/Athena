import Foundation
import SQLite
import AthenaCore

/// Storage manager for all Athena data
/// Handles SQLite database, vector storage, encryption
public class StorageManager {
    public static let shared = StorageManager()
    
    private let db: Connection?
    private let dbPath: String
    
    // MARK: - Initialization
    
    public init(dbPath: String? = nil) {
        let path = dbPath ?? Self.defaultDBPath()
        self.dbPath = path
        
        do {
            self.db = try Connection(path)
            try self.setupSchema()
        } catch {
            print("❌ StorageManager init failed: \(error)")
            self.db = nil
        }
    }
    
    // MARK: - Database Setup
    
    private static func defaultDBPath() -> String {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let docsDir = paths[0]
        return docsDir.appendingPathComponent("athena.db").path
    }
    
    private func setupSchema() throws {
        guard let db = db else { throw StorageError.databaseUnavailable }
        
        // Documents table
        try db.run("""
            CREATE TABLE IF NOT EXISTS documents (
                id TEXT PRIMARY KEY,
                filename TEXT NOT NULL,
                type TEXT NOT NULL,
                path TEXT,
                size INTEGER,
                createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
                updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
                status TEXT DEFAULT 'pending',
                metadata TEXT
            )
        """)
        
        // Chunks table (for text splitting)
        try db.run("""
            CREATE TABLE IF NOT EXISTS chunks (
                id TEXT PRIMARY KEY,
                documentId TEXT NOT NULL,
                chunkIndex INTEGER,
                content TEXT NOT NULL,
                startOffset INTEGER,
                endOffset INTEGER,
                createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (documentId) REFERENCES documents(id)
            )
        """)
        
        // Embeddings table (vector store)
        try db.run("""
            CREATE TABLE IF NOT EXISTS embeddings (
                id TEXT PRIMARY KEY,
                chunkId TEXT NOT NULL,
                embedding BLOB,
                dimension INTEGER,
                model TEXT,
                createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY (chunkId) REFERENCES chunks(id)
            )
        """)
        
        // Search index (FTS5 for full-text search)
        try db.run("""
            CREATE VIRTUAL TABLE IF NOT EXISTS search_index 
            USING fts5(
                chunkId UNINDEXED,
                content,
                sourceFile UNINDEXED
            )
        """)
        
        // Privacy log table
        try db.run("""
            CREATE TABLE IF NOT EXISTS privacy_events (
                id TEXT PRIMARY KEY,
                eventType TEXT,
                details TEXT,
                timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        // Diagnostics table
        try db.run("""
            CREATE TABLE IF NOT EXISTS diagnostics (
                id TEXT PRIMARY KEY,
                queryTime REAL,
                retrievalTime REAL,
                embeddingTime REAL,
                memoryUsed INTEGER,
                timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
            )
        """)
        
        // Create indexes for performance
        try db.run("CREATE INDEX IF NOT EXISTS idx_documents_status ON documents(status)")
        try db.run("CREATE INDEX IF NOT EXISTS idx_chunks_documentId ON chunks(documentId)")
        try db.run("CREATE INDEX IF NOT EXISTS idx_embeddings_chunkId ON embeddings(chunkId)")
    }
    
    // MARK: - Document Management
    
    public func insertDocument(
        id: String,
        filename: String,
        type: DocumentType,
        path: String? = nil,
        size: Int? = nil
    ) throws {
        guard let db = db else { throw StorageError.databaseUnavailable }
        
        let insertDocument = """
            INSERT INTO documents (id, filename, type, path, size, status)
            VALUES (?, ?, ?, ?, ?, 'pending')
        """
        
        try db.run(insertDocument, [id, filename, type.rawValue, path, size])
        
        // Log privacy event
        try logPrivacyEvent(type: "document_added", details: "Document: \(filename)")
    }
    
    public func updateDocumentStatus(_ documentId: String, status: ProcessingStatus) throws {
        guard let db = db else { throw StorageError.databaseUnavailable }
        
        let update = "UPDATE documents SET status = ?, updatedAt = CURRENT_TIMESTAMP WHERE id = ?"
        try db.run(update, status.rawValue, documentId)
    }
    
    public func deleteDocument(_ documentId: String) throws {
        guard let db = db else { throw StorageError.databaseUnavailable }
        
        // Delete embeddings, chunks, then document
        try db.run("DELETE FROM embeddings WHERE chunkId IN (SELECT id FROM chunks WHERE documentId = ?)", documentId)
        try db.run("DELETE FROM chunks WHERE documentId = ?", documentId)
        try db.run("DELETE FROM documents WHERE id = ?", documentId)
        
        try logPrivacyEvent(type: "document_deleted", details: "Document ID: \(documentId)")
    }
    
    // MARK: - Diagnostic Logging
    
    public func logPrivacyEvent(type: String, details: String) throws {
        guard let db = db else { throw StorageError.databaseUnavailable }
        
        let id = UUID().uuidString
        let insert = "INSERT INTO privacy_events (id, eventType, details) VALUES (?, ?, ?)"
        try db.run(insert, id, type, details)
    }
    
    public func logDiagnostics(metrics: PerformanceMetrics) throws {
        guard let db = db else { throw StorageError.databaseUnavailable }
        
        let id = UUID().uuidString
        let insert = """
            INSERT INTO diagnostics (id, queryTime, retrievalTime, embeddingTime, memoryUsed)
            VALUES (?, ?, ?, ?, ?)
        """
        try db.run(insert, id, metrics.queryTime, metrics.retrievalTime, metrics.embeddingTime, metrics.memoryUsed)
    }
    
    // MARK: - Utilities
    
    public func clearAllData() throws {
        guard let db = db else { throw StorageError.databaseUnavailable }
        
        try db.run("DELETE FROM embeddings")
        try db.run("DELETE FROM chunks")
        try db.run("DELETE FROM documents")
        try db.run("DELETE FROM search_index")
        try logPrivacyEvent(type: "data_cleared", details: "All Athena data cleared")
    }
}

// MARK: - Storage Errors

public enum StorageError: Error {
    case databaseUnavailable
    case documentNotFound
    case insertFailed
    case queryFailed
    case deletionFailed
}
