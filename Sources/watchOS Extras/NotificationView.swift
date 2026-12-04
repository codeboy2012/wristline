import SwiftUI

struct NotificationView: View {
    let message: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Circle()
                    .fill(Theme.Palette.accent)
                    .frame(width: 5, height: 5)
                MicroLabel("Wristline")
            }

            Text(message)
                .font(Theme.Fonts.body)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct NotifivationView_Previews: PreviewProvider {
    static var previews: some View {
        NotificationView(message: "Hello, World!")
            .padding()
            .wristlineBackground()
    }
}
