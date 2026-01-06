import SwiftUI

struct MilkCollectionEntryView: View {
    @Binding var path: NavigationPath

    // MARK: - Inputs
    @State private var selectedFarmerId: Int = 0
    @State private var date = Date()
    @State private var litres = ""
    @State private var fat = ""
    @State private var snf = ""
    @State private var fatRateInput = "7.0"
    @State private var snfRateInput = "3.0"

    @State private var isPaid = true
    
    // Data
    @State private var farmers: [Farmer] = []
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showAlert = false

    // MARK: - Keyboard Focus
    @FocusState private var isLitresFocused: Bool
    @FocusState private var isFatFocused: Bool
    @FocusState private var isSnfFocused: Bool
    @FocusState private var isFatRateFocused: Bool
    @FocusState private var isSnfRateFocused: Bool

    // MARK: - Rate Constants
    // MARK: - Rate Constants (Removed fixed constants, using inputs)

    // MARK: - Safe Double Values
    var litresValue: Double { Double(litres) ?? 0 }
    var fatValue: Double { Double(fat) ?? 0 }
    var snfValue: Double { Double(snf) ?? 0 }
    var fatRateValue: Double { Double(fatRateInput) ?? 0 }
    var snfRateValue: Double { Double(snfRateInput) ?? 0 }

    // MARK: - Calculations
    var finalRatePerLitre: Double {
        (fatValue * fatRateValue) + (snfValue * snfRateValue)
    }

    var totalBill: Double {
        litresValue * finalRatePerLitre
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Header
                HStack {
                    Text("Milk Collection Entry")
                        .font(.headline)
                        .padding(.leading, 8)

                    Spacer()
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 18) {

                        // Farmer Picker
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Select Farmer")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text("*")
                                    .foregroundColor(.red)
                            }
                            
                            Menu {
                                ForEach(farmers) { farmer in
                                    Button(farmer.name) {
                                        selectedFarmerId = farmer.id
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(selectedFarmerId == 0 ? "Select Farmer" : (farmers.first(where: { $0.id == selectedFarmerId })?.name ?? "Unknown"))
                                        .foregroundColor(selectedFarmerId == 0 ? .gray : .black)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .foregroundColor(.gray)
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

                        // Date
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Date")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text("*")
                                    .foregroundColor(.red)
                            }

                            DatePicker("", selection: $date, displayedComponents: .date)
                                .labelsHidden()
                                .padding()
                                .background(Color.white)
                                .cornerRadius(8)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.gray.opacity(0.3))
                                )
                        }

