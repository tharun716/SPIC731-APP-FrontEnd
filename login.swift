import SwiftUI

struct Loginview: View {

    @Binding var path: NavigationPath

    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showAlert = false

    var body: some View {
        VStack(spacing: 24) {

            Spacer()

            Text("Welcome Back!")
                .font(.title2)
                .fontWeight(.semibold)

            Text("Login to your account")
                .font(.subheadline)
                .foregroundColor(.gray)

            // Email
            VStack(alignment: .leading, spacing: 6) {
                Text("Email Address *")
                    .font(.caption)
                    .foregroundColor(.gray)

                TextField("Enter your email", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
            }

            // Password
            VStack(alignment: .leading, spacing: 6) {
                Text("Password *")
                    .font(.caption)
                    .foregroundColor(.gray)

                SecureField("Enter password", text: $password)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(10)
            }

            // Forgot Password
            HStack {
                Spacer()
                Button("Forgot Password?") {
                    path.append(AppRoute.forgot)
                }
                .font(.caption)
                .foregroundColor(.blue)
            }

            // Login Button
            Button(action: performLogin) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Login")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(12)
            .disabled(isLoading)

            // Register
            HStack {
                Text("Don't have an account?")
                    .font(.footnote)

                Button("Sign Up") {
                    path.append(AppRoute.register)
                }
                .font(.footnote)
                .foregroundColor(.blue)
            }

            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .alert(isPresented: $showAlert) {
            Alert(
                title: Text("Login Failed"),
                message: Text(errorMessage),
                dismissButton: .default(Text("OK"))
            )
        }
    }

    // MARK: - LOGIN API CALL
    func performLogin() {

        guard !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter email and password"
            showAlert = true
            return
        }

        isLoading = true

        let params: [String: Any] = [
            "email": email,
            "password": password
        ]

        APIHandler.shared.postAPIValues(
            type: LoginResponse.self,
            apiUrl: ServiceApi.login,
            formData: params
        ) { result in

            DispatchQueue.main.async {
                isLoading = false

                switch result {
                case .success(let response):

                    if response.status, let user = response.user {

                        // Save user details
                        UserDefaults.standard.set(user.id, forKey: "userId")
                        UserDefaults.standard.set(user.name, forKey: "userName")
                        UserDefaults.standard.set(user.email, forKey: "userEmail")
                        UserDefaults.standard.set(user.business_name, forKey: "businessName")
                        
                        if let photoUrl = user.photo_url {
                            UserDefaults.standard.set(photoUrl, forKey: "userPhotoUrl")
                        }
                        
                        if let mobile = user.mobile {
                            UserDefaults.standard.set(mobile, forKey: "userMobile")
                        }

                        // Navigate to Home
                        path.append(AppRoute.home)

                    } else {
                        errorMessage = response.message ?? "Unknown error"
                        showAlert = true
                    }

                case .failure(let error):
                    errorMessage = error.localizedDescription
                    showAlert = true
                }
            }
        }
    }
}

