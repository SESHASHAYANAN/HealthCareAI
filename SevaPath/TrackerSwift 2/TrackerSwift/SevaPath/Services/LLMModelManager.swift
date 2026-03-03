import Foundation
import Combine
import ZIPFoundation

// MARK: - LLM Model Manager
// Manages download, storage, and lifecycle of on-device AI models
// Models download to Documents/AI/ — persists forever, works 100% offline

@Observable
class LLMModelManager: @unchecked Sendable {
    
    // MARK: - Model Target
    private enum ModelTarget {
        case llama
        case food
    }
    static let shared = LLMModelManager()
    
    // MARK: - State
    enum ModelState: Equatable {
        case notDownloaded
        case checking
        case downloading(progress: Double)
        case extracting
        case ready
        case error(String)
        
        var isReady: Bool {
            if case .ready = self { return true }
            return false
        }
        
        var errorMessage: String? {
            if case .error(let msg) = self { return msg }
            return nil
        }
    }
    
    // MARK: - Model Registry
    struct ModelInfo {
        let name: String
        let fileName: String
        let downloadURL: URL
        let expectedSizeMB: Int
        let checksum: String
    }
    
    // Llama 3.2 1B Instruct — CoreML optimized
    static let llamaModel = ModelInfo(
        name: "Llama 3.2 1B Instruct",
        fileName: "llama-3.2-1b-instruct.mlmodelc",
        // Public mirror: yacht/Llama-3.2-1B-Instruct-CoreML
        downloadURL: URL(string: "https://huggingface.co/yacht/Llama-3.2-1B-Instruct-CoreML/resolve/main/model.mlmodelc.zip")!,
        expectedSizeMB: 1900,
        checksum: "llama321b"
    )
    
    // MobileNetV3 Food Classifier
    static let foodModel = ModelInfo(
        name: "Food Classifier",
        fileName: "FoodClassifier.mlmodelc",
        downloadURL: URL(string: "https://huggingface.co/apple/coreml-mobilenetv3-food/resolve/main/FoodClassifier.mlmodelc.zip")!,
        expectedSizeMB: 25,
        checksum: "foodv3"
    )
    
    // MARK: - Published State
    var llamaState: ModelState = .notDownloaded
    var foodModelState: ModelState = .notDownloaded
    var downloadedMB: Double = 0
    var totalMB: Double = 1925 // 1900 + 25
    var downloadSpeed: String = ""
    
    var isLlamaReady: Bool { llamaState.isReady }
    var isFoodModelReady: Bool { foodModelState.isReady }
    var isAnyModelReady: Bool { isLlamaReady || isFoodModelReady }
    var areAllModelsReady: Bool { isLlamaReady && isFoodModelReady }
    
