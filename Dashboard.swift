import SwiftUI

struct Dashboard: View {

    @Binding var path: NavigationPath
    
    @State private var dashboardData: DashboardResponse?
    @State private var isLoading = true
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            if isLoading {
                ProgressView("Loading Dashboard...")
            } else if !errorMessage.isEmpty {
                VStack {
                    Text("Error loading dashboard")
                    Text(errorMessage).font(.caption).foregroundColor(.red)
                    Button("Retry") { fetchDashboard() }
                }
            } else {
                VStack(spacing: 0) {

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Hello, \(dashboardData?.user.name ?? UserDefaults.standard.string(forKey: "userName") ?? "Vendor")")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Text(dashboardData?.user.business_name ?? "Milk Supply")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.blue)
                    .cornerRadius(18)
                    .padding()

                    // MARK: - Content
                    ScrollView(showsIndicators: false) {

                        // MARK: - Quick Access
                        VStack(alignment: .leading, spacing: 14) {
                            Text("Quick Access")
                                .font(.headline)
                                .padding(.horizontal)

                            LazyVGrid(
                                columns: [
                                    GridItem(.flexible(), spacing: 16),
                                    GridItem(.flexible(), spacing: 16),
                                    GridItem(.flexible(), spacing: 16)
                                ],
                                spacing: 16
                            ) {

                                quickButton(icon: "person.2.fill", title: "Farmers", bg: .green) {
                                    path.append(AppRoute.farmers)
                                }

                                quickButton(icon: "cart.fill", title: "Buyers", bg: .orange) {
                                    path.append(AppRoute.buyers)
                                }

                                quickButton(icon: "creditcard.fill", title: "Expenses", bg: .red) {
                                    path.append(AppRoute.expense)
                                }
                            }
                            .padding(.horizontal)
                        }
                        
                        // MARK: - Today's Stats
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Today's Overview")
                                .font(.headline)
                                .padding(.horizontal)
                            
                            HStack(spacing: 12) {
                                statCard(title: "Collected", value: String(format: "%.1f L", dashboardData?.today.collection.litres ?? 0), color: .green)
                                statCard(title: "Sold", value: String(format: "%.1f L", dashboardData?.today.sales.litres ?? 0), color: .orange)
                                statCard(title: "Stock", value: String(format: "%.1f L", dashboardData?.today.stock ?? 0), color: .blue)
                            }
                            .padding(.horizontal)
                        }
                        .padding(.top)

                        // MARK: - Recent Activity (Placeholder for now, or fetch from API if added)
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent Activity")
                                .font(.headline)
                                .padding(.horizontal)

                            Button {
                                path.append(AppRoute.report)
                            } label: {
                                recentRow(name: "Morning Collection", time: "Today", qty: String(format: "%.1f L", dashboardData?.today.collection.litres ?? 0))
                            }
                            .buttonStyle(PlainButtonStyle())

                            Button {
                                path.append(AppRoute.report)
                            } label: {
                                recentRow(name: "Morning Sales", time: "Today", qty: String(format: "%.1f L", dashboardData?.today.sales.litres ?? 0))
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.top)
                        .padding(.bottom, 12)
                    }

                    bottomTabBar
                        .padding(.bottom, 0)
                }
                .edgesIgnoringSafeArea(.bottom)
            }
        }
        .onAppear(perform: fetchDashboard)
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
    
    func fetchDashboard() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else {
            isLoading = false
            return
        }
        
        isLoading = true
        let url = ServiceApi.baseURL + "dashboard.php?user_id=\(userId)"
        
        APIHandler.shared.getAPIValues(type: DashboardResponse.self, apiUrl: url) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    self.dashboardData = response
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func statCard(title: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(radius: 1)
    }
}

// MARK: - Components

func quickButton(icon: String, title: String, bg: Color, action: @escaping () -> Void) -> some View {
    Button(action: action) {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(bg)
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, minHeight: 70)
        .background(Color.white)
        .cornerRadius(14)
        .shadow(radius: 2)
    }
}

func recentRow(name: String, time: String, qty: String) -> some View {
    HStack(spacing: 12) {
        Image(systemName: "drop.fill")
        .foregroundColor(.green)
        .frame(width: 36, height: 36)
        .background(Color.green.opacity(0.15))
        .cornerRadius(10)

        VStack(alignment: .leading, spacing: 4) {
            Text(name)
                .font(.subheadline)
                .fontWeight(.semibold)

            Text(time)
                .font(.caption)
                .foregroundColor(.gray)
        }

        Spacer()

        VStack(alignment: .trailing, spacing: 2) {
            Text(qty)
                .font(.subheadline)
                .fontWeight(.bold)

            Text("Collected")
                .font(.caption2)
                .foregroundColor(.green)
        }
    }
    .padding()
    .background(Color.white)
    .cornerRadius(14)
    .shadow(radius: 1)
    .padding(.horizontal)
}

func bottomButton(icon: String, title: String, action: @escaping () -> Void) -> some View {
    Button(action: action) {
        VStack(spacing: 4) {
            Image(systemName: icon)
            Text(title)
                .font(.caption)
        }
        .foregroundColor(.gray)
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(roundedRect: rect, byRoundingCorners: corners, cornerRadii: CGSize(width: radius, height: radius))
        return Path(path.cgPath)
    }
}
