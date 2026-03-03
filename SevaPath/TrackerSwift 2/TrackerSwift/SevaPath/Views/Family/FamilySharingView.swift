import SwiftUI

struct FamilySharingView: View {
    @State private var selectedTab: CareTab = .timeline
    @State private var showAddMember = false
    @State private var showNewTask = false
    @State private var showShareSettings = false
    @State private var newMessage = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Care circle header
                careCircleHeader
                
                // Tab selector
                careTabSelector
                
                // Tab content
                ScrollView {
                    VStack(spacing: 16) {
                        switch selectedTab {
                        case .timeline:
                            timelineSection
                        case .tasks:
                            tasksSection
                        case .chat:
                            chatSection
                        case .sharing:
                            sharingSection
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    .padding(.bottom, 80)
                }
            }
            .background(SevaColors.background)
            .navigationTitle("Care Circle")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.large)
            #endif
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        showShareSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .foregroundColor(SevaColors.coach)
                    }
                }
            }
            .sheet(isPresented: $showAddMember) {
                AddMemberSheet()
            }
            .sheet(isPresented: $showNewTask) {
                NewCareTaskSheet()
            }
            .sheet(isPresented: $showShareSettings) {
                SharingSettingsSheet()
            }
        }
    }
    
    // MARK: - Care Circle Header
    var careCircleHeader: some View {
        VStack(spacing: 14) {
            // Members row
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(CareCircleMember.sampleMembers) { member in
                        CareCircleAvatar(member: member)
                    }
                    
                    // Add member button
                    Button {
                        showAddMember = true
                    } label: {
                        VStack(spacing: 6) {
                            ZStack {
                                Circle()
                                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [5, 3]))
                                    .foregroundColor(.white.opacity(0.3))
                                    .frame(width: 56, height: 56)
                                Image(systemName: "plus")
                                    .font(.system(size: 20))
                                    .foregroundColor(.white.opacity(0.5))
                            }
                            Text("Invite")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.4))
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
            
            // Status summary
            HStack(spacing: 16) {
                CircleStatChip(icon: "person.3.fill", value: "5", label: "Members")
                CircleStatChip(icon: "checkmark.circle.fill", value: "3", label: "Tasks Done")
                CircleStatChip(icon: "bell.fill", value: "2", label: "Alerts")
            }
            .padding(.horizontal, 16)
        }
        .padding(.vertical, 14)
        .background(SevaColors.cardBackground)
    }
    
    // MARK: - Tab Selector
    var careTabSelector: some View {
        HStack(spacing: 0) {
            ForEach(CareTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.spring(response: 0.3)) { selectedTab = tab }
                } label: {
                    VStack(spacing: 6) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 16))
                        Text(tab.rawValue)
                            .font(.system(size: 12, weight: .medium))
                    }
                    .foregroundColor(selectedTab == tab ? SevaColors.coach : .white.opacity(0.4))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .overlay(alignment: .bottom) {
                        if selectedTab == tab {
                            Rectangle()
                                .fill(SevaColors.coach)
                                .frame(height: 2)
                        }
                    }
                }
            }
        }
        .background(Color.white.opacity(0.04))
    }
    
    // MARK: - Timeline
    var timelineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Today's Activity", icon: "clock.fill")
            
            ForEach(CareTimelineEvent.sampleEvents) { event in
                TimelineEventCard(event: event)
            }
            
            // Yesterday
            Text("Yesterday")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white.opacity(0.4))
                .padding(.top, 8)
            
            TimelineEventCard(event: CareTimelineEvent(
                time: "6:30 PM", icon: "fork.knife", iconColor: SevaColors.nutrition,
                title: "Dinner logged", detail: "Roti, dal, curd — 480 cal",
                actor: "Lakshmi", actorRole: .patient
            ))
            
            TimelineEventCard(event: CareTimelineEvent(
                time: "4:00 PM", icon: "figure.walk", iconColor: SevaColors.activity,
                title: "Evening walk completed", detail: "1,200 steps in 15 minutes",
                actor: "Lakshmi", actorRole: .patient
            ))
            
            TimelineEventCard(event: CareTimelineEvent(
                time: "10:00 AM", icon: "doc.text.fill", iconColor: SevaColors.records,
                title: "Lab results uploaded", detail: "HbA1c: 7.5% — Dr. Ramesh reviewed",
                actor: "Priya", actorRole: .caregiver
            ))
        }
    }
    
    // MARK: - Tasks
    var tasksSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                SectionHeader(title: "Care Tasks", icon: "checklist")
                Spacer()
                Button {
                    showNewTask = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(SevaColors.coach)
                }
            }
            
            // Pending tasks
            Text("PENDING")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(SevaColors.pending)
                .tracking(1)
            
            ForEach(CareTask.sampleTasks.filter { !$0.completed }) { task in
                CareTaskCard(task: task)
            }
            
            // Completed tasks
            Text("COMPLETED TODAY")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(SevaColors.taken)
                .tracking(1)
                .padding(.top, 8)
            
            ForEach(CareTask.sampleTasks.filter { $0.completed }) { task in
                CareTaskCard(task: task)
            }
        }
    }
    
    // MARK: - Chat
    var chatSection: some View {
        VStack(spacing: 12) {
            ForEach(CareChatMessage.sampleMessages) { message in
                ChatBubble(message: message)
            }
            
            // Input bar
            HStack(spacing: 10) {
                TextField("Message your care circle...", text: $newMessage)
                    .font(.system(size: 16))
                    .padding(12)
                    .background(Color.white.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                
                Button {
                    newMessage = ""
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundColor(newMessage.isEmpty ? .white.opacity(0.2) : SevaColors.coach)
                }
                .disabled(newMessage.isEmpty)
            }
            .padding(.top, 8)
        }
    }
    
    // MARK: - Sharing Settings
    var sharingSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Data Sharing", icon: "hand.raised.fill")
            
            VStack(spacing: 10) {
                ShareToggleRow(icon: "pill.fill", label: "Medication Adherence", color: SevaColors.medication, shared: true)
                ShareToggleRow(icon: "fork.knife", label: "Nutrition Log", color: SevaColors.nutrition, shared: true)
                ShareToggleRow(icon: "figure.walk", label: "Activity & Steps", color: SevaColors.activity, shared: true)
                ShareToggleRow(icon: "drop.fill", label: "Hydration", color: SevaColors.hydration, shared: false)
                ShareToggleRow(icon: "doc.text.fill", label: "Medical Records", color: SevaColors.records, shared: true)
                ShareToggleRow(icon: "chart.line.uptrend.xyaxis", label: "Health Reports", color: SevaColors.records, shared: false)
                ShareToggleRow(icon: "figure.fall", label: "Fall Alerts", color: SevaColors.missed, shared: true)
            }
            .padding(16)
            .background(SevaColors.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            
            // Per-member permissions
            SectionHeader(title: "Member Permissions", icon: "person.crop.circle.badge.checkmark")
            
            ForEach(CareCircleMember.sampleMembers) { member in
                MemberPermissionCard(member: member)
            }
        }
    }
}

