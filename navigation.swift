import SwiftUI
enum AppRoute: Hashable {
    case terms
    case login
    case home
    case register
    case otp
    case buyers
    case farmers
    case expense
    case settings
    case edit
    case entry
    case notification
    case help
    case report
    case ledge
    case milkentry
    case addbuyer
    case addfarmer
    case addsales
    case addexpense
    case forgot
    case reset
    case miniReport
    case farmerDetail(farmerId: Int)
    case buyerDetail(buyerId: Int)
    case changePassword
    case transactionDetail(entry: BuyerSaleEntry)
    case collectionDetail(entry: FarmerCollectionEntry)
    case expenseDetail(expense: Expense)
}
struct MainNavigationView: View {
    @State private var path = NavigationPath()
    var body: some View {
        NavigationStack(path: $path) {
            GetStartView(path: $path)
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .terms:
                        TermsConditionsView(path: $path)
                    case .login:
                        Loginview(path: $path)
                    case .home:
                        Dashboard(path: $path)
                    case .register:
                        CreateAccountView(path: $path)
                    case .otp:
                        OTPVerificationView(path: $path)
                    case .buyers:
                        BuyersView(path: $path)
                    case .expense:
                        ExpensesView(path: $path)
                    case.farmers:
                        FarmersView(path: $path)
                    case.settings:
                        SettingsView(path: $path)
                    case.edit:
                        EditProfileView(path: $path)
                    case.entry:
                        AddNewEntryView(path: $path)
                    case.notification:
                        NotificationsView(path: $path)
                    case.help:
                        HelpCenterView(path: $path)
                    case.report:
                        ReportsView(path: $path)
                    case.ledge:
                        LedgerView(path: $path)
                    case.milkentry:
                        MilkCollectionEntryView(path: $path)
                    case.addbuyer:
                        AddBuyerView(path: $path)
                    case.addfarmer:
                        AddFarmerView(path: $path)
                    case.addsales:
                        AddSalesEntryView(path: $path)
                    case.addexpense:
                        AddExpenseView(path: $path)
                    case.forgot:
                        ForgotPasswordView(path: $path)
                    case.reset:
                        CreateNewPasswordView(path: $path)
                    case .miniReport:
                        MiniReportView(path: $path)
                    case .farmerDetail(let farmerId):
                        FarmerDetailView(path: $path, farmerId: farmerId)
                    case .buyerDetail(let buyerId):
                        BuyerDetailView(path: $path, buyerId: buyerId)
                    case .changePassword:
                        ChangePasswordView(path: $path)
                    case .transactionDetail(let entry):
                        TransactionDetailView(entry: entry)
                    case .collectionDetail(let entry):
                        CollectionDetailView(entry: entry)
                    case .expenseDetail(let expense):
                        ExpenseDetailView(expense: expense)
                    }
                }
        }
    }
}
