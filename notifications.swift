import SwiftUI

struct NotificationsView: View {
    @Binding var path: NavigationPath

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Header
                HStack {
                    Image(systemName: "bell")
                        .foregroundColor(.orange)

                    Text("Notifications")
                        .font(.headline)

                    Spacer()

                    Button("Mark all read") {
                        print("Mark all read tapped")
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 14) {
                        ForEach(notificationData) { item in
                            notificationCard(item)
                        }
                    }
                    .padding()
                }
            }
        }
    }

    // MARK: - Notification Card
    func notificationCard(_ item: NotificationItem) -> some View {
        HStack(alignment: .top, spacing: 12) {

            // Icon
            Image(systemName: item.icon)
                .foregroundColor(item.iconColor)
                .font(.title3)
                .padding(10)
                .background(item.iconColor.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(item.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Text(item.message)
                    .font(.footnote)
                    .foregroundColor(.gray)

                Text(item.time)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}

// MARK: - Model
struct NotificationItem: Identifiable {
    let id = UUID()
    let icon: String
    let iconColor: Color
    let title: String
    let message: String
    let time: String
}

// MARK: - Sample Data (Matches Your Image)
let notificationData: [NotificationItem] = [

    NotificationItem(
        icon: "drop.fill",
        iconColor: .blue,
        title: "New Milk Collected",
        message: """
Milk received from Ramesh (Village: Kothapalli)
Quantity: 12.5 Liters
Quality: FAT 4.2 | SNF 8.6
""",
        time: "2 minutes ago"
    ),

    NotificationItem(
        icon: "indianrupeesign.circle.fill",
        iconColor: .green,
        title: "Payment Calculated",
        message: """
Payment calculated successfully
Amount to pay: ₹520
Supplier: Suresh
""",
        time: "10 minutes ago"
    ),

    NotificationItem(
        icon: "chart.bar.fill",
        iconColor: .purple,
        title: "Daily Summary Ready",
        message: """
Your daily milk report is ready
Total Collected: 85 Liters
Total Paid: ₹7,420
""",
        time: "1 hour ago"
    ),

    NotificationItem(
        icon: "truck.box.fill",
        iconColor: .orange,
        title: "Milk Sold Successfully",
        message: """
Milk sold to Restaurant - Royal Foods
Quantity: 40 Liters
Amount Received: ₹2,800
""",
        time: "2 hours ago"
    ),

    NotificationItem(
        icon: "exclamationmark.triangle.fill",
        iconColor: .red,
        title: "Quality Alert",
        message: """
Low milk quality detected
Supplier: Lakshmi
""",
        time: "3 hours ago"
    )
]

// MARK: - Preview
#Preview {
    NavigationStack {
        NotificationsView(path: .constant(NavigationPath()))
    }
}
//
//  notifications.swift
//  MilkApp
//
//  Created by SAIL on 27/12/25.
//