// MARK: - Data Models
enum CareTab: String, CaseIterable {
    case timeline = "Timeline"
    case tasks = "Tasks"
    case chat = "Chat"
    case sharing = "Sharing"
    
    var icon: String {
        switch self {
        case .timeline: return "clock.arrow.circlepath"
        case .tasks: return "checklist"
        case .chat: return "bubble.left.and.bubble.right"
        case .sharing: return "hand.raised.fill"
        }
    }
}

struct CareCircleMember: Identifiable {
    let id = UUID()
    let name: String
    let role: CareRole
    let emoji: String
    let isOnline: Bool
    let permissionLevel: PermissionLevel
    
    enum CareRole: String {
        case patient = "Patient"
        case caregiver = "Caregiver"
        case doctor = "Doctor"
        case family = "Family"
    }
    
    enum PermissionLevel: String {
        case full = "Full Access"
        case limited = "View Only"
        case alerts = "Alerts Only"
    }
    
    var roleColor: Color {
        switch role {
        case .patient: return SevaColors.medication
        case .caregiver: return SevaColors.coach
        case .doctor: return SevaColors.records
        case .family: return SevaColors.gamification
        }
    }
    
    static var sampleMembers: [CareCircleMember] {
        [
            CareCircleMember(name: "Lakshmi", role: .patient, emoji: "🧓", isOnline: true, permissionLevel: .full),
            CareCircleMember(name: "Ravi", role: .caregiver, emoji: "👨", isOnline: true, permissionLevel: .full),
            CareCircleMember(name: "Priya", role: .caregiver, emoji: "👩", isOnline: false, permissionLevel: .full),
            CareCircleMember(name: "Dr. Ramesh", role: .doctor, emoji: "👨‍⚕️", isOnline: false, permissionLevel: .limited),
            CareCircleMember(name: "Meena", role: .family, emoji: "👧", isOnline: true, permissionLevel: .alerts),
        ]
    }
}

