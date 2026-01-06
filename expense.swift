import SwiftUI

// MARK: - Model

// MARK: - View
struct ExpensesView: View {
    @Binding var path: NavigationPath

    @State private var expenses: [Expense] = []
    @State private var isLoading = true
    @State private var errorMessage = ""
    
    var totalExpense: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        VStack {

            // Header
            HStack {
                Spacer()

                Text("Expenses")
                    .font(.headline)

                Spacer()

                Button(action: {
                    path.append(AppRoute.addexpense)
                }) {
                    Image(systemName: "plus")
                        .foregroundColor(.white)
                        .padding(8)
                        .background(Color.blue)
                        .clipShape(Circle())
                }
            }
            .padding()

            // Total Expense Card
            VStack(alignment: .leading, spacing: 6) {
                Text("Total Expenses")
                    .font(.caption)
                    .foregroundColor(.gray)

                Text("₹ \(String(format: "%.2f", totalExpense))")
                    .font(.title2)
                    .bold()

                Text("This Month")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white)
            .cornerRadius(12)
            .shadow(radius: 4)
            .padding(.horizontal)

            // Daily / Monthly Toggle (UI only)
            HStack {
                Text("Daily")
                    .font(.caption)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(20)

                Text("Monthly")
                    .font(.caption)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(.black)
                    .cornerRadius(20)

                Spacer()
            }
            .padding(.horizontal)
            .padding(.top, 8)

            // Expense List
            if isLoading {
                Spacer()
                ProgressView("Loading Expenses...")
                Spacer()
            } else if !errorMessage.isEmpty {
                Spacer()
                Text(errorMessage).foregroundColor(.red)
                Button("Retry") { fetchExpenses() }
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(expenses) { expense in
                            expenseRow(expense)
                        }
                    }
                    .padding()
                }
            }

            Spacer()

            bottomTabBar
                .edgesIgnoringSafeArea(.bottom)
        }
        .background(Color(.systemGroupedBackground))
        .onAppear(perform: fetchExpenses)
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
    
    func fetchExpenses() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        isLoading = true
        let url = ServiceApi.expenses + "?user_id=\(userId)"
        
        APIHandler.shared.getAPIValues(type: ExpenseResponse.self, apiUrl: url) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        self.expenses = response.expenses ?? []
                    } else {
                        self.errorMessage = response.message ?? "Failed to load expenses"
                    }
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Expense Row
    func expenseRow(_ expense: Expense) -> some View {
        Button {
            path.append(AppRoute.expenseDetail(expense: expense))
        } label: {
            HStack {

                Image(systemName: "creditcard.fill")
                    .foregroundColor(.red)
                    .padding(10)
                    .background(Color.red.opacity(0.1))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 4) {
                    Text(expense.title)
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text(expense.date)
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("₹ \(String(format: "%.0f", expense.amount))")
                        .font(.headline)
                        .foregroundColor(.primary)

                    if let desc = expense.notes, !desc.isEmpty {
                        Text(desc)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .lineLimit(1)
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.05), radius: 5)
        }
        .buttonStyle(PlainButtonStyle())
    }


}


//
//  expense.swift
//  MilkApp
//
//  Created by SAIL on 18/12/25.
//

