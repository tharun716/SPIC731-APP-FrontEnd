import SwiftUI

struct AddFarmerView: View {
    @Binding var path: NavigationPath

    // MARK: - Inputs
    @State private var farmerName = ""
    @State private var village = ""
    @State private var contactNumber = ""

    // Keyboard focus
    @FocusState private var isContactFocused: Bool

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
                    Text("Add Farmer")
                        .font(.headline)
                        .padding(.leading, 8)

                    Spacer()
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 18) {

                        // Farmer Name
                        inputField(
                            title: "Farmer Name",
                            text: $farmerName,
                            placeholder: "Enter farmer's full name",
                            required: true
                        )

                        // Village
                        inputField(
                            title: "Village",
                            text: $village,
                            placeholder: "Enter village name",
                            required: true
                        )

                        // Contact Number (Numeric Only)
                        numericInputField(
                            title: "Contact Number",
                            text: $contactNumber,
                            placeholder: "Enter mobile number",
                            focus: $isContactFocused
                        )

                        Spacer(minLength: 30)
                        
                        if !errorMessage.isEmpty {
                            Text(errorMessage).foregroundColor(.red).font(.caption)
                        }

                        // Save Button
                        Button {
                            saveFarmer()
                        } label: {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Save Farmer")
                                    .foregroundColor(.white)
                                    .fontWeight(.semibold)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.blue)
                                    .cornerRadius(10)
                            }
                        }
                        .disabled(isLoading)
                    }
                    .padding()
                }
            }
        }
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Success"), message: Text("Farmer added successfully"), dismissButton: .default(Text("OK")) {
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

    // MARK: - Numeric Input Field (Contact Number)
    func numericInputField(
        title: String,
        text: Binding<String>,
        placeholder: String,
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
                .keyboardType(.numberPad)
                .focused(focus)
                .onChange(of: text.wrappedValue) { _, newValue in
                    // Allow only digits
                    text.wrappedValue = newValue.filter {
                        "0123456789".contains($0)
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
    func saveFarmer() {
        guard !farmerName.isEmpty, !village.isEmpty, !contactNumber.isEmpty else {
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
            "name": farmerName,
            "village": village,
            "mobile": contactNumber
        ]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.farmers,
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

