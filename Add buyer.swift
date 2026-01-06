import SwiftUI

struct AddBuyerView: View {
    @Binding var path: NavigationPath

    // MARK: - Inputs
    @State private var buyerName = ""
    @State private var businessType = "Hotel"
    @State private var contactNumber = ""
    @State private var defaultRate = ""

    // Keyboard focus
    @FocusState private var isContactFocused: Bool
    @FocusState private var isRateFocused: Bool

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
                    Text("Add Buyer")
                        .font(.headline)
                        .padding(.leading, 8)

                    Spacer()
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 18) {

                        // Buyer Name
                        inputField(
                            title: "Buyer Name",
                            text: $buyerName,
                            placeholder: "Enter buyer’s name",
                            required: true
                        )

                        // Business Type
                        inputField(
                            title: "Business Type",
                            text: $businessType,
                            placeholder: "Hotel",
                            required: true
                        )

                        // Contact Number (Numeric Only)
                        numericInputField(
                            title: "Contact Number",
                            text: $contactNumber,
                            placeholder: "Enter mobile number",
                            keyboard: .numberPad,
                            focus: $isContactFocused
                        )

                        // Default Selling Rate (Numeric Only)
                        numericInputField(
                            title: "Default Selling Rate (₹ per litre)",
                            text: $defaultRate,
                            placeholder: "e.g. 50",
                            keyboard: .decimalPad,
                            focus: $isRateFocused
                        )
                        
                        if !errorMessage.isEmpty {
                            Text(errorMessage).foregroundColor(.red).font(.caption)
                        }

                        // Save Button
                        Button {
                            saveBuyer()
                        } label: {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Save Buyer")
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
                    }
                    .padding()
                }
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Success"), message: Text("Buyer added successfully"), dismissButton: .default(Text("OK")) {
                path.removeLast()
            })
        }
    }

    // MARK: - Normal Input Field
    func inputField(
        title: String,
        text: Binding<String>,
        placeholder: String,
        required: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
                if required {
                    Text("*")
                        .foregroundColor(.red)
                }
            }

            TextField(placeholder, text: text)
                .padding()
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3))
                )
        }
    }

    // MARK: - Numeric Input Field
    func numericInputField(
        title: String,
        text: Binding<String>,
        placeholder: String,
        keyboard: UIKeyboardType,
        focus: FocusState<Bool>.Binding
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)
                Text("*")
                    .foregroundColor(.red)
            }

            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .focused(focus)
                .onChange(of: text.wrappedValue) { _, newValue in
                    if keyboard == .numberPad {
                        text.wrappedValue = newValue.filter { "0123456789".contains($0) }
                    } else {
                        let filtered = newValue.filter { "0123456789.".contains($0) }
                        text.wrappedValue = filtered.components(separatedBy: ".").count <= 2
                            ? filtered
                            : String(filtered.dropLast())
                    }
                }
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") {
                            focus.wrappedValue = false
                        }
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3))
                )
        }
    }

    // MARK: - Save Action
    func saveBuyer() {
        guard !buyerName.isEmpty, !businessType.isEmpty, !contactNumber.isEmpty else {
            errorMessage = "Please fill all fields"
            return
        }
        
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else {
            errorMessage = "User not logged in"
            return
        }
        
        isLoading = true
        errorMessage = ""
        
        let params: [String: Any] = [
            "user_id": userId,
            "name": buyerName,
            "business_type": businessType,
            "mobile": contactNumber,
            "selling_rate": Double(defaultRate) ?? 0
        ]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.buyers,
            formData: params
        ) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        showAlert = true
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


