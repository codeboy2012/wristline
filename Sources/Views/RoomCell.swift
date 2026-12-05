import SwiftUI

/// A view that displays a room's title and the last message in the room along with
/// an indication of whether the room has unread messages.
struct RoomCell: View {
    @ObservedObject var room: Room
    @Environment(MatrixController.self) private var matrix

    private var title: String {
        room.name ?? room.generateName(for: matrix.userID)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 4) {
                // a count marks a room with unread messages
                if room.unreadCount > 0 {
                    Text(room.unreadCount > 99 ? "99+" : "\(room.unreadCount)")
                        .font(Theme.Fonts.label)
                        .monospacedDigit()
                        .foregroundStyle(Theme.Palette.onAccent)
                        .padding(.horizontal, 4)
                        .frame(minWidth: 15, minHeight: 15)
                        .background(Theme.Palette.accent, in: Capsule())
                        .accessibilityLabel(Text("\(room.unreadCount) unread"))
                }

                Text(title)
                    .font(Theme.Fonts.title)
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                if room.isEncrypted {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 8, weight: .semibold))
                        .foregroundStyle(Theme.Palette.tertiaryText)
                }

                Spacer(minLength: 2)

                // keep the whole timestamp and let the room name truncate around it
                Text(room.lastMessageDate?.relativeString ?? "")
                    .font(Theme.Fonts.label)
                    .tracking(0.6)
                    .foregroundStyle(Theme.Palette.tertiaryText)
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
            }

            if room.isEncrypted {
                Text("ENCRYPTED · UNSUPPORTED")
                    .font(Theme.Fonts.label)
                    .tracking(0.8)
                    .foregroundStyle(Theme.Palette.tertiaryText)
            } else if let excerpt = room.excerpt, !excerpt.isEmpty {
                Text(excerpt)
                    .font(Theme.Fonts.micro)
                    .foregroundStyle(Theme.Palette.secondaryText)
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 9)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.Palette.surface, in: RoundedRectangle(cornerRadius: Theme.Metrics.cardRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Theme.Metrics.cardRadius, style: .continuous)
                .strokeBorder(room.unreadCount > 0 ? Theme.Palette.accent.opacity(0.22) : Theme.Palette.stroke,
                              lineWidth: 1)
        }
        .opacity(room.isEncrypted ? 0.6 : 1)
    }
}

struct RoomCell_Previews: PreviewProvider {
    static let matrix = MatrixController.preview

    static var previews: some View {
        ScrollView {
            VStack(spacing: 6) {
                RoomCell(room: matrix.dataController.room(id: "!test0:example.org")!)
                RoomCell(room: matrix.dataController.room(id: "!test4:example.org")!)
            }
            .padding(.horizontal, 6)
            .environment(matrix)
            .wristlineBackground()
        }
    }
}
