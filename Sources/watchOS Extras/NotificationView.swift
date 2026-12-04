import SwiftUI

struct NotificationView: View {
    let message: String
    var body: some View {
        Text(message)
            .font(Theme.Fonts.body)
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
