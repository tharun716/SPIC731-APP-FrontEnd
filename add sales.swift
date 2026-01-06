import SwiftUI

struct AddSalesEntryView: View {
    @Binding var path: NavigationPath

    // MARK: - Inputs
    @State private var selectedBuyerId: Int = 0
    @State private var litres = ""
    @State private var ratePerLitre = ""

    @State private var isPaid = true
    
    // Data
    @State private var buyers: [Buyer] = []
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var showAlert = false

    // Keyboard focus
    @FocusState private var isLitresFocused: Bool
    @FocusState private var isRateFocused: Bool

    // MARK: - Safe Double Values
    var litresValue: Double { Double(litres) ?? 0 }
    var rateValue: Double { Double(ratePerLitre) ?? 0 }

    // MARK: - Calculations
    var totalBill: Double {
        litresValue * rateValue
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Header
                HStack {
                   

                    Text("Add Sales Entry")
                        .font(.headline)
                        .padding(.leading, 8)

                    Spacer()
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 18) {

                        // Buyer Picker
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Select Buyer")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text("*")
                                    .foregroundColor(.red)
                            }
                            
                            Menu {
                                ForEach(buyers) { buyer in
                                    Button(buyer.name) {
                                        selectedBuyerId = buyer.id
                                        // Auto-populate rate
                                        if let rate = buyer.selling_rate, rate > 0 {
                                            ratePerLitre = String(format: "%.0f", rate) // Or %.2f if decimals needed
                                        }
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(selectedBuyerId == 0 ? "Select Buyer" : (buyers.first(where: { $0.id == selectedBuyerId })?.name ?? "Unknown"))
                                        .foregroundColor(selectedBuyerId == 0 ? .gray : .black)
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

                        // MARK: - Litres Sold (FIXED BIG INPUT)
                        VStack(spacing: 6) {
                            TextField("0.0", text: $litres)
                                .keyboardType(.decimalPad)
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .focused($isLitresFocused)
                                .onChange(of: litres) { _, newValue in
                                    let filtered = newValue.filter {
                                        "0123456789.".contains($0)
                                    }
                                    if filtered.components(separatedBy: ".").count <= 2 {
                                        litres = filtered
                                    } else {
                                        litres = String(filtered.dropLast())
                                    }
                                }
                                .toolbar {
                                    ToolbarItemGroup(placement: .keyboard) {
                                        Spacer()
                                        Button("Done") {
                                            isLitresFocused = false
                                        }
                                    }
                                }

                            Text("Enter milk quantity in litres")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, minHeight: 100)
                        .background(Color.gray.opacity(0.12))
                        .cornerRadius(12)

                        // MARK: - Rate per litre
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Rate per litre (₹)")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text("*")
                                    .foregroundColor(.red)
                            }

                            TextField("Enter rate", text: $ratePerLitre)
                                .keyboardType(.decimalPad)
                                .focused($isRateFocused)
                                .onChange(of: ratePerLitre) { _, newValue in
                                    let filtered = newValue.filter {
                                        "0123456789.".contains($0)
                                    }
                                    if filtered.components(separatedBy: ".").count <= 2 {
                                        ratePerLitre = filtered
                                    } else {
                                        ratePerLitre = String(filtered.dropLast())
                                    }
                                }
                                .toolbar {
                                    ToolbarItemGroup(placement: .keyboard) {
                                        Spacer()
                                        Button("Done") {
                                            isRateFocused = false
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

                        // MARK: - Summary
                        VStack(spacing: 10) {
                            infoRow(
                                title: "Rate per litre",
                                value: "₹" + String(format: "%.2f", rateValue)
                            )

                            infoRow(
                                title: "Quantity",
                                value: "\(String(format: "%.2f", litresValue)) litres"
                            )

                            infoRow(
                                title: "Total Bill",
                                value: "₹" + String(format: "%.2f", totalBill),
                                bold: true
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
                            ) { isPaid = true }

                            paymentOption(
                                title: "Pending",
                                isSelected: !isPaid,
                                icon: "xmark.circle.fill"
                            ) { isPaid = false }
                        }
                        
                        if !errorMessage.isEmpty {
                            Text(errorMessage).foregroundColor(.red).font(.caption)
                        }

                        // Save Button
                        Button {
                            saveSales()
                        } label: {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Save Sales Entry")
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
        .onAppear(perform: fetchBuyers)
        .alert(isPresented: $showAlert) {
            Alert(title: Text("Success"), message: Text("Sales entry saved successfully"), dismissButton: .default(Text("OK")) {
                path.removeLast()
            })
        }
    }
    
    func fetchBuyers() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        let url = ServiceApi.buyers + "?user_id=\(userId)"
        APIHandler.shared.getAPIValues(type: BuyerResponse.self, apiUrl: url) { result in
            DispatchQueue.main.async {
                if case .success(let response) = result {
                    self.buyers = response.buyers ?? []
                }
            }
        }
    }

    // MARK: - Reusable Input Field
    func inputField(
        title: String,
        text: Binding<String>,
        required: Bool,
        placeholder: String = ""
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

    // MARK: - Info Row
    func infoRow(title: String, value: String, bold: Bool = false) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .fontWeight(bold ? .bold : .semibold)
        }
    }

    // MARK: - Payment Option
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
            .background(isSelected ? Color.green.opacity(0.15) : Color.white)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.green : Color.gray.opacity(0.3))
            )
        }
    }

    // MARK: - Save Action
    func saveSales() {
        guard selectedBuyerId > 0, !litres.isEmpty, !ratePerLitre.isEmpty else {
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
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        let params: [String: Any] = [
            "user_id": userId,
            "buyer_id": selectedBuyerId,
            "date": dateFormatter.string(from: Date()),
            "shift": "Morning",
            "litres": litresValue,
            "rate": rateValue,
            "total_amount": totalBill,
            "payment_status": isPaid ? "paid" : "pending"
        ]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.sales,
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
