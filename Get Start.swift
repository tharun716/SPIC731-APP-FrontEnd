import SwiftUI

struct GetStartView: View {
    @Binding var path: NavigationPath
    var body: some View {
        ZStack {
            // Background Color
            Color(red: 0.75, green: 0.88, blue: 1.0) // Light blue matching the reference
                .ignoresSafeArea()

            VStack {
                Spacer()

                // Logo
                Image("Image") // Trying "Image" as "logo" seems to be the wrong asset
                    .resizable()
                    .scaledToFit()
                    .frame(width: 250, height: 250) // Larger logo

                Spacer()

                // Get Start Button
                Button(action: {
                    path.append(AppRoute.terms)
                }) {
                    Text("Get Start")
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.black.opacity(0.1)) // More subtle background
                        .cornerRadius(8)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 60) // More bottom padding
            }
        }
    }
}


