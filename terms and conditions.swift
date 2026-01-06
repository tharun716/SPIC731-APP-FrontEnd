import SwiftUI

struct TermsConditionsView: View {
    @Binding var path: NavigationPath

    var body: some View {
        VStack(spacing: 0) {

            // Header
            VStack {
                Image(systemName: "doc.text")
                    .font(.title)
                    .foregroundColor(.blue)
                    .padding(.top, 16)

                Text("Terms & Conditions")
                    .font(.headline)
                    .padding(.bottom, 8)
            }
            .frame(maxWidth: .infinity)
            .background(Color.white)

            Divider()

            // Content
            ScrollView {    
                VStack(alignment: .leading, spacing: 20) {

                    termsSection(
                        title: "Introduction",
                        content: "This Terms & Conditions agreement governs your access and use of the Milk Bulz application. By using this app, you agree to comply with these terms."
                    )

                    termsSection(
                        title: "User Eligibility",
                        content: "Users must provide accurate details while using the app. Any misuse or false information may result in account suspension."
                    )

                    termsSection(
                        title: "Data Usage & Responsibility",
                        content: "Milk collection and sales data entered in the app must be accurate. The vendor is responsible for maintaining correct records."
                    )

                    termsSection(
                        title: "Payments & Transactions",
                        content: "The app only records transactions. Milk Bulz is not responsible for actual cash payments between vendors, farmers, or buyers."
                    )

                    termsSection(
                        title: "Data Security",
                        content: "We take reasonable measures to protect user data. However, the vendor is responsible for safeguarding login credentials."
                    )

                    termsSection(
                        title: "App Usage Rules",
                        content: "Unauthorized access, data manipulation, or misuse of the app is strictly prohibited."
                    )

                    termsSection(
                        title: "Updates & Changes",
                        content: "Terms may be updated periodically. Continued use of the app indicates acceptance of revised terms."
                    )

                    termsSection(
                        title: "Limitation of Liability",
                        content: "Milk Bulz shall not be liable for financial losses or disputes arising between farmers, vendors, and buyers."
                    )

                    termsSection(
                        title: "Account Termination",
                        content: "Accounts violating these terms may be suspended or permanently removed without prior notice."
                    )

                    termsSection(
                        title: "Acceptance of Terms",
                        content: "By clicking Agree, you confirm that you have read, understood, and accepted these Terms & Conditions."
                    )

                }
                .padding()
            }

            // Agree Button
            Button(action: {
                path.append(AppRoute.login)
                // Navigate to next screen
            }) {
                Text("Agree")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
                    .padding()
            }
        }
        .background(Color(.systemGroupedBackground))
        .ignoresSafeArea(edges: .bottom)
    }

    // Reusable Section
    func termsSection(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.blue)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.semibold)

                    Text(content)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