struct CareTimelineEvent: Identifiable {
    let id = UUID()
    let time: String
    let icon: String
    let iconColor: Color
    let title: String
    let detail: String
    let actor: String
    let actorRole: CareCircleMember.CareRole
    
    static var sampleEvents: [CareTimelineEvent] {
        [
            CareTimelineEvent(time: "8:30 AM", icon: "pill.fill", iconColor: SevaColors.medication,
                            title: "Morning medicines taken", detail: "Metformin, Amlodipine, Aspirin — all on time",
                            actor: "Lakshmi", actorRole: .patient),
            CareTimelineEvent(time: "9:15 AM", icon: "fork.knife", iconColor: SevaColors.nutrition,
                            title: "Breakfast logged", detail: "2 Idlis + Sambar + Filter Coffee — 320 cal",
                            actor: "Lakshmi", actorRole: .patient),
            CareTimelineEvent(time: "10:00 AM", icon: "drop.fill", iconColor: SevaColors.hydration,
                            title: "Water reminder sent", detail: "Ravi sent a hydration nudge",
                            actor: "Ravi", actorRole: .caregiver),
            CareTimelineEvent(time: "11:30 AM", icon: "figure.walk", iconColor: SevaColors.activity,
                            title: "Morning walk completed", detail: "2,100 steps • 18 minutes",
                            actor: "Lakshmi", actorRole: .patient),
            CareTimelineEvent(time: "12:45 PM", icon: "exclamationmark.triangle.fill", iconColor: SevaColors.pending,
                            title: "Lunch medication due", detail: "Metformin 500mg — take after lunch",
                            actor: "System", actorRole: .caregiver),
        ]
    }
}

struct CareTask: Identifiable {
    let id = UUID()
    let title: String
    let detail: String
    let assignee: String
    let dueTime: String
    let priority: TaskPriority
    let completed: Bool
    let icon: String
    
    enum TaskPriority: String {
        case high = "High"
        case medium = "Medium"
        case low = "Low"
        
        var color: Color {
            switch self {
            case .high: return SevaColors.missed
            case .medium: return SevaColors.pending
            case .low: return SevaColors.taken
            }
        }
    }
    
    static var sampleTasks: [CareTask] {
        [
            CareTask(title: "Give evening medicines", detail: "Atorvastatin + Calcium D3", assignee: "Ravi",
                    dueTime: "8:00 PM", priority: .high, completed: false, icon: "pill.fill"),
            CareTask(title: "Check blood sugar", detail: "Post-dinner reading", assignee: "Priya",
                    dueTime: "9:00 PM", priority: .high, completed: false, icon: "drop.fill"),
            CareTask(title: "Refill Metformin", detail: "Only 3 days supply left", assignee: "Ravi",
                    dueTime: "Tomorrow", priority: .medium, completed: false, icon: "cross.case.fill"),
            CareTask(title: "Morning medicines given", detail: "All 3 taken on time", assignee: "Ravi",
                    dueTime: "8:30 AM", priority: .high, completed: true, icon: "pill.fill"),
            CareTask(title: "Logged breakfast", detail: "Idli + sambar", assignee: "Lakshmi",
                    dueTime: "9:15 AM", priority: .low, completed: true, icon: "fork.knife"),
            CareTask(title: "Accompany for walk", detail: "Morning temple walk", assignee: "Priya",
                    dueTime: "10:00 AM", priority: .medium, completed: true, icon: "figure.walk"),
        ]
    }
}

struct CareChatMessage: Identifiable {
    let id = UUID()
    let sender: String
    let emoji: String
    let text: String
    let time: String
    let isMe: Bool
    
    static var sampleMessages: [CareChatMessage] {
        [
            CareChatMessage(sender: "Ravi", emoji: "👨", text: "Amma took her morning medicines on time today! 💊✅", time: "8:45 AM", isMe: false),
            CareChatMessage(sender: "Priya", emoji: "👩", text: "Great! I'll take her for the temple walk at 10.", time: "9:00 AM", isMe: false),
            CareChatMessage(sender: "You", emoji: "👧", text: "How's her sugar today?", time: "9:15 AM", isMe: true),
            CareChatMessage(sender: "Ravi", emoji: "👨", text: "Fasting was 118 — better than last week's 132! The walking is helping.", time: "9:20 AM", isMe: false),
            CareChatMessage(sender: "Dr. Ramesh", emoji: "👨‍⚕️", text: "Good progress. Keep the walking routine. I've reviewed her HbA1c — improving nicely to 7.5%.", time: "10:30 AM", isMe: false),
            CareChatMessage(sender: "Priya", emoji: "👩", text: "Walk done! 2,100 steps 🚶‍♀️ She enjoyed the fresh air today.", time: "11:45 AM", isMe: false),
        ]
    }
}

