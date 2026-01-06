import SwiftUI

// MARK: - Farmer Detail Response Model
struct FarmerDetailResponse: Codable {
    let status: Bool
    let message: String?
    let farmer: FarmerDetail?
    let collections: [FarmerCollectionEntry]?
    let summary: FarmerSummary?
}

struct FarmerDetail: Codable {
    let id: Int
    let name: String
    let village: String?
    let mobile: String?
}

struct FarmerSummary: Codable {
    let total_litres: Double
    let total_amount: Double
    let pending_amount: Double
    let paid_amount: Double
    let average_fat: Double
}

struct FarmerCollectionEntry: Codable, Identifiable, Hashable {
    var id: Int { collection_id }
    let collection_id: Int
    let date: String
    let shift: String
    let litres: Double
    let fat: Double?
    let snf: Double?
    let rate: Double
    let amount: Double
    let payment_status: String
}

// MARK: - View
struct FarmerDetailView: View {
    @Binding var path: NavigationPath
    let farmerId: Int
    
    @State private var farmer: FarmerDetail?
    @State private var collections: [FarmerCollectionEntry] = []
    @State private var summary: FarmerSummary?
    @State private var isLoading = true
    @State private var errorMessage = ""
    @State private var showPaymentAlert = false

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            if isLoading {
                ProgressView("Loading...")
            } else if !errorMessage.isEmpty {
                VStack {
                    Text("Error")
                    Text(errorMessage).font(.caption).foregroundColor(.red)
                    Button("Retry") { fetchFarmerDetails() }
                }
            } else {
                VStack(spacing: 16) {
                    
                    // Summary Card
                    VStack(spacing: 12) {
                        
                        HStack {
                            summaryItem(title: "Total Litres", value: String(format: "%.1f L", summary?.total_litres ?? 0))
                            summaryItem(title: "Average Fat", value: String(format: "%.2f %%", summary?.average_fat ?? 0))
                        }
                        
                        HStack {
                            summaryItem(title: "Total Amount", value: String(format: "₹ %.0f", summary?.total_amount ?? 0))
                            summaryItem(title: "Pending", value: String(format: "₹ %.0f", summary?.pending_amount ?? 0), isPending: true)
                        }
                        
                        if (summary?.pending_amount ?? 0) > 0 {
                            Button {
                                showPaymentAlert = true
                            } label: {
                                Text("Pending")
                                    .font(.headline)
                                    .foregroundColor(.red)
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 16)
                                    .background(Color.red.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        } else {
                            Text("Paid")
                                .font(.headline)
                                .foregroundColor(.green)
                                .padding(.vertical, 8)
                                .padding(.horizontal, 16)
                                .background(Color.green.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .shadow(radius: 5)
                    .padding(.horizontal)
                    .alert("Paid?", isPresented: $showPaymentAlert) {
                        Button("No", role: .cancel) { }
                        Button("Yes") {
                            markAsPaid()
                        }
                    } message: {
                        Text("Mark all pending amount as paid?")
                    }
                    
                    // Collection History Header
                    HStack {
                        Text("Collection History")
                            .font(.headline)
                        
                        Spacer()
                        
                        Text("\(collections.count) entries")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)
                    
                    // Collection List
                    if collections.isEmpty {
                        VStack {
                            Spacer()
                            Text("No collections yet")
                                .foregroundColor(.gray)
                            Spacer()
                        }
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(collections) { item in
                                    collectionRow(item)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    Spacer()
                }
            }
        }
        .navigationTitle(farmer?.name ?? "Farmer Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let farmer = farmer, let summary = summary, let url = pdfURL {
                ShareLink(item: url) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .onAppear(perform: fetchFarmerDetails)
    }
    
    @State private var pdfURL: URL?
    
    func generatePDF(farmer: FarmerDetail, collections: [FarmerCollectionEntry], summary: FarmerSummary) {
        if let url = PDFManager.shared.generateFarmerReportPDF(farmer: farmer, collections: collections, summary: summary) {
            self.pdfURL = url
        }
    }
    
    func fetchFarmerDetails() {
        isLoading = true
        errorMessage = ""
        
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else {
            errorMessage = "User ID not found."
            isLoading = false
            return
        }
        
        let url = ServiceApi.farmerDetail + "?user_id=\(userId)&farmer_id=\(farmerId)"
        
        APIHandler.shared.getAPIValues(type: FarmerDetailResponse.self, apiUrl: url) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        self.farmer = response.farmer
                        self.collections = response.collections ?? []
                        self.summary = response.summary
                        
                        // Generate PDF
                        if let farmer = response.farmer, let summary = response.summary {
                            self.generatePDF(farmer: farmer, collections: response.collections ?? [], summary: summary)
                        }
                    } else {
                        self.errorMessage = response.message ?? "Failed to load"
                    }
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func markAsPaid() {
        let params: [String: Any] = ["farmer_id": farmerId]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.updatePaymentStatus,
            formData: params
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if response.status {
                        fetchFarmerDetails() // Refresh data
                    } else {
                        errorMessage = response.message ?? "Update failed"
                    }
                case .failure(let error):
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Summary Item
    func summaryItem(title: String, value: String, isPending: Bool = false) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)

            Text(value)
                .font(.headline)
                .foregroundColor(.black)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Collection Row
    func collectionRow(_ entry: FarmerCollectionEntry) -> some View {
        Button {
            path.append(AppRoute.collectionDetail(entry: entry))
        } label: {
            HStack {

                Image(systemName: "drop.fill")
                    .foregroundColor(.blue)
                    .padding(10)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text("\(entry.litres, specifier: "%.1f") Litres")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("\(entry.date) - \(entry.shift)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("₹ \(String(format: "%.0f", entry.amount))")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(entry.payment_status.capitalized)
                        .font(.caption)
                        .foregroundColor(entry.payment_status == "paid" ? .green : .orange)
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 4)
        }
        .buttonStyle(PlainButtonStyle())
    }


}


