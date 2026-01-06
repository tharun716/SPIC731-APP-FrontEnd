import SwiftUI

struct SettingsView: View {
    @Binding var path: NavigationPath
    @State private var showLogoutAlert = false
    @State private var showDeleteAlert = false
    
    @AppStorage("userName") private var userName = "Guest"
    @AppStorage("businessName") private var businessName = "No Business Name"
    @AppStorage("userPhotoUrl") private var userPhotoUrl = ""
    
    // Stock data
    @State private var totalCollected: Double = 0
    @State private var totalSold: Double = 0
    @State private var currentStock: Double = 0

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Header
                HStack {
                    Text("Settings")
                        .font(.headline)

                    Spacer()
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 16) {

                        // MARK: - Profile Card
                        profileCard
                        
                        // MARK: - Stock Overview Card
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Overall Stock")
                                .font(.headline)
                            
                            HStack(spacing: 12) {
                                stockStatCard(title: "Collected", value: String(format: "%.1f L", totalCollected), color: .green)
                                stockStatCard(title: "Sold", value: String(format: "%.1f L", totalSold), color: .orange)
                                stockStatCard(title: "Available", value: String(format: "%.1f L", currentStock), color: .blue)
                            }
                        }
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)

                        // MARK: - Options
                        settingsOption(
                            icon: "pencil",
                            iconColor: .blue,
                            title: "Edit Profile"
                        ) {
                            path.append(AppRoute.edit)
                            print("Edit Profile tapped")
                        }

                        settingsOption(
                            icon: "list.bullet.rectangle.portrait",
                            iconColor: .orange,
                            title: "Mini Report"
                        ) {
                            path.append(AppRoute.miniReport)

                            print("Mini Report tapped")
                        }

                        settingsOption(
                            icon: "lock.rotation",
                            iconColor: .purple,
                            title: "Change Password"
                        ) {
                            path.append(AppRoute.changePassword)
                            print("Change Password tapped")
                        }

                        settingsOption(
                            icon: "arrow.right.square",
                            iconColor: .blue,
                            title: "Logout"
                        ) {
                            showLogoutAlert = true
                        }

                        // MARK: - Delete Account
                        deleteAccountOption
                    }
                    .padding()
                }

                // MARK: - Bottom Tab Bar
                bottomTabBar
                    .edgesIgnoringSafeArea(.bottom)
            }
        }
        .alert("Logout", isPresented: $showLogoutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Yes", role: .destructive) {
                performLogout()
            }
        } message: {
            Text("Are you sure you want to logout?")
        }
        .alert("Delete Account", isPresented: $showDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                performDeleteAccount()
            }
        } message: {
            Text("Are you sure you want to delete your account? This action cannot be undone.")
        }
        .onAppear {
            fetchProfile()
            fetchStock()
        }
    }
    
    // MARK: - Stock Stat Card
    func stockStatCard(title: String, value: String, color: Color) -> some View {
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
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
    
    func fetchStock() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        let url = ServiceApi.baseURL + "dashboard.php?user_id=\(userId)"
        
        APIHandler.shared.getAPIValues(type: DashboardResponse.self, apiUrl: url) { result in
            DispatchQueue.main.async {
                if case .success(let response) = result {
                    self.totalCollected = response.stock.collected
                    self.totalSold = response.stock.sold
                    self.currentStock = response.stock.current
                }
            }
        }
    }

    // MARK: - Profile Card
    var profileCard: some View {
        VStack(spacing: 8) {
            HStack(spacing: 12) {
                if !userPhotoUrl.isEmpty, let url = URL(string: userPhotoUrl) {
                    AsyncImage(url: url) { phase in
                        if let image = phase.image {
                            image
                                .resizable()
                                .scaledToFill()
                                .frame(width: 60, height: 60)
                                .clipShape(Circle())
                        } else {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.blue)
                        }
                    }
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.blue)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(userName)
                        .font(.headline)

                    Text(businessName)
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
    }

    // MARK: - Settings Option
    func settingsOption(
        icon: String,
        iconColor: Color,
        title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                .foregroundColor(iconColor)
                .frame(width: 30)

                Text(title)
                .foregroundColor(.black)

                Spacer()

                Image(systemName: "chevron.right")
                .foregroundColor(.gray)
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
    }

    // MARK: - Delete Account
    var deleteAccountOption: some View {
        Button {
            showDeleteAlert = true
        } label: {
            HStack {
                Image(systemName: "trash")
                    .foregroundColor(.red)
                    .frame(width: 30)

                Text("Delete Account")
                    .foregroundColor(.red)

                Spacer()
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
    }

    // MARK: - Logout Action
    func performLogout() {
        // Clear User Data
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "userId")
        defaults.removeObject(forKey: "userName")
        defaults.removeObject(forKey: "userEmail")
        defaults.removeObject(forKey: "businessName")
        defaults.removeObject(forKey: "userMobile")
        
        // Reset Navigation
        path = NavigationPath()
    }

    // MARK: - Delete Account Action
    func performDeleteAccount() {
        guard let userId = UserDefaults.standard.string(forKey: "userId") else { return }
        
        let params: [String: Any] = ["user_id": userId]
        
        APIHandler.shared.postAPIValues(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.deleteAccount,
            formData: params
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if response.status {
                        performLogout()
                    } else {
                        print("Delete failed: \(response.message ?? "Unknown error")")
                    }
                case .failure(let error):
                    print("Delete error: \(error.localizedDescription)")
                }
            }
        }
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
                // Already on Settings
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
    func fetchProfile() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        let url = ServiceApi.profile + "?user_id=\(userId)"
        
        APIHandler.shared.getAPIValues(type: LoginResponse.self, apiUrl: url) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if response.status, let user = response.user {
                        // Sync UserDefaults
                        UserDefaults.standard.set(user.name, forKey: "userName")
                        UserDefaults.standard.set(user.business_name, forKey: "businessName")
                        UserDefaults.standard.set(user.mobile, forKey: "userMobile")
                        UserDefaults.standard.set(user.email, forKey: "userEmail")
                        
                        if let photoUrl = user.photo_url {
                            UserDefaults.standard.set(photoUrl, forKey: "userPhotoUrl")
                            // Force update state if needed, though AppStorage handles it
                        }
                    }
                case .failure(let error):
                    print("Error fetching profile: \(error.localizedDescription)")
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView(path: .constant(NavigationPath()))
    }
}

