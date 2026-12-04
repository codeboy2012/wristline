import SwiftUI

/// A view that displays text input for username, password and a custom homeserver
/// along with a button to log in.
struct LoginView: View {
    @Bindable private var viewModel: ViewModel

    init(matrix: MatrixController) {
        let viewModel = ViewModel(matrix: matrix)
        _viewModel = Bindable(wrappedValue: viewModel)
    }

    @ViewBuilder var homeserverFooter: some View {
        if !viewModel.requiresManualHomeserverEntry {
            viewModel.homeserver?.description.map {
                Text($0)
                    .font(Theme.Fonts.label)
                    .tracking(0.8)
                    .foregroundStyle(Theme.Palette.tertiaryText)
            }
        }
    }

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    SignalMark()
                    Text("Wristline")
                        .font(Theme.Fonts.title)
                    Text("Matrix on your wrist")
                        .font(Theme.Fonts.micro)
                        .foregroundStyle(Theme.Palette.secondaryText)
                }
                .padding(.vertical, 2)
            }

            Section(footer: homeserverFooter) {
                TextField("Username", text: $viewModel.username)
                    .textContentType(.username)
                    .disableAutocorrection(true)
                    .textInputAutocapitalization(.never)
                    .onSubmit(viewModel.parseUsername)
                SecureField("Password", text: $viewModel.password)
                    .textContentType(.password)
            }

            if viewModel.requiresManualHomeserverEntry {
                Section {
                    TextField("Homeserver", text: $viewModel.manualHomeserverString, onCommit: viewModel.parseHomeserverAddress)
                        .textContentType(.URL)
                }
            }

            Section {
                Button("Login", action: viewModel.login)
                    .buttonStyle(SignalButtonStyle())
                    .disabled(viewModel.hasIncompleteCredentials)
            }
        }
        .tint(Theme.Palette.accent)
        .navigationTitle("Login")
        .sheet(item: $viewModel.loginError) { loginError in
            Text(loginError.description)
                .font(Theme.Fonts.micro)
                .foregroundStyle(Theme.Palette.danger)
                .multilineTextAlignment(.center)
                .padding()
                .wristlineBackground()
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            LoginView(matrix: MatrixController.preview)
        }
    }
}
