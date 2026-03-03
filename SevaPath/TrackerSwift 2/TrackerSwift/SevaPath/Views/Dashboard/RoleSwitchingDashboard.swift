import SwiftUI
import SwiftData

/// Root dashboard that switches between Elderly, Caregiver, and Doctor views
/// based on the current user role stored in SwiftData.
struct RoleSwitchingDashboard: View {
    @Query private var users: [User]
    @State private var roleOverride: UserRole?
    @State private var showRolePicker = false
    
    private var currentRole: UserRole {
        roleOverride ?? users.first?.role ?? .elderly
    }
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Role-specific dashboard
            Group {
                switch currentRole {
                case .elderly:
                    DashboardView()
                case .caregiver:
                    CaregiverDashboardView()
                case .doctor:
                    DoctorDashboardView()
                }
            }
            .animation(.easeInOut(duration: 0.3), value: currentRole)
            
            // Floating role switcher
            Button {
                showRolePicker.toggle()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: roleIcon)
                        .font(.system(size: 14))
                    Text(currentRole.rawValue)
                        .font(.system(size: 13, weight: .medium))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.15))
                        .overlay(
                            Capsule()
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                )
            }
            .padding(.trailing, 16)
            .padding(.top, 8)
            .confirmationDialog("Switch Dashboard View", isPresented: $showRolePicker) {
                Button("👴 Elderly View") { roleOverride = .elderly }
                Button("🏥 Caregiver View") { roleOverride = .caregiver }
                Button("🩺 Doctor View") { roleOverride = .doctor }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("View the dashboard as a different user role")
            }
        }
    }
    
    private var roleIcon: String {
        switch currentRole {
        case .elderly: return "person.fill"
        case .caregiver: return "person.2.fill"
        case .doctor: return "stethoscope"
        }
    }
}
