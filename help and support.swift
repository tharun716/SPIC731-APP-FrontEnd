import SwiftUI

struct HelpCenterView: View {
    @Binding var path: NavigationPath

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Top Bar
                HStack {
                    

                    Text("Help Center")
                        .font(.headline)
                        .padding(.leading, 8)

                    Spacer()
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {

                        // Intro Text
                        Text("Find guides, support, and answers to your questions.")
                            .font(.footnote)
                            .foregroundColor(.gray)

                        // FAQs
                        helpSection(
                            title: "FAQs",
                            icon: "questionmark.circle.fill",
                            iconColor: .blue,
                            items: [
                                "How to add a farmer?",
                                "How to record milk collection?",
                                "How to calculate payments?",
                                "How to generate daily reports?",
                                "How to edit farmer details?"
                            ]
                        )

                        // App Usage
                        helpSection(
                            title: "App Usage",
                            icon: "book.fill",
                            iconColor: .green,
                            items: [
                                "Getting Started",
                                "Dashboard Overview",
                                "Milk Collection",
                                "Sales & Ledger",
                                "Expenses",
                                "Notifications",
                                "Profile & Settings"
                            ]
                        )

                        // Orders Tracking
                        helpSection(
                            title: "Orders Tracking",
                            icon: "truck.box.fill",
                            iconColor: .orange,
                            items: [
                                "Track daily milk collection",
                                "Track milk sales",
                                "View order history"
                            ]
                        )

                        // Contact Support
                        helpSection(
                            title: "Contact Support",
                            icon: "headphones.circle.fill",
                            iconColor: .purple,
                            items: [
                                "Call Support: +91 9XXXXXXXXX",
                                "Email: support@milkapp.com",
                                "Working Hours: 9 AM – 6 PM"
                            ]
                        )
                    }
                    .padding()
                }
            }
        }
    }

    // MARK: - Reusable Help Section
    func helpSection(
        title: String,
        icon: String,
        iconColor: Color,
        items: [String]
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {

            HStack(spacing: 8) {
                Image(systemName: icon)
                    .foregroundColor(iconColor)

                Text(title)
                    .font(.headline)
            }

            VStack(alignment: .leading, spacing: 8) {
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 8) {
                        Text("•")
                            .font(.headline)

                        Text(item)
                            .font(.footnote)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
            .background(Color.white)
            .cornerRadius(12)
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        HelpCenterView(path: .constant(NavigationPath()))
    }
}
//
//  help and support.swift
//  MilkApp
//
//  Created by SAIL on 27/12/25.
//

