import SwiftUI

struct TransactionDetailView: View {
    let entry: BuyerSaleEntry
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Header Icon
                    Image(systemName: "cart.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .foregroundColor(.green)
                        .padding()
                        .background(Color.green.opacity(0.1))
                        .clipShape(Circle())
                        .padding(.top, 40)
                    
                    Text("Transaction Details")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    // Details Card
                    VStack(spacing: 16) {
                        detailRow(title: "Date", value: entry.date)
                        Divider()
                        detailRow(title: "Shift", value: entry.shift)
                        Divider()
                        detailRow(title: "Litres", value: String(format: "%.1f L", entry.litres))
                        Divider()
                        detailRow(title: "Rate", value: String(format: "₹ %.2f", entry.rate))
                        Divider()
                        detailRow(title: "Total Amount", value: String(format: "₹ %.2f", entry.amount))
                        Divider()
                        detailRow(title: "Status", value: entry.payment_status.capitalized, isStatus: true)
                    }
                    .padding()
                    .background(Color.white)
                    .cornerRadius(16)
                    .padding(.horizontal)
                    
                    Spacer()
                }
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    func detailRow(title: String, value: String, isStatus: Bool = false) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .foregroundColor(isStatus ? (value.lowercased() == "paid" ? .green : .orange) : .primary)
        }
    }
}
