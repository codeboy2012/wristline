import SwiftUI
import CoreData

struct SettingsView: View {
    @Environment(MatrixController.self) private var matrix
    @Environment(\.dismiss) private var dismiss

    @State private var isPresentingSignOutConfirmation = false

    @FetchRequest(entity: Room.entity(),
                  sortDescriptors: [],
                  predicate: NSPredicate(format: "unreadCount > 0"),
                  animation: .default) private var unreadRooms: FetchedResults<Room>

    private var initial: String {
        let id = matrix.userID ?? "?"
        let trimmed = id.hasPrefix("@") ? String(id.dropFirst()) : id
        return String(trimmed.prefix(1)).uppercased()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Settings")
                    .font(Theme.Fonts.display)
                    .foregroundStyle(.primary)

                HStack(spacing: 8) {
                    Circle()
                        .fill(Theme.Palette.accent)
                        .frame(width: 30, height: 30)
                        .overlay {
                            Text(initial)
                                .font(.system(size: 14, weight: .heavy, design: .rounded))
                                .foregroundStyle(Theme.Palette.onAccent)
                        }

                    VStack(alignment: .leading, spacing: 1) {
                        MicroLabel("Signed in")
                        Text(matrix.userID ?? "Unknown account")
                            .font(Theme.Fonts.micro)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                .padding(9)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Theme.Palette.surface,
                            in: RoundedRectangle(cornerRadius: Theme.Metrics.cardRadius, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: Theme.Metrics.cardRadius, style: .continuous)
                        .strokeBorder(Theme.Palette.stroke, lineWidth: 1)
                }

                Button {
                    matrix.markAllRoomsAsRead()
                } label: {
                    Text(unreadRooms.isEmpty ? "All caught up" : "Mark all as read")
                }
                .buttonStyle(SignalButtonStyle(role: .quiet))
                .disabled(unreadRooms.isEmpty)
                .opacity(unreadRooms.isEmpty ? 0.6 : 1)

                Button(role: .destructive) {
                    isPresentingSignOutConfirmation = true
                } label: {
                    Text("Sign out")
                }
                .buttonStyle(SignalButtonStyle(role: .destructive))
            }
            .padding(.horizontal, 6)
        }
        .wristlineBackground()
        .confirmationDialog("Sign Out?", isPresented: $isPresentingSignOutConfirmation) {
            Button("Sign out", role: .destructive) {
                matrix.logout()
                dismiss()
            }

            Button("Cancel") { }
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static let matrix = MatrixController.preview

    static var previews: some View {
        NavigationStack {
            SettingsView()
                .environment(matrix)
                .environment(\.managedObjectContext, matrix.dataController.viewContext)
        }
    }
}
