import SwiftUI

struct AddExpenseView: View {

    @Binding var path: NavigationPath

    // MARK: - Inputs
    @State private var category = "Transportation"
    @State private var amount = ""
    @State private var date = Date()
    @State private var notes = ""

    // Keyboard focus
    @FocusState private var isAmountFocused: Bool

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
                    Text("Add Expense")
                        .font(.headline)
                        .padding(.leading, 8)

                    Spacer()
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 18) {

                        // Expense Category
                        inputField(
                            title: "Expense Category",
                            text: $category,
                            placeholder: "Transportation",
                            required: true
                        )

                        // Amount (₹)
                        numericInputField(
                            title: "Amount (₹)",
                            text: $amount,
                            placeholder: "Enter amount",
                            focus: $isAmountFocused
                        )

                        // Date
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Date")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .fontWeight(.semibold)
                                Text("*")
                                    .foregroundColor(.red)
                            }

                            DatePicker(
                                "",
                                selection: $date,
                                displayedComponents: .date
                            )
                            .labelsHidden()
                            .padding()
                            .background(Color.white)
                            .cornerRadius(8)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.gray.opacity(0.3))
                            )
                        }

                        // Notes (Optional)
                        inputField(
                            title: "Notes (Optional)",
                            text: $notes,
                            placeholder: "Add any notes about this expense",
                            required: false
                        )
                        
                        if !errorMessage.isEmpty {
                            Text(errorMessage).foregroundColor(.red).font(.caption)
                        }

                        Spacer(minLength: 30)

                        // Save Button
                        Button {
                            saveExpense()
                        } label: {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Save Expense")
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
            Alert(title: Text("Success"), message: Text("Expense added successfully"), dismissButton: .default(Text("OK")) {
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
                    .fontWeight(.semibold)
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

    // MARK: - Numeric Input Field (Amount)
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
                    .fontWeight(.semibold)
                Text("*")
                    .foregroundColor(.red)
            }

            TextField(placeholder, text: text)
                .keyboardType(.decimalPad)
                .focused(focus)
                .onChange(of: text.wrappedValue) { _, newValue in
                    // Allow only numbers and one decimal
                    let filtered = newValue.filter {
                        "0123456789.".contains($0)
                    }
                    if filtered.components(separatedBy: ".").count <= 2 {
                        text.wrappedValue = filtered
                    } else {
                        text.wrappedValue = String(filtered.dropLast())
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
    func saveExpense() {
        guard !category.isEmpty, !amount.isEmpty else {
            errorMessage = "Please fill required fields"
            return
        }
        
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else {
            errorMessage = "User not logged in"
            return
        }
        
        isLoading = true
        errorMessage = ""
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let params: [String: Any] = [
            "user_id": userId,
            "category": category,
            "title": category, // Using category as title since UI has only one field
            "amount": Double(amount) ?? 0,
            "date": dateFormatter.string(from: date),
            "notes": notes
        ]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.expenses,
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

