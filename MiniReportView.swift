import SwiftUI

struct MiniReportView: View {
    @Binding var path: NavigationPath
    @State private var selectedTab = 0 // 0: Incoming, 1: Outgoing
    @State private var collections: [CollectionItem] = []
    @State private var sales: [SaleItem] = []
    @State private var isLoading = false
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Button {
                        path.removeLast()
                    } label: {
                        Image(systemName: "arrow.left")
                        .foregroundColor(.black)
                    }
                    Text("Mini Report")
                        .font(.headline)
                    Spacer()
                }
                .padding()
                .background(Color.white)

                // Segmented Control
                Picker("Report Type", selection: $selectedTab) {
                    Text("Incoming Milk").tag(0)
                    Text("Outgoing Milk").tag(1)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()

                if isLoading {
                    ProgressView()
                        .padding()
                } else if !errorMessage.isEmpty {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .padding()
                } else {
                    List {
                        if selectedTab == 0 {
                            ForEach(collections) { item in
                                incomingRow(item)
                            }
                        } else {
                            ForEach(sales) { item in
                                outgoingRow(item)
                            }
                        }
                    }
                    .listStyle(.plain)
                }
            }
        }
        .onAppear {
            fetchData()
        }
        .onChange(of: selectedTab) { _ in
            fetchData()
        }
    }

    func fetchData() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        isLoading = true
        errorMessage = ""
        
        if selectedTab == 0 {
            // Fetch Collections
            let url = ServiceApi.collection + "?user_id=\(userId)&limit=50"
            APIHandler.shared.getAPIValues(type: CollectionResponse.self, apiUrl: url) { result in
                DispatchQueue.main.async {
                    isLoading = false
                    switch result {
                    case .success(let response):
                        if response.status {
                            self.collections = response.collections ?? []
                        } else {
                            self.errorMessage = response.message ?? "Failed to load"
                        }
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                    }
                }
            }
        } else {
            // Fetch Sales
            let url = ServiceApi.sales + "?user_id=\(userId)&limit=50"
            APIHandler.shared.getAPIValues(type: SalesResponse.self, apiUrl: url) { result in
                DispatchQueue.main.async {
                    isLoading = false
                    switch result {
                    case .success(let response):
                        if response.status {
                            self.sales = response.sales ?? []
                        } else {
                            self.errorMessage = response.message ?? "Failed to load"
                        }
                    case .failure(let error):
                        self.errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }

    func incomingRow(_ item: CollectionItem) -> some View {
        Button {
            path.append(AppRoute.farmerDetail(farmerId: item.farmer_id))
        } label: {
            HStack {
                Image(systemName: "arrow.down.circle.fill")
                    .foregroundColor(.green)
                    .font(.title2)
                
                VStack(alignment: .leading) {
                    Text(item.farmer_name)
                        .font(.headline)
                        .foregroundColor(.black)
                    Text("\(item.date) • \(item.shift)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("\(String(format: "%.1f", item.litres)) L")
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                    Text("₹\(String(format: "%.0f", item.amount))")
                        .font(.caption)
                        .foregroundColor(item.payment_status == "paid" ? .green : .orange)
                }
            }
            .padding(.vertical, 4)
        }
    }

    func outgoingRow(_ item: SaleItem) -> some View {
        Button {
            path.append(AppRoute.buyerDetail(buyerId: item.buyer_id))
        } label: {
            HStack {
                Image(systemName: "arrow.up.circle.fill")
                    .foregroundColor(.blue)
                    .font(.title2)
                
                VStack(alignment: .leading) {
                    Text(item.buyer_name)
                        .font(.headline)
                        .foregroundColor(.black)
                    Text("\(item.date) • \(item.shift)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                VStack(alignment: .trailing) {
                    Text("\(String(format: "%.1f", item.litres)) L")
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                    Text("₹\(String(format: "%.0f", item.amount))")
                        .font(.caption)
                        .foregroundColor(item.payment_status == "paid" ? .green : .orange)
                }
            }
            .padding(.vertical, 4)
        }
    }
}
