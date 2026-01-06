
import SwiftUI

struct ForgotPasswordView: View {

    @Binding var path: NavigationPath

    @State private var email = ""
    @FocusState private var isInputFocused: Bool
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showAlert = false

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
                    
                    Text("Forgot Password")
                        .font(.headline)
                        .padding(.leading, 8)

                    Spacer()
                }
                .padding()
                .background(Color.white)

                VStack(spacing: 24) {
                    Spacer(minLength: 20)

                    // Title
                    Text("Reset Your Password")
                        .font(.title3)
                        .fontWeight(.semibold)

                    Text("Enter your registered email to receive OTP")
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    // Input Field
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Email Address")
                            .font(.caption)
                            .foregroundColor(.gray)

                        TextField("Enter your email", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .focused($isInputFocused)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3))
                            )
                    }

                    // Send OTP Button
                    Button {
                        sendOTP()
                    } label: {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Send OTP")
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
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Forgot Password"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
        }
    }

    // MARK: - Action
    func sendOTP() {
        guard !email.isEmpty else {
            errorMessage = "Please enter your email"
            showAlert = true
            return
        }
        
        isLoading = true
        
        let params: [String: Any] = ["email": email]
        
        // Custom response to capture debug_otp
        struct ForgotPasswordResponse: Codable {
            let status: Bool
            let message: String?
            let debug_otp: String?
        }
        
        APIHandler.shared.postAPIValues(
            type: ForgotPasswordResponse.self,
            apiUrl: ServiceApi.forgotPassword,
            formData: params
        ) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        UserDefaults.standard.set(email, forKey: "resetEmail")
                        // Store debug_otp for testing (when email not configured)
                        if let debugOtp = response.debug_otp {
                            UserDefaults.standard.set(debugOtp, forKey: "debugOTP")
                        }
                        path.append(AppRoute.otp)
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

//  forgot.swift
//  MilkApp
//
//  Created by SAIL on 27/12/25.
//