// MARK: - Supporting Views
struct CareCircleAvatar: View {
    let member: CareCircleMember
    
    var body: some View {
        VStack(spacing: 6) {
            ZStack(alignment: .bottomTrailing) {
                ZStack {
                    Circle()
                        .fill(member.roleColor.opacity(0.2))
                        .frame(width: 56, height: 56)
                    Text(member.emoji)
                        .font(.system(size: 28))
                }
                
                if member.isOnline {
                    Circle()
                        .fill(SevaColors.taken)
                        .frame(width: 14, height: 14)
                        .overlay(Circle().stroke(SevaColors.background, lineWidth: 2))
                }
            }
            
            Text(member.name)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.white)
            
            Text(member.role.rawValue)
                .font(.system(size: 10))
                .foregroundColor(member.roleColor)
        }
    }
}

struct CircleStatChip: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundColor(SevaColors.coach)
            Text(value)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
    }
}

struct TimelineEventCard: View {
    let event: CareTimelineEvent
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Time + icon
            VStack(spacing: 4) {
                ZStack {
                    Circle()
                        .fill(event.iconColor.opacity(0.15))
                        .frame(width: 40, height: 40)
                    Image(systemName: event.icon)
                        .font(.system(size: 16))
                        .foregroundColor(event.iconColor)
                }
                Text(event.time)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.4))
            }
            .frame(width: 60)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                
                Text(event.detail)
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.5))
                    .lineLimit(2)
                
                HStack(spacing: 4) {
                    Circle()
                        .fill(event.actorRole == .patient ? SevaColors.medication :
                              event.actorRole == .caregiver ? SevaColors.coach : SevaColors.records)
                        .frame(width: 6, height: 6)
                    Text(event.actor)
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.4))
                }
            }
            
            Spacer()
        }
        .padding(12)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct CareTaskCard: View {
    let task: CareTask
    @State private var isChecked: Bool
    
    init(task: CareTask) {
        self.task = task
        _isChecked = State(initialValue: task.completed)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3)) { isChecked.toggle() }
            } label: {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 22))
                    .foregroundColor(isChecked ? SevaColors.taken : .white.opacity(0.3))
            }
            
            Image(systemName: task.icon)
                .font(.system(size: 16))
                .foregroundColor(task.priority.color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 3) {
                Text(task.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(isChecked ? .white.opacity(0.4) : .white)
                    .strikethrough(isChecked)
                
                HStack(spacing: 8) {
                    Text(task.detail)
                        .font(.system(size: 13))
                        .foregroundColor(.white.opacity(0.4))
                    
                    Text("•")
                        .foregroundColor(.white.opacity(0.2))
                    
                    Text(task.assignee)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(SevaColors.coach)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(task.dueTime)
                    .font(.system(size: 12))
                    .foregroundColor(.white.opacity(0.4))
                Text(task.priority.rawValue)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(task.priority.color)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(task.priority.color.opacity(0.15))
                    .clipShape(Capsule())
            }
        }
        .padding(12)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct ChatBubble: View {
    let message: CareChatMessage
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            if message.isMe { Spacer(minLength: 60) }
            
            if !message.isMe {
                Text(message.emoji)
                    .font(.system(size: 24))
            }
            
            VStack(alignment: message.isMe ? .trailing : .leading, spacing: 4) {
                if !message.isMe {
                    Text(message.sender)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(SevaColors.coach)
                }
                
                Text(message.text)
                    .font(.system(size: 15))
                    .foregroundColor(.white)
                    .padding(12)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(message.isMe ? SevaColors.coach.opacity(0.3) : SevaColors.cardBackground)
                    )
                
                Text(message.time)
                    .font(.system(size: 11))
                    .foregroundColor(.white.opacity(0.3))
            }
            
            if !message.isMe { Spacer(minLength: 60) }
        }
    }
}

struct ShareToggleRow: View {
    let icon: String
    let label: String
    let color: Color
    @State var shared: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24)
            
            Text(label)
                .font(.system(size: 15))
                .foregroundColor(.white)
            
            Spacer()
            
            Toggle("", isOn: $shared)
                .tint(SevaColors.taken)
                .labelsHidden()
        }
    }
}

