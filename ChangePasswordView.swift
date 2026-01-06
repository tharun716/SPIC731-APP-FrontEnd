import SwiftUI

struct ChangePasswordView: View {
    @Binding var path: NavigationPath
    
    // State for steps
    @State private var step = 1 // 1: Old Pass, 2: OTP, 3: New Pass
    
    // Inputs
    @State private var oldPassword = ""
    @State private var otp = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    
    // UI State
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showAlert = false
    @State private var successMessage = ""
    @State private var showSuccess = false
    
    // Debug OTP
    @State private var debugOtp = ""
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                
                // Header
                HStack {
                    Button {
                        path.removeLast()
                    } label: {
                        Image(systemName: "arrow.left")
                            .foregroundColor(.black)
                    }
                    
                    Text("Change Password")
                        .font(.headline)
                        .padding(.leading, 8)
                    
                    Spacer()
                }
                .padding()
                .background(Color.white)
                
                ScrollView {
                    VStack(spacing: 24) {
                        
                        // Progress Indicator
                        HStack(spacing: 4) {
                            stepIndicator(num: 1, title: "Verify", active: step >= 1)
                            Rectangle().fill(step >= 2 ? Color.blue : Color.gray.opacity(0.3)).frame(height: 2)
                            stepIndicator(num: 2, title: "OTP", active: step >= 2)
                            Rectangle().fill(step >= 3 ? Color.blue : Color.gray.opacity(0.3)).frame(height: 2)
                            stepIndicator(num: 3, title: "Reset", active: step >= 3)
                        }
                        .padding(.horizontal)
                        
                        // Step 1: Verify Old Password
                        if step == 1 {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Enter Current Password")
                                    .font(.headline)
                                
                                Text("To secure your account, please enter your current password.")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                SecureField("Current Password", text: $oldPassword)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.3)))
                                
                                Button(action: verifyOldPassword) {
                                    if isLoading {
                                        ProgressView().tint(.white)
                                    } else {
                                        Text("Verify & Send OTP")
                                    }
                                }
                                .buttonStyle(PrimaryButtonStyle())
                                .disabled(isLoading || oldPassword.isEmpty)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        
                        // Step 2: Enter OTP
                        if step == 2 {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Enter Verification Code")
                                    .font(.headline)
                                
                                Text("A verification code has been sent to your email.")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                if !debugOtp.isEmpty {
                                    Text("Debug OTP: \(debugOtp)")
                                        .font(.caption)
                                        .foregroundColor(.orange)
                                        .padding(8)
                                        .background(Color.orange.opacity(0.1))
                                        .cornerRadius(4)
                                }
                                
                                TextField("Enter 6-digit OTP", text: $otp)
                                    .keyboardType(.numberPad)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.3)))
                                
                                Button(action: { step = 3 }) {
                                    Text("Verify OTP")
                                }
                                .buttonStyle(PrimaryButtonStyle())
                                .disabled(otp.count != 6)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                        
                        // Step 3: New Password
                        if step == 3 {
                            VStack(alignment: .leading, spacing: 16) {
                                Text("Set New Password")
                                    .font(.headline)
                                
                                SecureField("New Password", text: $newPassword)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.3)))
                                
                                SecureField("Confirm New Password", text: $confirmPassword)
                                    .padding()
                                    .background(Color.white)
                                    .cornerRadius(8)
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.gray.opacity(0.3)))
                                
                                Button(action: updatePassword) {
                                    if isLoading {
                                        ProgressView().tint(.white)
                                    } else {
                                        Text("Update Password")
                                    }
                                }
                                .buttonStyle(PrimaryButtonStyle())
                                .disabled(isLoading || newPassword.isEmpty || confirmPassword.isEmpty)
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(12)
                        }
                    }
                    .padding()
                }
            }
        }
        .alert("Error", isPresented: $showAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .alert("Success", isPresented: $showSuccess) {
            Button("OK", role: .cancel) {
                path.removeLast()
            }
        } message: {
            Text(successMessage)
        }
    }
    
    func stepIndicator(num: Int, title: String, active: Bool) -> some View {
        VStack(spacing: 4) {
            Circle()
            .fill(active ? Color.blue : Color.gray.opacity(0.3))
            .frame(width: 24, height: 24)
            .overlay(Text("\(num)").font(.caption).foregroundColor(.white))
            
            Text(title)
                .font(.caption2)
                .foregroundColor(active ? .blue : .gray)
        }
    }
    
    // MARK: - API Calls
    
    func verifyOldPassword() {
        guard let userId = UserDefaults.standard.string(forKey: "userId") else { return }
        
        isLoading = true
        let params = ["user_id": userId, "old_password": oldPassword]
        
        // Using a custom struct for this specific response to capture debug_otp
        struct OTPResponse: Codable {
            let status: Bool
            let message: String?
            let debug_otp: String?
        }
        
        let url = ServiceApi.changePasswordRequest
        
        APIHandler.shared.postAPIValues(type: OTPResponse.self, apiUrl: url, formData: params) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        debugOtp = response.debug_otp ?? ""
                        step = 2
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
    
    func updatePassword() {
        guard let userId = UserDefaults.standard.string(forKey: "userId") else { return }
        
        if newPassword != confirmPassword {
            errorMessage = "Passwords do not match"
            showAlert = true
            return
        }
        
        if newPassword.count < 6 {
            errorMessage = "Password must be at least 6 characters"
            showAlert = true
            return
        }
        
        isLoading = true
        let params = ["user_id": userId, "otp": otp, "new_password": newPassword]
        
        let url = ServiceApi.changePasswordConfirm
        
        APIHandler.shared.postAPIValues(type: BasicAPIResponse.self, apiUrl: url, formData: params) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        successMessage = "Password updated successfully"
                        showSuccess = true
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

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .fontWeight(.semibold)
            .frame(maxWidth: .infinity)
            .padding()
            .background(configuration.isPressed ? Color.blue.opacity(0.8) : Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
    }
}
