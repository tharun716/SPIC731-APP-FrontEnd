import SwiftUI

// MARK: - Buyer Detail Response Model
struct BuyerDetailResponse: Codable {
    let status: Bool
    let message: String?
    let buyer: BuyerDetail?
    let sales: [BuyerSaleEntry]?
    let summary: BuyerSummary?
}

struct BuyerDetail: Codable {
    let id: Int
    let name: String
    let address: String?
    let mobile: String?
}

struct BuyerSummary: Codable {
    let total_litres: Double
    let total_amount: Double
    let pending_amount: Double
    let paid_amount: Double
}

struct BuyerSaleEntry: Codable, Identifiable, Hashable {
    var id: Int { sale_id }
    let sale_id: Int
    let date: String
    let shift: String
    let litres: Double
    let rate: Double
    let amount: Double
    let payment_status: String
}

// MARK: - View
struct BuyerDetailView: View {
    @Binding var path: NavigationPath
    let buyerId: Int
    
    @State private var buyer: BuyerDetail?
    @State private var sales: [BuyerSaleEntry] = []
    @State private var summary: BuyerSummary?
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
                    Button("Retry") { fetchBuyerDetails() }
                }
            } else {
                VStack(spacing: 16) {
                    
                    // Summary Card
                    VStack(spacing: 12) {
                        
                        HStack {
                            summaryItem(title: "Total Litres", value: String(format: "%.1f L", summary?.total_litres ?? 0))
                            summaryItem(title: "Total Sales", value: String(format: "₹ %.0f", summary?.total_amount ?? 0))
                        }
                        
                        HStack {
                            summaryItem(title: "Paid", value: String(format: "₹ %.0f", summary?.paid_amount ?? 0))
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
                    
                    // Sales History Header
                    HStack {
                        Text("Sales History")
                            .font(.headline)
                        
                        Spacer()
                        
                        Text("\(sales.count) entries")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)
                    
                    // Sales List
                    if sales.isEmpty {
                        VStack {
                            Spacer()
                            Text("No sales yet")
                                .foregroundColor(.gray)
                            Spacer()
                        }
                    } else {
                        ScrollView {
                            VStack(spacing: 12) {
                                ForEach(sales) { item in
                                    saleRow(item)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    
                    Spacer()
                }
            }
        }
        .navigationTitle(buyer?.name ?? "Buyer Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let buyer = buyer, let summary = summary, let url = pdfURL {
                ShareLink(item: url) {
                    Image(systemName: "square.and.arrow.up")
                }
            }
        }
        .onAppear(perform: fetchBuyerDetails)
    }
    
    @State private var pdfURL: URL?
    
    func generatePDF(buyer: BuyerDetail, sales: [BuyerSaleEntry], summary: BuyerSummary) {
        if let url = PDFManager.shared.generateBuyerReportPDF(buyer: buyer, sales: sales, summary: summary) {
            self.pdfURL = url
        }
    }
    
    func fetchBuyerDetails() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        isLoading = true
        errorMessage = ""
        
        let url = ServiceApi.buyerDetail + "?user_id=\(userId)&buyer_id=\(buyerId)"
        
        APIHandler.shared.getAPIValues(type: BuyerDetailResponse.self, apiUrl: url) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        self.buyer = response.buyer
                        self.sales = response.sales ?? []
                        self.summary = response.summary
                        
                        // Generate PDF
                        if let buyer = response.buyer, let summary = response.summary {
                            self.generatePDF(buyer: buyer, sales: response.sales ?? [], summary: summary)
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
        let params: [String: Any] = ["buyer_id": buyerId]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.updateBuyerPaymentStatus,
            formData: params
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if response.status {
                        fetchBuyerDetails() // Refresh data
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

    // MARK: - Sale Row
    func saleRow(_ entry: BuyerSaleEntry) -> some View {
        Button {
            path.append(AppRoute.transactionDetail(entry: entry))
        } label: {
            HStack {

                Image(systemName: "cart.fill")
                    .foregroundColor(.green)
                    .padding(10)
                    .background(Color.green.opacity(0.1))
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