                        // MARK: - Milk Quantity (Numeric Only)
                        VStack(spacing: 6) {
                            TextField("0.0", text: $litres)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 36, weight: .bold))
                                .multilineTextAlignment(.center)
                                .focused($isLitresFocused)
                                .onChange(of: litres) { _, newValue in
                                    litres = filterDecimalInput(newValue)
                                }

                            Text("Enter milk quantity (litres)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, minHeight: 100)
                        .background(Color.blue.opacity(0.15))
                        .cornerRadius(12)

                        // MARK: - FAT & SNF (Numeric Only)
                        HStack(spacing: 12) {
                            numericInputField(
                                title: "FAT %",
                                text: $fat,
                                placeholder: "e.g. 4.2",
                                focus: $isFatFocused
                            )

                            numericInputField(
                                title: "SNF %",
                                text: $snf,
                                placeholder: "e.g. 8.6",
                                focus: $isSnfFocused
                            )
                        }

                        // MARK: - Rates (Numeric Only)
                        HStack(spacing: 12) {
                            numericInputField(
                                title: "Fat Rate (₹)",
                                text: $fatRateInput,
                                placeholder: "7.0",
                                focus: $isFatRateFocused
                            )

                            numericInputField(
                                title: "SNF Rate (₹)",
                                text: $snfRateInput,
                                placeholder: "3.0",
                                focus: $isSnfRateFocused
                            )
                        }

                        // MARK: - Rate & Total
                        VStack(spacing: 10) {
                            infoRow(
                                title: "Final Rate / Litre",
                                value: "₹" + String(format: "%.2f", finalRatePerLitre)
                            )

                            infoRow(
                                title: "Total Bill",
                                value: "₹" + String(format: "%.2f", totalBill)
                            )
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)

                        // MARK: - Payment Status
                        HStack(spacing: 12) {
                            paymentOption(
                                title: "Paid",
                                isSelected: isPaid,
                                icon: "checkmark.circle.fill"
                            ) {
                                isPaid = true
                            }

                            paymentOption(
                                title: "Pending",
                                isSelected: !isPaid,
                                icon: "xmark.circle.fill"
                            ) {
                                isPaid = false
                            }
                        }
                        
                        if !errorMessage.isEmpty {
                            Text(errorMessage).foregroundColor(.red).font(.caption)
                        }

                        Button {
                            saveCollection()
                        } label: {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Save Collection")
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
                .toolbar {
                    ToolbarItemGroup(placement: .keyboard) {
                        Spacer()
                        Button("Done") {
                            isLitresFocused = false
                            isFatFocused = false
                            isSnfFocused = false
                            isFatRateFocused = false
                            isSnfRateFocused = false
                        }
                    }
                }
            }
        }
        .onAppear(perform: fetchFarmers)
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Success"), message: Text("Collection saved successfully"), dismissButton: .default(Text("OK")) {
                path.removeLast()
            })
        }
    }
    
    func fetchFarmers() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        let url = ServiceApi.farmers + "?user_id=\(userId)"
        APIHandler.shared.getAPIValues(type: FarmerResponse.self, apiUrl: url) { result in
            DispatchQueue.main.async {
                if case .success(let response) = result {
                    self.farmers = response.farmers ?? []
                }
            }
        }
    }

    // MARK: - Normal Input Field
    func inputField(
        title: String,
        text: Binding<String>,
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

            TextField("", text: text)
                .padding()
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3))
                )
        }
    }

    // MARK: - Numeric Input Field (FAT / SNF / RATE)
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
                .keyboardType(.decimalPad)
                .focused(focus)
                .onChange(of: text.wrappedValue) { _, newValue in
                    text.wrappedValue = filterDecimalInput(newValue)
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

    // MARK: - Info Row (FIXED)
    func infoRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }

    // MARK: - Payment Option (FIXED)
    func paymentOption(
        title: String,
        isSelected: Bool,
        icon: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .foregroundColor(isSelected ? .green : .gray)
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                isSelected ? Color.green.opacity(0.15) : Color.white
            )
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        isSelected ? Color.green : Color.gray.opacity(0.3)
                    )
            )
        }
    }

    // MARK: - Helpers
    func filterDecimalInput(_ value: String) -> String {
        let filtered = value.filter { "0123456789.".contains($0) }
        return filtered.components(separatedBy: ".").count <= 2
            ? filtered
            : String(filtered.dropLast())
    }

    @ToolbarContentBuilder
    func keyboardDoneButton(action: @escaping () -> Void) -> some ToolbarContent {
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button("Done", action: action)
        }
    }

    // MARK: - Save Action
    func saveCollection() {
        guard selectedFarmerId > 0, !litres.isEmpty, !fat.isEmpty, !snf.isEmpty, !fatRateInput.isEmpty, !snfRateInput.isEmpty else {
            errorMessage = "Please fill all fields"
            return
        }
        
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        isLoading = true
        errorMessage = ""
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let params: [String: Any] = [
            "user_id": userId,
            "farmer_id": selectedFarmerId,
            "date": dateFormatter.string(from: date),
            "shift": "Morning",
            "litres": litresValue,
            "fat": fatValue,
            "snf": snfValue,
            "rate": finalRatePerLitre,
            "total_amount": totalBill,
            "payment_status": isPaid ? "paid" : "pending"
        ]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.collection,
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
