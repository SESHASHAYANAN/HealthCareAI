import SwiftUI

struct MedicalRecordsView: View {
    @State private var records: [MedicalRecord] = []
    @State private var showUpload = false
    @State private var selectedCategory: RecordCategory? = nil
    @State private var selectedRecord: MedicalRecord? = nil
    @State private var searchText = ""
    
    var filteredRecords: [MedicalRecord] {
        var result = records
        if let cat = selectedCategory {
            result = result.filter { $0.category == cat }
        }
        if !searchText.isEmpty {
            result = result.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
        }
        return result.sorted(by: { $0.recordDate > $1.recordDate })
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // MARK: - Header Stats
                recordStats
                
                // MARK: - Category Filter
                categoryFilter
                
                // MARK: - Records List
                recordsList
                
                // MARK: - Health Timeline
                healthTimeline
            }
            .padding()
        }
        .background(SevaColors.background)
        .navigationTitle("Medical Records")
        .searchable(text: $searchText, prompt: "Search records...")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button {
                    showUpload = true
                } label: {
                    Image(systemName: "doc.badge.plus")
                        .foregroundColor(SevaColors.records)
                }
            }
        }
        .sheet(isPresented: $showUpload) {
            UploadRecordSheet()
                .presentationDetents([.large])
        }
        .sheet(item: $selectedRecord) { record in
            RecordDetailSheet(record: record)
                .presentationDetents([.large])
        }
    }
    
    // MARK: - Record Stats
    private var recordStats: some View {
        HStack(spacing: 12) {
            MiniMetric(icon: "doc.text.fill", value: "\(records.count)", label: "Records", color: SevaColors.records)
            MiniMetric(icon: "testtube.2", value: "\(records.filter { $0.type == .labTest }.count)", label: "Lab Tests", color: SevaColors.activity)
            MiniMetric(icon: "xray", value: "\(records.filter { $0.type == .imaging }.count)", label: "Imaging", color: SevaColors.coach)
            MiniMetric(icon: "shield.checkered", value: "0", label: "Shared", color: SevaColors.medication)
        }
    }
    
    // MARK: - Category Filter
    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                CategoryChip(label: "All", isSelected: selectedCategory == nil) {
                    selectedCategory = nil
                }
                
                ForEach(RecordCategory.allCases, id: \.self) { cat in
                    CategoryChip(
                        label: cat.rawValue,
                        icon: cat.icon,
                        isSelected: selectedCategory == cat
                    ) {
                        selectedCategory = selectedCategory == cat ? nil : cat
                    }
                }
            }
        }
    }
    
    // MARK: - Records List
    private var recordsList: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "All Records", icon: "doc.text.fill")
            
            ForEach(filteredRecords) { record in
                RecordRow(record: record) {
                    selectedRecord = record
                }
            }
        }
    }
    
    // MARK: - Health Timeline
    private var healthTimeline: some View {
        VStack(alignment: .leading, spacing: 16) {
            SectionHeader(title: "Health Timeline", icon: "chart.line.uptrend.xyaxis")
            
            VStack(spacing: 0) {
                TimelineEvent(
                    date: "Feb 2026",
                    title: "HbA1c: 7.8% ↓",
                    detail: "Improved from 8.2% (Aug 2025)",
                    color: SevaColors.taken,
                    isLatest: true
                )
                
                TimelineEvent(
                    date: "Dec 2025",
                    title: "Lipid Panel",
                    detail: "LDL: 142 mg/dL (Target: <100)",
                    color: SevaColors.warning,
                    isLatest: false
                )
                
                TimelineEvent(
                    date: "Sep 2025",
                    title: "Kidney Function",
                    detail: "eGFR: 68 - Stage 2 CKD (mild)",
                    color: SevaColors.nutrition,
                    isLatest: false
                )
                
                TimelineEvent(
                    date: "Jun 2025",
                    title: "Bone Density",
                    detail: "T-score: -1.8 (Osteopenia)",
                    color: SevaColors.records,
                    isLatest: false
                )
            }
            .sevaCard()
        }
    }
}

// MARK: - Category Chip
struct CategoryChip: View {
    let label: String
    var icon: String? = nil
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 12))
                }
                Text(label)
                    .font(.system(size: 13, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : SevaColors.textSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isSelected ? SevaColors.records : SevaColors.surfaceElevated)
            )
        }
    }
}

// MARK: - Record Row
struct RecordRow: View {
    let record: MedicalRecord
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(SevaColors.records.opacity(0.15))
                        .frame(width: 48, height: 48)
                    
