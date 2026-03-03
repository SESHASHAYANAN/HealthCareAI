import Foundation
import SwiftData

@Model
class MedicalRecord {
    var id: UUID
    var uploadDate: Date
    var recordDate: Date
    var typeRaw: String
    var categoryRaw: String
    var documentData: Data?
    var thumbnailData: Data?
    var extractedText: String?
    var structuredData: [String: String]
    var hospitalName: String?
    var doctorName: String?
    var notes: String?
    var sharedWith: [String]
    var title: String
    
    var type: RecordType {
        get { RecordType(rawValue: typeRaw) ?? .labTest }
        set { typeRaw = newValue.rawValue }
    }
    
    var category: RecordCategory {
        get { RecordCategory(rawValue: categoryRaw) ?? .general }
        set { categoryRaw = newValue.rawValue }
    }
    
    init(
        title: String,
        recordDate: Date,
        type: RecordType,
        category: RecordCategory = .general,
        hospitalName: String? = nil,
        doctorName: String? = nil,
        structuredData: [String: String] = [:],
        notes: String? = nil
    ) {
        self.id = UUID()
        self.title = title
        self.uploadDate = Date()
        self.recordDate = recordDate
        self.typeRaw = type.rawValue
        self.categoryRaw = category.rawValue
        self.hospitalName = hospitalName
        self.doctorName = doctorName
        self.structuredData = structuredData
        self.notes = notes
        self.sharedWith = []
    }
    
    static func sampleRecords() -> [MedicalRecord] {
        let calendar = Calendar.current
        
        return [
            {
                let r = MedicalRecord(
                    title: "HbA1c Test",
                    recordDate: calendar.date(byAdding: .month, value: 0, to: Date())!,
                    type: .labTest,
                    category: .bloodTest,
                    hospitalName: "Apollo Hospitals, Chennai",
                    doctorName: "Dr. Radhika Menon",
                    structuredData: [
                        "HbA1c": "7.8%",
                        "Fasting Glucose": "142 mg/dL",
                        "Post-Prandial Glucose": "198 mg/dL"
                    ]
                )
                return r
            }(),
            MedicalRecord(
                title: "Lipid Panel",
                recordDate: calendar.date(byAdding: .month, value: -2, to: Date())!,
                type: .labTest,
                category: .bloodTest,
                hospitalName: "Apollo Hospitals, Chennai",
                structuredData: [
                    "Total Cholesterol": "220 mg/dL",
                    "LDL": "142 mg/dL",
                    "HDL": "48 mg/dL",
                    "Triglycerides": "180 mg/dL"
                ]
            ),
            MedicalRecord(
                title: "Kidney Function Test",
                recordDate: calendar.date(byAdding: .month, value: -5, to: Date())!,
                type: .labTest,
                category: .bloodTest,
                hospitalName: "AIIMS, Chennai",
                structuredData: [
                    "eGFR": "68 mL/min",
                    "Creatinine": "1.1 mg/dL",
                    "BUN": "22 mg/dL"
                ],
                notes: "Stage 2 CKD - Mild"
            ),
            MedicalRecord(
                title: "Bone Density Scan",
                recordDate: calendar.date(byAdding: .month, value: -8, to: Date())!,
                type: .imaging,
                category: .general,
                hospitalName: "Fortis Hospital, Chennai",
                structuredData: [
                    "T-score": "-1.8",
                    "Diagnosis": "Osteopenia"
                ]
            ),
            MedicalRecord(
                title: "Blood Pressure Log",
                recordDate: Date(),
                type: .other,
                category: .general,
                structuredData: [
                    "Systolic": "138 mmHg",
                    "Diastolic": "88 mmHg",
                    "Heart Rate": "76 bpm"
                ]
            )
        ]
    }
}
