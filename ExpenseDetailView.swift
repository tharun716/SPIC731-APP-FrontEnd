import SwiftUI

struct ExpenseDetailView: View {
    let expense: Expense
    
    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 20) {
                    
                    // Header Icon
                    Image(systemName: "creditcard.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 60, height: 60)
                        .foregroundColor(.red)
                        .padding()
                        .background(Color.red.opacity(0.1))
                        .clipShape(Circle())
                        .padding(.top, 40)
                    
                    Text("Expense Details")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    // Details Card
                    VStack(spacing: 16) {
                        detailRow(title: "Title", value: expense.title)
                        Divider()
                        detailRow(title: "Date", value: expense.date)
                        Divider()
                        detailRow(title: "Amount", value: String(format: "₹ %.2f", expense.amount))
                        
                        if let desc = expense.notes, !desc.isEmpty {
                            Divider()
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Description")
                                    .foregroundColor(.gray)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text(desc)
                                    .fontWeight(.medium)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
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
    
    func detailRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .fontWeight(.medium)
                .foregroundColor(.primary)
        }
    }
}
