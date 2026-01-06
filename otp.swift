import SwiftUI

struct OTPVerificationView: View {
    @Binding var path: NavigationPath

    @State private var otpCode = ""
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showAlert = false
    
    // Get email from previous screen
    let email = UserDefaults.standard.string(forKey: "resetEmail") ?? ""
    
    // Debug OTP for testing
    let debugOTP = UserDefaults.standard.string(forKey: "debugOTP") ?? ""

    var body: some View {
        VStack(spacing: 24) {

            Spacer().frame(height: 20)

            // Title
            Text("Verify Your Email")
                .font(.title3)
                .fontWeight(.semibold)

            Text("We have sent a 6-digit code to \(email)")
                .font(.footnote)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            // Debug OTP Display - TAP TO AUTO-FILL
            if !debugOTP.isEmpty {
                VStack(spacing: 4) {
                    Text("🧪 Tap to auto-fill OTP")
                        .font(.caption)
                        .foregroundColor(.orange)
                    Text(debugOTP)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(8)
                }
                .onTapGesture {
                    otpCode = debugOTP
                }
            }

            // Single OTP Text Field (easier to use)
            VStack(spacing: 8) {
                TextField("Enter 6-digit OTP", text: $otpCode)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.center)
                    .font(.title2)
                    .fontWeight(.bold)
                    .tracking(8)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .onChange(of: otpCode) { _, newValue in
                        // Allow only 6 digits
                        let filtered = newValue.filter { $0.isNumber }
                        if filtered.count <= 6 {
                            otpCode = filtered
                        } else {
                            otpCode = String(filtered.prefix(6))
                        }
                    }
                
                Text("\(otpCode.count)/6 digits")
                    .font(.caption)
                    .foregroundColor(otpCode.count == 6 ? .green : .gray)
            }
            .padding(.horizontal)

            // Verify Button
            Button(action: verifyOTP) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                } else {
                    Text("Verify OTP")
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(otpCode.count == 6 ? Color.blue : Color.gray)
                        .cornerRadius(12)
                }
            }
            .padding(.top, 10)
            .disabled(isLoading || otpCode.count != 6)

            // Resend OTP
            HStack(spacing: 4) {
                Text("Didn't receive the code?")
                    .font(.footnote)
                    .foregroundColor(.gray)

                Button("Resend OTP") {
                    resendOTP()
                }
                .font(.footnote)
                .foregroundColor(.blue)
            }

            Spacer()
        }
        .padding()
        .navigationTitle("OTP Verification")
        .navigationBarTitleDisplayMode(.inline)
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Verification"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
        }
    }

    // MARK: - Actions
    private func verifyOTP() {
        guard otpCode.count == 6 else {
            errorMessage = "Please enter complete 6-digit OTP"
            showAlert = true
            return
        }
        
        isLoading = true
        
        let params: [String: Any] = [
            "email": email,
            "otp": otpCode
        ]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.verifyOtp,
            formData: params
        ) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        UserDefaults.standard.set(otpCode, forKey: "verifiedOTP")
                        path.append(AppRoute.reset)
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

    private func resendOTP() {
        // Custom response to capture debug_otp
        struct ForgotPasswordResponse: Codable {
            let status: Bool
            let message: String?
            let debug_otp: String?
        }
        
        let params: [String: Any] = ["email": email]
        APIHandler.shared.postAPIValues(
            type: ForgotPasswordResponse.self,
            apiUrl: ServiceApi.forgotPassword,
            formData: params
        ) { result in
            DispatchQueue.main.async {
                if case .success(let response) = result {
                    if let newOtp = response.debug_otp {
                        UserDefaults.standard.set(newOtp, forKey: "debugOTP")
                        otpCode = newOtp // Auto-fill new OTP
                    }
                    errorMessage = response.message ?? "OTP resent successfully"
                    showAlert = true
                }
            }
        }
    }
}