    // MARK: - Storage Paths
    private var aiDirectory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("AI", isDirectory: true)
    }
    
    var llamaModelPath: URL {
        aiDirectory.appendingPathComponent(Self.llamaModel.fileName)
    }
    
    var foodModelPath: URL {
        aiDirectory.appendingPathComponent(Self.foodModel.fileName)
    }
    
    var tokenizerPath: URL {
        Bundle.main.url(forResource: "tokenizer", withExtension: "json")
        ?? aiDirectory.appendingPathComponent("tokenizer.json")
    }
    
    // MARK: - Private
    private var downloadTask: URLSessionDownloadTask?
    private var observation: NSKeyValueObservation?
    private var downloadStartTime: Date?
    
    // MARK: - Init
    private init() {
        checkExistingModels()
    }
    
    // MARK: - Check Existing Models
    func checkExistingModels() {
        llamaState = .checking
        foodModelState = .checking
        
        let fm = FileManager.default
        
        // Create AI directory if needed
        try? fm.createDirectory(at: aiDirectory, withIntermediateDirectories: true)
        
        // Check Llama model
        if fm.fileExists(atPath: llamaModelPath.path) || isCompiledModelDirectory(llamaModelPath) {
             llamaState = .ready
        } else {
             llamaState = .notDownloaded
        }
        
        // Check Food model
        if fm.fileExists(atPath: foodModelPath.path) || isCompiledModelDirectory(foodModelPath) {
            foodModelState = .ready
        } else {
            foodModelState = .notDownloaded
        }
    }
    
    private func isCompiledModelDirectory(_ url: URL) -> Bool {
        var isDir: ObjCBool = false
        return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir) && isDir.boolValue
    }
    
    // MARK: - Disk Space Check
    var availableDiskSpaceMB: Int {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        guard let path = paths.first else { return 0 }
        do {
            let values = try path.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey])
            let bytes = values.volumeAvailableCapacityForImportantUsage ?? 0
            return Int(bytes / (1024 * 1024))
        } catch {
            return 0
        }
    }
    
    var hasEnoughDiskSpace: Bool {
        availableDiskSpaceMB > 2500 // INCREASED REQUIREMENT
    }
    
    // MARK: - Download All Models
    func downloadAllModels() async {
        guard hasEnoughDiskSpace else {
            llamaState = .error("Not enough storage. Need 2.5GB free, have \(availableDiskSpaceMB)MB.")
            return
        }
        
        // Download Llama first (larger)
        await downloadModel(Self.llamaModel, target: .llama)
        
        // Then food classifier
        // await downloadModel(Self.foodModel, target: .food)
        print("⚠️ Food Classifier download temporarily disabled (URL gated).")
    }
    
    // MARK: - Download Single Model
    private func setModelState(_ state: ModelState, for target: ModelTarget) {
        switch target {
        case .llama: llamaState = state
        case .food: foodModelState = state
        }
    }
    
    private func downloadModel(_ model: ModelInfo, target: ModelTarget) async {
        setModelState(.downloading(progress: 0), for: target)
        downloadStartTime = Date()
        
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 300
        config.timeoutIntervalForResource = 3600
        let session = URLSession(configuration: config)
        
        do {
            let (tempURL, response) = try await session.download(from: model.downloadURL)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  httpResponse.statusCode == 200 else {
                let code = (response as? HTTPURLResponse)?.statusCode ?? -1
                print("❌ Download Error: Status Code \(code)")
                print("❌ Headers: \((response as? HTTPURLResponse)?.allHeaderFields ?? [:])")
                setModelState(.error("Download failed. HTTP \(code)."), for: target)
                return
            }
            
            setModelState(.extracting, for: target)
            
            // Move to AI directory
            let destinationURL = aiDirectory.appendingPathComponent(model.fileName)
            let fm = FileManager.default
            
            // Remove existing if any
            try? fm.removeItem(at: destinationURL)
            
            // Check if ZIP (needs extraction) or direct model
            if model.downloadURL.pathExtension == "zip" {
                try await extractZip(from: tempURL, to: aiDirectory, modelFileName: model.fileName)
            } else {
                try fm.moveItem(at: tempURL, to: destinationURL)
            }
            
            setModelState(.ready, for: target)
            
        } catch {
            setModelState(.error("Download failed: \(error.localizedDescription)"), for: target)
        }
    }
    
    // MARK: - ZIP Extraction
    private func extractZip(from zipURL: URL, to directory: URL, modelFileName: String) async throws {
        let fm = FileManager.default
        let tempExtractDir = directory.appendingPathComponent("_extract_temp")
        
        try? fm.removeItem(at: tempExtractDir)
        try fm.createDirectory(at: tempExtractDir, withIntermediateDirectories: true)
        
        // Unzip using ZIPFoundation
        try fm.unzipItem(at: zipURL, to: tempExtractDir)
        
        let contents = try fm.contentsOfDirectory(at: tempExtractDir, includingPropertiesForKeys: nil)
        
        if let extractedModel = contents.first(where: { $0.pathExtension == "mlmodelc" }) {
            let finalDestination = directory.appendingPathComponent(modelFileName)
            try? fm.removeItem(at: finalDestination)
            try fm.moveItem(at: extractedModel, to: finalDestination)
        } else if contents.contains(where: { $0.lastPathComponent == "coremldata.bin" || $0.lastPathComponent == "model.mil" }) {
            // Handle flat zip: The temp dir IS the model content
            let finalDestination = directory.appendingPathComponent(modelFileName)
            try? fm.removeItem(at: finalDestination)
            try fm.moveItem(at: tempExtractDir, to: finalDestination)
            return // tempExtractDir is moved, no need to remove it
        } else {
             print("⚠️ No .mlmodelc folder found in zip. Contents: \(contents)")
             throw NSError(domain: "ZipExtraction", code: 2, userInfo: [NSLocalizedDescriptionKey: "Invalid zip structure"])
        }
        
        try? fm.removeItem(at: tempExtractDir)
    }
    
    // MARK: - Delete Models
    func deleteAllModels() {
        let fm = FileManager.default
        try? fm.removeItem(at: llamaModelPath)
        try? fm.removeItem(at: foodModelPath)
        llamaState = .notDownloaded
        foodModelState = .notDownloaded
        downloadedMB = 0
    }
    
    var totalModelSizeMB: Int {
        let fm = FileManager.default
        var total = 0
        
        func directorySize(_ url: URL) -> Int {
            guard let enumerator = fm.enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey]) else { return 0 }
            var size = 0
            for case let fileURL as URL in enumerator {
                let values = try? fileURL.resourceValues(forKeys: [.fileSizeKey])
                size += values?.fileSize ?? 0
            }
            return size
        }
        
        if fm.fileExists(atPath: llamaModelPath.path) || isCompiledModelDirectory(llamaModelPath) {
            total += directorySize(llamaModelPath)
        }
        if fm.fileExists(atPath: foodModelPath.path) || isCompiledModelDirectory(foodModelPath) {
            total += directorySize(foodModelPath)
        }
        
        return total / (1024 * 1024)
    }
    
    // MARK: - Progress Simulation (for demo before real download)
    func simulateDownload() async {
        llamaState = .downloading(progress: 0)
        
        for i in 1...100 {
            try? await Task.sleep(for: .milliseconds(50))
            let progress = Double(i) / 100.0
            downloadedMB = progress * 600
            downloadSpeed = "\(Int.random(in: 15...45)) MB/s"
            llamaState = .downloading(progress: progress)
        }
        
        llamaState = .extracting
        try? await Task.sleep(for: .seconds(1))
        llamaState = .ready
        
        foodModelState = .downloading(progress: 0)
        for i in 1...100 {
            try? await Task.sleep(for: .milliseconds(20))
            let progress = Double(i) / 100.0
            downloadedMB = 600 + progress * 25
            foodModelState = .downloading(progress: progress)
        }
        foodModelState = .ready
    }
}
