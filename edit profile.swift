import SwiftUI
import PhotosUI

struct EditProfileView: View {
    @Binding var path: NavigationPath

    @State private var vendorName = UserDefaults.standard.string(forKey: "userName") ?? ""
    @State private var businessName = UserDefaults.standard.string(forKey: "businessName") ?? ""
    @State private var mobileNumber = UserDefaults.standard.string(forKey: "userMobile") ?? ""
    @State private var email = UserDefaults.standard.string(forKey: "userEmail") ?? ""
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImage: Image?
    @State private var selectedImageData: Data?
    @AppStorage("userPhotoUrl") private var userPhotoUrl = ""

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Top Bar
                HStack {
                    

                    Text("Edit Profile")
                        .font(.headline)
                        .padding(.leading, 8)

                    Spacer()
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 20) {

                        // MARK: - Profile Image
                        PhotosPicker(selection: $selectedItem, matching: .images) {
                            ZStack(alignment: .bottomTrailing) {
                                if let selectedImage {
                                    selectedImage
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 90, height: 90)
                                        .clipShape(Circle())
                                } else if !userPhotoUrl.isEmpty, let url = URL(string: userPhotoUrl) {
                                    AsyncImage(url: url) { phase in
                                        if let image = phase.image {
                                            image
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 90, height: 90)
                                                .clipShape(Circle())
                                        } else {
                                            Circle()
                                                .fill(Color.blue.opacity(0.1))
                                                .frame(width: 90, height: 90)
                                                .overlay(
                                                    Image(systemName: "person")
                                                        .font(.system(size: 36))
                                                        .foregroundColor(.blue)
                                                )
                                        }
                                    }
                                } else {
                                    Circle()
                                        .fill(Color.blue.opacity(0.1))
                                        .frame(width: 90, height: 90)
                                        .overlay(
                                            Image(systemName: "person")
                                                .font(.system(size: 36))
                                                .foregroundColor(.blue)
                                        )
                                }

                                Circle()
                                    .fill(Color.white)
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Image(systemName: "camera.fill")
                                            .font(.caption)
                                            .foregroundColor(.blue)
                                    )
                                    .offset(x: 4, y: 4)
                            }
                        }
                        .padding(.top, 20)
                        .onChange(of: selectedItem) { newItem in
                            Task {
                                if let data = try? await newItem?.loadTransferable(type: Data.self),
                                   let uiImage = UIImage(data: data) {
                                    selectedImage = Image(uiImage: uiImage)
                                    selectedImageData = data
                                }
                            }
                        }

                        // MARK: - Form Fields
                        inputField(
                            title: "Vendor Name",
                            text: $vendorName,
                            required: true
                        )

                        inputField(
                            title: "Business Name",
                            text: $businessName,
                            required: true
                        )

                        inputField(
                            title: "Mobile Number (Optional)",
                            text: $mobileNumber,
                            required: false,
                            keyboard: .numberPad
                        )

                        inputField(
                            title: "Email",
                            text: $email,
                            required: true,
                            placeholder: "Enter your email"
                        )

                        // MARK: - Update Button
                        Button {
                            updateProfile()
                        } label: {
                            Text("Update Profile")
                                .foregroundColor(.white)
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.blue)
                                .cornerRadius(10)
                        }
                        .padding(.top, 10)
                    }
                    .padding()
                }
            }
        }
        .onAppear(perform: fetchProfile)
    }

    // MARK: - Reusable Input Field
    func inputField(
        title: String,
        text: Binding<String>,
        required: Bool,
        placeholder: String = "",
        keyboard: UIKeyboardType = .default
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)

                if required {
                    Text("*")
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }

            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .padding()
                .background(Color.white)
                .cornerRadius(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.gray.opacity(0.3))
                )
        }
    }

    // MARK: - Action
    func updateProfile() {
        guard !email.isEmpty else { return } // Validation handled by UI, but double check
        
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        let params: [String: String] = [
            "user_id": "\(userId)",
            "name": vendorName,
            "business_name": businessName,
            "mobile": mobileNumber,
            "email": email
        ]
        
        APIHandler.shared.postMultipart(
            type: BasicAPIResponse.self,
            apiUrl: ServiceApi.profile,
            params: params,
            image: selectedImageData,
            imageKey: "photo"
        ) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let response):
                    if response.status {
                        // Update UserDefaults
                        UserDefaults.standard.set(vendorName, forKey: "userName")
                        UserDefaults.standard.set(businessName, forKey: "businessName")
                        UserDefaults.standard.set(mobileNumber, forKey: "userMobile")
                        UserDefaults.standard.set(email, forKey: "userEmail")
                        
                        if let photoUrl = response.photo_url {
                            self.userPhotoUrl = photoUrl
                            UserDefaults.standard.set(photoUrl, forKey: "userPhotoUrl")
                        }
                        
                        print("Profile Updated Successfully")
                        path.removeLast()
                    } else {
                        print("Update failed: \(response.message ?? "Unknown error")")
                    }
                case .failure(let error):
                    print("Error updating profile: \(error.localizedDescription)")
                }
            }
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
                        self.vendorName = user.name
                        self.businessName = user.business_name ?? ""
                        self.mobileNumber = user.mobile ?? ""
                        self.email = user.email
                        
                        // Sync UserDefaults
                        UserDefaults.standard.set(user.name, forKey: "userName")
                        UserDefaults.standard.set(user.business_name, forKey: "businessName")
                        UserDefaults.standard.set(user.mobile, forKey: "userMobile")
                        UserDefaults.standard.set(user.email, forKey: "userEmail")
                        
                        if let photoUrl = user.photo_url {
                            self.userPhotoUrl = photoUrl
                            UserDefaults.standard.set(photoUrl, forKey: "userPhotoUrl")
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
        EditProfileView(path: .constant(NavigationPath()))
    }
}
