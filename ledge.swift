//
//  ledge.swift
//  MilkApp
//
//  Created by SAIL on 27/12/25.
//

import SwiftUI

enum LedgerType: String, CaseIterable {
    case farmer = "Farmer Ledger"
    case buyer = "Buyer Ledger"
}

struct LedgerView: View {
    @Binding var path: NavigationPath
    @State private var selectedLedger: LedgerType = .farmer
    @State private var farmerLedgerData: [LedgerItem] = []
    @State private var buyerLedgerData: [LedgerItem] = []

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Header
                VStack(spacing: 12) {
                    Text("Ledger")
                        .font(.headline)
                        .foregroundColor(.white)

                    ledgerSwitcher
                }
                .padding()
                .background(Color.blue)

                ScrollView {
                    VStack(spacing: 16) {

                        // Summary Card
                        summaryCard

                        // Ledger List
                        ledgerList
                    }
                    .padding()
                }

                .padding()
                
                Spacer()
                
                bottomTabBar
                    .edgesIgnoringSafeArea(.bottom)
            }
        }
        .onAppear(perform: fetchLedgerData)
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

    // MARK: - Ledger Switcher
    var ledgerSwitcher: some View {
        HStack(spacing: 10) {
            ForEach(LedgerType.allCases, id: \.self) { type in
                Button {
                    selectedLedger = type
                } label: {
                    Text(type.rawValue)
                        .font(.caption)
                        .foregroundColor(
                            selectedLedger == type ? .green : .white
                        )
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity)
                        .background(
                            selectedLedger == type
                            ? Color.white
                            : Color.white.opacity(0.25)
                        )
                        .cornerRadius(20)
                }
            }
        }
    }

    // MARK: - Summary Card
    var summaryCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Net Balance")
                .font(.caption)
                .foregroundColor(.gray)

            Text("₹\(String(format: "%.0f", netBalance))")
                .font(.title2)
                .fontWeight(.bold)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }

    // MARK: - Ledger List
    var ledgerList: some View {
        VStack(spacing: 12) {
            ForEach(ledgerData) { item in
                Button {
                    if selectedLedger == .farmer {
                        path.append(AppRoute.farmerDetail(farmerId: item.entityId))
                    } else {
                        path.append(AppRoute.buyerDetail(buyerId: item.entityId))
                    }
                } label: {
                    ledgerRow(item)
                }
                .buttonStyle(PlainButtonStyle())
            }
        }
    }

    func ledgerRow(_ item: LedgerItem) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(item.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                HStack(spacing: 6) {
                    Text(item.status)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(
                            item.status == "Paid"
                            ? Color.green.opacity(0.15)
                            : Color.orange.opacity(0.15)
                        )
                        .foregroundColor(
                            item.status == "Paid"
                            ? .green
                            : .orange
                        )
                        .cornerRadius(6)

                    Text(item.date)
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(item.amount)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(item.balance)
                    .font(.caption)
                    .foregroundColor(item.isCredit ? .green : .red)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }

    // MARK: - Data Fetching
    func fetchLedgerData() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        // Fetch Farmers
        let farmersUrl = ServiceApi.farmers + "?user_id=\(userId)"
        APIHandler.shared.getAPIValues(type: FarmerResponse.self, apiUrl: farmersUrl) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if let farmers = response.farmers {
                        self.farmerLedgerData = farmers.map { farmer in
                            LedgerItem(
                                entityId: farmer.id,
                                name: farmer.name,
                                date: "Today", // Placeholder as API doesn't give last transaction date yet
                                status: (farmer.pending_amount ?? 0) > 0 ? "Pending" : "Paid",
                                amount: String(format: "₹%.0f", abs(farmer.pending_amount ?? 0)),
                                balance: (farmer.pending_amount ?? 0) > 0 ? "- ₹\(String(format: "%.0f", farmer.pending_amount!))" : "₹0",
                                isCredit: (farmer.pending_amount ?? 0) <= 0
                            )
                        }
                    }
                case .failure(let error):
                    print("Error fetching farmers: \(error.localizedDescription)")
                }
            }
        }
        
        // Fetch Buyers
        let buyersUrl = ServiceApi.buyers + "?user_id=\(userId)"
        APIHandler.shared.getAPIValues(type: BuyerResponse.self, apiUrl: buyersUrl) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if let buyers = response.buyers {
                        self.buyerLedgerData = buyers.map { buyer in
                            LedgerItem(
                                entityId: buyer.id,
                                name: buyer.name,
                                date: "Today",
                                status: (buyer.pending_amount ?? 0) > 0 ? "Pending" : "Paid",
                                amount: String(format: "₹%.0f", abs(buyer.pending_amount ?? 0)),
                                balance: (buyer.pending_amount ?? 0) > 0 ? "+ ₹\(String(format: "%.0f", buyer.pending_amount!))" : "₹0",
                                isCredit: true
                            )
                        }
                    }
                case .failure(let error):
                    print("Error fetching buyers: \(error.localizedDescription)")
                }
            }
        }
    }
    
    // MARK: - Computed Properties
    var ledgerData: [LedgerItem] {
        selectedLedger == .farmer ? farmerLedgerData : buyerLedgerData
    }
    
    var netBalance: Double {
        let total = ledgerData.reduce(0) { sum, item in
            let amount = Double(item.amount.replacingOccurrences(of: "₹", with: "").replacingOccurrences(of: ",", with: "")) ?? 0
            return sum + amount
        }
        return total
    }
}

// MARK: - Model
struct LedgerItem: Identifiable {
    let id = UUID()
    let entityId: Int
    let name: String
    let date: String
    let status: String
    let amount: String
    let balance: String
    let isCredit: Bool
}
