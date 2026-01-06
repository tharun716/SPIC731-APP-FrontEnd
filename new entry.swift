import SwiftUI

struct AddNewEntryView: View {
    @Binding var path: NavigationPath

    var body: some View {
        VStack(spacing: 16) {

            // MARK: - Header
            HStack {
                Spacer()
                Text("Add New Entry")
                    .font(.headline)
                Spacer()
            }
            .padding()

            // MARK: - Entry Options
            VStack(spacing: 14) {

                entryCard(
                    icon: "drop.fill",
                    iconColor: .blue,
                    bgColor: Color.blue.opacity(0.1),
                    title: "Milk Collection",
                    subtitle: "Record milk from farmers"
                ) {
                    path.append(AppRoute.milkentry)
                }

                entryCard(
                    icon: "cart.fill",
                    iconColor: .green,
                    bgColor: Color.green.opacity(0.1),
                    title: "Add Sales",
                    subtitle: "Record sales to buyers"
                ) {
                    path.append(AppRoute.addsales)
                }

                entryCard(
                    icon: "creditcard.fill",
                    iconColor: .red,
                    bgColor: Color.red.opacity(0.1),
                    title: "Add Expense",
                    subtitle: "Record business expenses"
                ) {
                    path.append(AppRoute.addexpense)
                }

                entryCard(
                    icon: "person.fill",
                    iconColor: .orange,
                    bgColor: Color.orange.opacity(0.1),
                    title: "Add Farmer",
                    subtitle: "Add new milk supplier"
                ) {
                    path.append(AppRoute.addfarmer)
                }

                entryCard(
                    icon: "person.crop.circle.badge.plus",
                    iconColor: .purple,
                    bgColor: Color.purple.opacity(0.1),
                    title: "Add Buyer",
                    subtitle: "Add new milk customer"
                ) {
                    path.append(AppRoute.addbuyer)
                }
            }
            .padding(.horizontal)

            Spacer()

            // MARK: - Bottom Tab Bar
            bottomTabBar()
        }
        .background(Color(.systemGroupedBackground))
    }

    // MARK: - Entry Card (FIXED WITH ACTION)
    func entryCard(
        icon: String,
        iconColor: Color,
        bgColor: Color,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {

                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .padding()
                    .background(bgColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.black)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()
            }
            .padding()
            .background(Color.white)
            .cornerRadius(14)
            .shadow(color: Color.black.opacity(0.05), radius: 5)
        }
    }

    // MARK: - Bottom Tab Bar (Matching Dashboard style)
    func bottomTabBar() -> some View {
        HStack(spacing: 0) {
            // Home
            tabButton(icon: "house", title: "Home") {
                path.append(AppRoute.home)
            }
            .frame(maxWidth: .infinity)
            
            // Reports
            tabButton(icon: "chart.bar", title: "Reports") {
                path.append(AppRoute.report)
            }
            .frame(maxWidth: .infinity)
            
            // Add Button (Center) - Already on this page
            Button {
                // Already on Add Entry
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
            tabButton(icon: "book.closed", title: "Ledger") {
                path.append(AppRoute.ledge)
            }
            .frame(maxWidth: .infinity)
            
            // Settings
            tabButton(icon: "gearshape", title: "Settings") {
                path.append(AppRoute.settings)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(
            Color.white
                .clipShape(RoundedCorner(radius: 24, corners: [.topLeft, .topRight]))
                .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: -5)
        )
    }

    // MARK: - Tab Button
    func tabButton(
        icon: String,
        title: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .frame(height: 24)
                Text(title)
                    .font(.caption2)
            }
            .foregroundColor(.gray)
            .frame(maxWidth: .infinity)
        }
    }
}