struct MemberPermissionCard: View {
    let member: CareCircleMember
    @State private var selectedPermission: CareCircleMember.PermissionLevel
    
    init(member: CareCircleMember) {
        self.member = member
        _selectedPermission = State(initialValue: member.permissionLevel)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(member.roleColor.opacity(0.15))
                    .frame(width: 40, height: 40)
                Text(member.emoji)
                    .font(.system(size: 20))
            }
            
            VStack(alignment: .leading, spacing: 2) {
                Text(member.name)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white)
                Text(member.role.rawValue)
                    .font(.system(size: 13))
                    .foregroundColor(member.roleColor)
            }
            
            Spacer()
            
            Picker("", selection: $selectedPermission) {
                Text("Full").tag(CareCircleMember.PermissionLevel.full)
                Text("View").tag(CareCircleMember.PermissionLevel.limited)
                Text("Alerts").tag(CareCircleMember.PermissionLevel.alerts)
            }
            .pickerStyle(.menu)
            .tint(SevaColors.coach)
        }
        .padding(12)
        .background(SevaColors.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Add Member Sheet
struct AddMemberSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var name = ""
    @State private var phone = ""
    @State private var role: CareCircleMember.CareRole = .family
    @State private var permission: CareCircleMember.PermissionLevel = .limited
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Contact Details") {
                    TextField("Name", text: $name)
                    TextField("Phone Number", text: $phone)
                        #if os(iOS)
                        .keyboardType(.phonePad)
                        #endif
                }
                
                Section("Role") {
                    Picker("Member Role", selection: $role) {
                        Text("Caregiver").tag(CareCircleMember.CareRole.caregiver)
                        Text("Family").tag(CareCircleMember.CareRole.family)
                        Text("Doctor").tag(CareCircleMember.CareRole.doctor)
                    }
                }
                
                Section("Permissions") {
                    Picker("Access Level", selection: $permission) {
                        Text("Full Access").tag(CareCircleMember.PermissionLevel.full)
                        Text("View Only").tag(CareCircleMember.PermissionLevel.limited)
                        Text("Alerts Only").tag(CareCircleMember.PermissionLevel.alerts)
                    }
                }
                
                Section {
                    Button("Send Invite") {
                        dismiss()
                    }
                    .disabled(name.isEmpty || phone.isEmpty)
                }
            }
            .navigationTitle("Invite Member")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - New Care Task Sheet
struct NewCareTaskSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var detail = ""
    @State private var assignee = "Ravi"
    @State private var priority: CareTask.TaskPriority = .medium
    @State private var dueTime = Date()
    
    let assignees = ["Ravi", "Priya", "Meena", "Self"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Task Details") {
                    TextField("Task title", text: $title)
                    TextField("Description", text: $detail)
                }
                
                Section("Assignment") {
                    Picker("Assign to", selection: $assignee) {
                        ForEach(assignees, id: \.self) { Text($0) }
                    }
                    
                    Picker("Priority", selection: $priority) {
                        Text("🔴 High").tag(CareTask.TaskPriority.high)
                        Text("🟡 Medium").tag(CareTask.TaskPriority.medium)
                        Text("🟢 Low").tag(CareTask.TaskPriority.low)
                    }
                    
                    DatePicker("Due", selection: $dueTime, displayedComponents: [.date, .hourAndMinute])
                }
                
                Section {
                    Button("Create Task") {
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                }
            }
            .navigationTitle("New Care Task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

// MARK: - Sharing Settings Sheet
struct SharingSettingsSheet: View {
    @Environment(\.dismiss) var dismiss
    @State private var autoShareReports = true
    @State private var alertFamily = true
    @State private var alertDoctor = false
    @State private var shareLocation = true
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Auto-Sharing") {
                    Toggle("Share weekly health reports", isOn: $autoShareReports)
                    Toggle("Share fall/emergency alerts", isOn: $alertFamily)
                    Toggle("Notify doctor on missed doses", isOn: $alertDoctor)
                    Toggle("Share location during emergencies", isOn: $shareLocation)
                }
                
                Section("Privacy") {
                    HStack {
                        Image(systemName: "lock.shield.fill")
                            .foregroundColor(SevaColors.taken)
                        Text("All data is encrypted end-to-end. Only invited members can see shared health data.")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Danger Zone") {
                    Button("Leave Care Circle", role: .destructive) {
                        dismiss()
                    }
                }
            }
            .navigationTitle("Sharing Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
