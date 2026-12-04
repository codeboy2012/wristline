import SwiftUI
import Matrix
import CoreData

/// A view that displays all of the rooms that the user is currently joined to.
struct RootView: View {
    @Environment(MatrixController.self) private var matrix

    // sheets and alerts
    @State private var isPresentingSettings = false
    @State private var syncError: MatrixError?

    @Environment(\.managedObjectContext) var viewContext
    @FetchRequest(entity: Room.entity(),
                  sortDescriptors: [NSSortDescriptor(keyPath: \Room.lastMessageDate, ascending: false)],
                  predicate: NSPredicate(format: "isSpace != true"),
                  animation: .default) var rooms: FetchedResults<Room>

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 6) {
                header

                if case let .syncError(error) = matrix.state {
                    Button { syncError = error } label: {
                        syncErrorBanner
                    }
                    .buttonStyle(.plain)
                }

                if rooms.isEmpty {
                    emptyState
                }

                ForEach(rooms) { room in
                    NavigationLink(value: room) {
                        RoomCell(room: room)
                    }
                    .buttonStyle(.plain)
                    .disabled(room.isEncrypted)
                }
            }
            .padding(.horizontal, 6)
            .padding(.bottom, 8)
        }
        .wristlineBackground()
        .navigationDestination(for: Room.self) { room in
            RoomView(room: room)
                .environment(matrix)
                .environment(\.managedObjectContext, viewContext)
        }
        .sheet(isPresented: $isPresentingSettings) {
            SettingsView()
        }
        .sheet(item: $syncError) { syncError in
            syncErrorSheet(syncError)
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 6) {
            SignalMark()

            VStack(alignment: .leading, spacing: 0) {
                MicroLabel("Matrix")
                Text("Rooms")
                    .font(Theme.Fonts.display)
                    .foregroundStyle(.primary)
            }

            Spacer(minLength: 2)

            Button { isPresentingSettings = true } label: {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.Palette.accent)
                    .frame(width: 30, height: 30)
                    .background(Circle().fill(Theme.Palette.surface))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Settings")
        }
        .padding(.top, 2)
        .padding(.bottom, 2)
    }

    private var syncErrorBanner: some View {
        HStack(spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 11, weight: .semibold))
            VStack(alignment: .leading, spacing: 1) {
                Text("SYNC ERROR")
                    .font(Theme.Fonts.label)
                    .tracking(0.9)
                Text("Tap for details")
                    .font(Theme.Fonts.micro)
                    .foregroundStyle(Theme.Palette.secondaryText)
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(Theme.Palette.danger)
        .padding(.horizontal, 9)
        .padding(.vertical, 7)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.Palette.danger.opacity(0.14),
                    in: RoundedRectangle(cornerRadius: Theme.Metrics.cardRadius, style: .continuous))
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 2) {
            MicroLabel("No rooms")
            Text("Join a room in another client and it will show up here.")
                .font(Theme.Fonts.micro)
                .foregroundStyle(Theme.Palette.secondaryText)
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.Palette.surface.opacity(0.6),
                    in: RoundedRectangle(cornerRadius: Theme.Metrics.cardRadius, style: .continuous))
    }

    private func syncErrorSheet(_ error: MatrixError) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            MicroLabel("Sync error")
            Text(error.description)
                .font(Theme.Fonts.micro)
                .foregroundStyle(Theme.Palette.secondaryText)
        }
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .wristlineBackground()
    }
}

struct RootView_Previews: PreviewProvider {
    static let matrix = MatrixController.preview

    static var previews: some View {
        NavigationStack {
            RootView()
                .environment(matrix)
                .environment(\.managedObjectContext, matrix.dataController.viewContext)
        }
    }
}
