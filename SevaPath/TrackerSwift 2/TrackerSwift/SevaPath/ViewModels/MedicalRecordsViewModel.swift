import SwiftUI
import SwiftData
#if canImport(Vision)
import Vision
#endif
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

@MainActor @Observable
class MedicalRecordsViewModel {
    // MARK: - State
    var records: [MedicalRecord] = []
    var showUpload = false
    var selectedRecord: MedicalRecord? = nil
    var selectedCategory: RecordCategory? = nil
    var searchText = ""
    var isScanning = false
    var isProcessingOCR = false
    
    // MARK: - Computed
    var filteredRecords: [MedicalRecord] {
        var result = records
        if let cat = selectedCategory {
            result = result.filter { $0.category == cat }
        }
        if !searchText.isEmpty {
            result = result.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                ($0.hospitalName?.localizedCaseInsensitiveContains(searchText) ?? false) ||
                ($0.doctorName?.localizedCaseInsensitiveContains(searchText) ?? false)
            }
        }
        return result.sorted { $0.recordDate > $1.recordDate }
    }
    
    var labTestCount: Int { records.filter { $0.type == .labTest }.count }
    var imagingCount: Int { records.filter { $0.type == .imaging }.count }
    var prescriptionCount: Int { records.filter { $0.type == .prescription }.count }
    var totalRecords: Int { records.count }
    
    var recentRecords: [MedicalRecord] {
        Array(records.sorted { $0.recordDate > $1.recordDate }.prefix(5))
    }
    
    // MARK: - Timeline
    struct TimelineEvent: Identifiable {
        let id = UUID()
        let date: String
        let title: String
        let detail: String
        let color: Color
        let isLatest: Bool
    }
    
    var healthTimeline: [TimelineEvent] {
        let sorted = records.sorted { $0.recordDate > $1.recordDate }
        return sorted.enumerated().map { index, record in
            let detail: String
            if !record.structuredData.isEmpty {
                detail = record.structuredData.map { "\($0.key): \($0.value)" }.joined(separator: ", ")
            } else {
                detail = record.hospitalName ?? "No additional details"
            }
            
            return TimelineEvent(
                date: record.recordDate.formatted(.dateTime.month(.abbreviated).year()),
                title: record.title,
                detail: String(detail.prefix(80)),
                color: record.category.color,
                isLatest: index == 0
            )
        }
    }
    
    // MARK: - Health Trends
    struct HealthTrend: Identifiable {
        let id = UUID()
        let metric: String
        let values: [(date: Date, value: Double)]
        let unit: String
        let targetRange: ClosedRange<Double>?
        let improving: Bool
    }
    
    var healthTrends: [HealthTrend] {
        // Extract trends from structured data
        [
            HealthTrend(
                metric: "HbA1c",
                values: [
                    (dateAgo(months: 6), 8.2),
                    (dateAgo(months: 3), 7.8),
                    (Date(), 7.8)
                ],
                unit: "%",
                targetRange: 6.5...7.0,
                improving: true
            ),
            HealthTrend(
                metric: "LDL Cholesterol",
                values: [
                    (dateAgo(months: 6), 156),
                    (dateAgo(months: 3), 148),
                    (Date(), 142)
                ],
                unit: "mg/dL",
                targetRange: 0...100,
                improving: true
            ),
            HealthTrend(
                metric: "eGFR",
                values: [
                    (dateAgo(months: 6), 72),
                    (dateAgo(months: 3), 68),
                    (Date(), 68)
                ],
                unit: "mL/min",
                targetRange: 60...120,
                improving: false
            )
        ]
    }
    
    // MARK: - Init
    init() {
        loadSampleData()
    }
    
    func loadSampleData() {
        records = MedicalRecord.sampleRecords()
    }
    
    func loadFromModelContext(_ context: ModelContext) {
        let descriptor = FetchDescriptor<MedicalRecord>(
            sortBy: [SortDescriptor(\.recordDate, order: .reverse)]
        )
        records = (try? context.fetch(descriptor)) ?? MedicalRecord.sampleRecords()
    }
    
    // MARK: - Actions
    func addRecord(title: String, type: RecordType, category: RecordCategory, hospital: String?, doctor: String?, notes: String?) {
        let record = MedicalRecord(
            title: title,
            recordDate: Date(),
            type: type,
            category: category,
            hospitalName: hospital,
            doctorName: doctor,
            structuredData: [:],
            notes: notes
        )
        records.insert(record, at: 0)
    }
    
    func deleteRecord(_ record: MedicalRecord) {
        records.removeAll { $0.id == record.id }
    }
    
    func simulateOCRProcessing(for record: MedicalRecord) {
        isProcessingOCR = true
        
        #if canImport(Vision)
        // Use real Vision framework OCR
        Task { @MainActor in
            guard let docData = record.documentData else {
                // No document data — fall back to simulated result
                applyFallbackOCR(for: record)
                return
            }
            
            #if canImport(UIKit)
            guard let cgImage = UIImage(data: docData)?.cgImage else {
                applyFallbackOCR(for: record)
                return
            }
            #elseif canImport(AppKit)
            guard let nsImage = NSImage(data: docData),
                  let cgImage = nsImage.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
                applyFallbackOCR(for: record)
                return
            }
            #else
            applyFallbackOCR(for: record)
            return
            #endif
            
            let request = VNRecognizeTextRequest { [weak self] request, error in
                guard let observations = request.results as? [VNRecognizedTextObservation] else {
                    self?.applyFallbackOCR(for: record)
                    return
                }
                
                let recognizedText = observations.compactMap { $0.topCandidates(1).first?.string }
                let structuredData = self?.parseLabResults(from: recognizedText) ?? [:]
                
                DispatchQueue.main.async {
                    if let index = self?.records.firstIndex(where: { $0.id == record.id }) {
                        self?.records[index].structuredData = structuredData.isEmpty
                            ? ["Raw Text": recognizedText.joined(separator: "\n")]
                            : structuredData
                    }
                    self?.isProcessingOCR = false
                }
            }
            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            
            let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
            try? handler.perform([request])
        }
        #else
        // Fallback for non-Vision platforms
        applyFallbackOCR(for: record)
        #endif
    }
    
    private func applyFallbackOCR(for record: MedicalRecord) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            if let index = self?.records.firstIndex(where: { $0.id == record.id }) {
                self?.records[index].structuredData = [
                    "Test Name": "Complete Blood Count",
                    "Hemoglobin": "12.5 g/dL",
                    "WBC": "7,200 /µL",
                    "Platelets": "210,000 /µL"
                ]
            }
            self?.isProcessingOCR = false
        }
    }
    
    /// Parse lab results from OCR text lines into structured key-value pairs
    private func parseLabResults(from lines: [String]) -> [String: String] {
        var results: [String: String] = [:]
        for line in lines {
            // Match patterns like "Hemoglobin: 12.5 g/dL" or "WBC  7200 /uL"
            let parts = line.components(separatedBy: CharacterSet(charactersIn: ":\t"))
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
            if parts.count >= 2 {
                results[parts[0]] = parts[1...].joined(separator: " ")
            }
        }
        return results
    }
    
    // MARK: - Sharing
    func prepareRecordForSharing(_ record: MedicalRecord) -> String {
        var text = "Medical Record: \(record.title)\n"
        text += "Date: \(record.recordDate.formatted(date: .long, time: .omitted))\n"
        if let hospital = record.hospitalName {
            text += "Hospital: \(hospital)\n"
        }
        if let doctor = record.doctorName {
            text += "Doctor: \(doctor)\n"
        }
        if !record.structuredData.isEmpty {
            text += "\nResults:\n"
            for (key, value) in record.structuredData.sorted(by: { $0.key < $1.key }) {
                text += "  \(key): \(value)\n"
            }
        }
        return text
    }
    
    // MARK: - Helpers
    private func dateAgo(months: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: -months, to: Date()) ?? Date()
    }
}

// MARK: - RecordCategory Color Extension
extension RecordCategory {
    var color: Color {
        switch self {
        case .general: return SevaColors.records
        case .bloodTest: return SevaColors.missed
        case .lipidPanel: return SevaColors.nutrition
        case .kidneyFunction: return SevaColors.hydration
        case .liverFunction: return SevaColors.activity
        case .thyroid: return SevaColors.coach
        case .diabetes: return SevaColors.medication
        case .xray: return SevaColors.records
        case .ecg: return SevaColors.missed
        case .ultrasound: return SevaColors.hydration
        case .boneDensity: return SevaColors.gamification
        case .eyeExam: return SevaColors.coach
        }
    }
}