                    Image(systemName: record.type.icon)
                        .font(.system(size: 20))
                        .foregroundColor(SevaColors.records)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(record.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(.white)
                    
                    HStack(spacing: 8) {
                        if let hospital = record.hospitalName {
                            Text(hospital)
                                .lineLimit(1)
                        }
                        Text("•")
                        Text(record.recordDate.formatted(date: .abbreviated, time: .omitted))
                    }
                    .font(.system(size: 12))
                    .foregroundColor(SevaColors.textSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(SevaColors.textTertiary)
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(SevaColors.cardBackground)
            )
        }
    }
}

// MARK: - Timeline Event
struct TimelineEvent: View {
    let date: String
    let title: String
    let detail: String
    let color: Color
    let isLatest: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Timeline line + dot
            VStack(spacing: 0) {
                Circle()
                    .fill(color)
                    .frame(width: isLatest ? 14 : 10, height: isLatest ? 14 : 10)
                
                Rectangle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 2, height: 50)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(date)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(SevaColors.textTertiary)
                
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(isLatest ? color : .white)
                
                Text(detail)
                    .font(.system(size: 13))
                    .foregroundColor(SevaColors.textSecondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Upload Record Sheet
struct UploadRecordSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var selectedType: RecordType = .labTest
    @State private var selectedCategory: RecordCategory = .bloodTest
    @State private var hospital = ""
    @State private var doctor = ""
    @State private var notes = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Record Details") {
                    TextField("Title (e.g., HbA1c Test)", text: $title)
                    Picker("Type", selection: $selectedType) {
                        ForEach(RecordType.allCases, id: \.self) { type in
                            Label(type.rawValue, systemImage: type.icon).tag(type)
                        }
                    }
                    Picker("Category", selection: $selectedCategory) {
                        ForEach(RecordCategory.allCases, id: \.self) { cat in
                            Label(cat.rawValue, systemImage: cat.icon).tag(cat)
                        }
                    }
                }
                
                Section("Source") {
                    TextField("Hospital Name", text: $hospital)
                    TextField("Doctor Name", text: $doctor)
                }
                
                Section("Upload") {
                    Button {
                        // Camera/document scanner trigger
                    } label: {
                        Label("Scan Document", systemImage: "doc.viewfinder")
                    }
                    
                    Button {
                        // Photo picker
                    } label: {
                        Label("Choose from Photos", systemImage: "photo")
                    }
                }
                
                Section("Notes") {
                    TextField("Additional notes", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("Upload Record")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { dismiss() }
                        .disabled(title.isEmpty)
                }
            }
        }
    }
}

// MARK: - Record Detail Sheet
struct RecordDetailSheet: View {
    let record: MedicalRecord
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Image(systemName: record.type.icon)
                                .font(.system(size: 24))
                                .foregroundColor(SevaColors.records)
                            
                            Text(record.title)
                                .font(SevaTypography.caregiverTitle)
                                .foregroundColor(.white)
                        }
                        
                        if let hospital = record.hospitalName {
                            Text(hospital)
                                .font(SevaTypography.caregiverBody)
                                .foregroundColor(SevaColors.textSecondary)
                        }
                        
                        Text(record.recordDate.formatted(date: .long, time: .omitted))
                            .font(SevaTypography.caregiverCaption)
                            .foregroundColor(SevaColors.textTertiary)
                    }
                    
                    // Extracted Data
                    if !record.structuredData.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Test Results")
                                .font(SevaTypography.sectionHeader)
                                .foregroundColor(.white)
                            
                            ForEach(Array(record.structuredData.sorted(by: { $0.key < $1.key })), id: \.key) { key, value in
                                HStack {
                                    Text(key)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(SevaColors.textSecondary)
                                    Spacer()
                                    Text(value)
                                        .font(.system(size: 16, weight: .bold, design: .monospaced))
                                        .foregroundColor(.white)
                                }
                                .padding(.vertical, 8)
                                
                                Divider()
                                    .background(SevaColors.textTertiary.opacity(0.3))
                            }
                        }
                        .sevaCard()
                    }
                    
                    if let notes = record.notes {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Doctor's Notes")
                                .font(SevaTypography.sectionHeader)
                                .foregroundColor(.white)
                            
                            Text(notes)
                                .font(SevaTypography.caregiverBody)
                                .foregroundColor(SevaColors.textSecondary)
                        }
                        .sevaCard()
                    }
                    
                    // Share button
                    Button {
                    } label: {
                        Label("Share with Doctor", systemImage: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(14)
                            .background(SevaColors.records)
                            .cornerRadius(14)
                    }
                }
                .padding()
            }
            .background(SevaColors.background)
            .navigationTitle("Record Details")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
