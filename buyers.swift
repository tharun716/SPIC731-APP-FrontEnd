import SwiftUI

// MARK: - Model

// MARK: - View
struct BuyersView: View {
    @Binding var path: NavigationPath
    
    @State private var searchText: String = ""
    @State private var buyers: [Buyer] = []
    @State private var isLoading = true
    @State private var errorMessage = ""
    
    var filteredBuyers: [Buyer] {
        if searchText.isEmpty {
            return buyers
        } else {
            return buyers.filter {
                $0.name.lowercased().contains(searchText.lowercased())
            }
        }
    }
    
    var body: some View {
        VStack {
            // Header
            HStack {
                Spacer()
                Text("Buyers")
                    .font(.headline)
                Spacer()
                Button(action: {
                    path.append(AppRoute.addbuyer)
                }) {
                    Image(systemName: "plus")
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.blue)
                        .clipShape(Circle())
                }
            }
            .padding()
            
            // Search Bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                TextField("Search buyers...", text: $searchText)
            }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
            .padding(.horizontal)
            
            // Buyers List
            if isLoading {
                Spacer()
                ProgressView("Loading Buyers...")
                Spacer()
            } else if !errorMessage.isEmpty {
                Spacer()
                Text(errorMessage).foregroundColor(.red)
                Button("Retry") { fetchBuyers() }
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(filteredBuyers) { buyer in
                            Button {
                                path.append(AppRoute.buyerDetail(buyerId: buyer.id))
                            } label: {
                                buyerRow(buyer)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding()
                }
            }

            Spacer()
            Spacer()
            bottomTabBar
                .edgesIgnoringSafeArea(.bottom)
        }
        .background(Color(.systemGroupedBackground))
        .onAppear(perform: fetchBuyers)
    }
    
    // MARK: - Bottom Tab Bar
    var bottomTabBar: some View {
        HStack(spacing: 0) {
            // Home
            tabBarButton(icon: "house", title: "Home") {
                path.append(AppRoute.home)
            }
            .frame(maxWidth: .infinity)
            
            // Reports
            tabBarButton(icon: "chart.bar", title: "Reports") {
                path.append(AppRoute.report)
            }
            .frame(maxWidth: .infinity)
            
            // Add Button (Center)
            Button {
                path.append(AppRoute.entry)
            } label: {
                VStack(spacing: 4) {
                    Color.clear
                        .frame(height: 24)
                    
                    Text("Add")
                        .font(.caption2)
                        .foregroundColor(.blue)
                }
                .frame(maxWidth: .infinity)
                .overlay(
                    ZStack {
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 60, height: 60)
                            .shadow(color: .blue.opacity(0.4), radius: 6, x: 0, y: 5)
                        
                        Image(systemName: "plus")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .offset(y: -28)
                )
            }
            .frame(maxWidth: .infinity)
            
            // Ledger
            tabBarButton(icon: "book.closed", title: "Ledger") {
                path.append(AppRoute.ledge)
            }
            .frame(maxWidth: .infinity)
            
            // Settings
            tabBarButton(icon: "gearshape", title: "Settings") {
                path.append(AppRoute.settings)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 16) // Reduced padding to allow more space
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(
            Color.white
                .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: -5)
        )
    }
    
    func tabBarButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .frame(height: 24) // Fixed height for alignment
                
                Text(title)
                    .font(.caption2)
            }
            .foregroundColor(.gray)
            .frame(maxWidth: .infinity)
        }
    }
    
    func fetchBuyers() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        isLoading = true
        let url = ServiceApi.buyers + "?user_id=\(userId)"
        
        APIHandler.shared.getAPIValues(type: BuyerResponse.self, apiUrl: url) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        self.buyers = response.buyers ?? []
                    } else {
                        self.errorMessage = response.message ?? "Failed to load buyers"
                    }
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    // MARK: - Buyer Row
    func buyerRow(_ buyer: Buyer) -> some View {
        HStack {
            Image(systemName: "cart.fill")
                .foregroundColor(.green)
                .padding(10)
                .background(Color.green.opacity(0.1))
                .clipShape(Circle())
            VStack(alignment: .leading, spacing: 6) {
                Text(buyer.name)
                    .font(.headline)
                Text(buyer.type ?? "Unknown")
                    .font(.caption)
                    .foregroundColor(.purple)
            }
            Spacer()
            
            if let pending = buyer.pending_amount, pending > 0 {
                Text("₹ \(String(format: "%.0f", pending))")
                    .font(.caption)
                    .foregroundColor(.red)
            } else {
                Text("Paid")
                    .font(.caption)
                    .foregroundColor(.green)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5)
    }
    

}
