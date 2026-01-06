//
//  register.swift
//  MilkApp
//
//  Created by SAIL on 24/12/25.
//
import SwiftUI

struct CreateAccountView: View {
    @Binding var path: NavigationPath

    @State private var vendorName = ""
    @State private var email = ""
    @State private var mobileNumber = ""
    @State private var password = ""
    @State private var villageName = ""
    
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showAlert = false
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                
                // MARK: - Top Bar
                HStack(spacing: 12) {
                    Text("Create Account")
                        .font(.headline)
                    Spacer()
                }
                .padding()
                .background(Color(.systemGroupedBackground))
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        
                        // Vendor Name
                        inputField(
                            title: "Vendor Name",
                            placeholder: "Enter your full name",
                            text: $vendorName
                        )
                        
                        // Email Address (Primary)
                        inputField(
                            title: "Email Address",
                            placeholder: "Enter your email",
                            text: $email,
                            keyboard: .emailAddress
                        )
                        
                        // Mobile Number (Optional)
                        inputField(
                            title: "Mobile Number (Optional)",
                            placeholder: "Enter mobile number",
                            text: $mobileNumber,
                            keyboard: .numberPad,
                            isRequired: false
                        )
                        
                        // Password
                        passwordField(
                            title: "Password",
                            placeholder: "Create a password (min 6 chars)",
                            text: $password
                        )
                        
                        // Village / Business
                        inputField(
                            title: "Village/Business Name",
                            placeholder: "Enter your village or business name",
                            text: $villageName
                        )
                        
                        // Create Account Button
                        Button(action: performRegistration) {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Create Account")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.top, 20)
                        .disabled(isLoading)
                    }
                    .padding()
                }
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Registration"), message: Text(errorMessage), dismissButton: .default(Text("OK")))
        }
    }
    
    func performRegistration() {
        guard !vendorName.isEmpty, !email.isEmpty, !password.isEmpty else {
            errorMessage = "Please fill in all required fields"
            showAlert = true
            return
        }
        
        if password.count < 6 {
            errorMessage = "Password must be at least 6 characters"
            showAlert = true
            return
        }
        
        // BACKEND INTEGRATION
        isLoading = true
        
        let params: [String: Any] = [
            "name": vendorName,
            "email": email,
            "password": password,
            "mobile": mobileNumber,
            "business_name": villageName
        ]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.register,
            formData: params
        ) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        errorMessage = "Registration successful! Please login."
                        showAlert = true
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                            path.removeLast()
                        }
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

// MARK: - Components

func inputField(
    title: String,
    placeholder: String,
    text: Binding<String>,
    keyboard: UIKeyboardType = .default,
    isRequired: Bool = true
) -> some View {
    VStack(alignment: .leading, spacing: 6) {
        HStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            if isRequired {
                Text("*")
                    .foregroundColor(.red)
                    .font(.caption)
            }
        }
        
        TextField(placeholder, text: text)
            .keyboardType(keyboard)
            .autocapitalization(keyboard == .emailAddress ? .none : .sentences)
            .padding()
            .background(Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3))
            )
    }
}

func passwordField(
    title: String,
    placeholder: String,
    text: Binding<String>
) -> some View {
    VStack(alignment: .leading, spacing: 6) {
        HStack {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            Text("*")
                .foregroundColor(.red)
                .font(.caption)
        }
        
        SecureField(placeholder, text: text)
            .padding()
            .background(Color.white)
            .cornerRadius(8)
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray.opacity(0.3))
            )
    }
}
