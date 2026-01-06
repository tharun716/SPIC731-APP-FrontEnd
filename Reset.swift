import SwiftUI

struct CreateNewPasswordView: View {

    @Binding var path: NavigationPath

    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var showPassword = false
    @State private var isLoading = false
    @State private var showAlert = false
    @State private var errorMessage = ""
    
    // Get email and OTP from previous steps
    let email = UserDefaults.standard.string(forKey: "resetEmail") ?? ""
    let otp = UserDefaults.standard.string(forKey: "verifiedOTP") ?? ""

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Header
                HStack {
                    Button {
                        path.removeLast()
                    } label: {
                        Image(systemName: "chevron.left")
                            .foregroundColor(.black)
                    }

                    Text("Create New Password")
                        .font(.headline)
                        .padding(.leading, 8)

                    Spacer()
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 24) {

                        Spacer(minLength: 20)

                        // Title
                        Text("Set a New Password")
                            .font(.title3)
                            .fontWeight(.semibold)

                        Text("Your new password must be different from previous password")
                            .font(.footnote)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)

                        // New Password
                        passwordField(
                            title: "New Password",
                            text: $newPassword,
                            showPassword: showPassword
                        )

                        // Confirm Password
                        passwordField(
                            title: "Confirm Password",
                            text: $confirmPassword,
                            showPassword: showPassword
                        )

                        // Error Message
                        if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                        }

                        // Reset Button
                        Button {
                            resetPassword()
                        } label: {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Reset Password")
                                    .foregroundColor(.white)
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.top, 10)
                        .disabled(isLoading)

                        Spacer()
                    }
                    .padding()
                }
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Reset Password"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
        }
    }

    // MARK: - Password Field
    func passwordField(
        title: String,
        text: Binding<String>,
        showPassword: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)

            HStack {
                Group {
                    if showPassword {
                        TextField("Enter password", text: text)
                    } else {
                        SecureField("Enter password", text: text)
                    }
                }
                .padding()

                Button {
                    self.showPassword.toggle()
                } label: {
                    Image(systemName: showPassword ? "eye.slash" : "eye")
                        .foregroundColor(.gray)
                }
                .padding(.trailing, 8)
            }
            .background(Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3))
            )
        }
    }

    // MARK: - Reset Action
    func resetPassword() {
        guard !newPassword.isEmpty, !confirmPassword.isEmpty else {
            errorMessage = "Please fill all fields"
            return
        }

        guard newPassword == confirmPassword else {
            errorMessage = "Passwords do not match"
            return
        }
        
        if newPassword.count < 6 {
            errorMessage = "Password must be at least 6 characters"
            return
        }
        
        isLoading = true
        
        let params: [String: Any] = [
            "email": email,
            "otp": otp,
            "new_password": newPassword
        ]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.resetPassword,
            formData: params
        ) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        errorMessage = "Password reset successfully! Please login."
                        showAlert = true
                        
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            path.removeLast(path.count)
                        }
                    } else {
                        errorMessage = response.message ?? "Unknown error"
                    }
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }
}
