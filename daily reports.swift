import SwiftUI

enum ReportPeriod: String, CaseIterable {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"
}

struct ReportsView: View {
    @Binding var path: NavigationPath

    @State private var selectedPeriod: ReportPeriod = .daily
    @State private var reportData: ReportResponse?
    @State private var isLoading = false
    @State private var errorMessage = ""
    @State private var pdfURL: URL?
    @State private var selectedDate = Date()

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground)
                .ignoresSafeArea()

            VStack(spacing: 0) {

                // MARK: - Header
                HStack {
                    Text("Business Report")
                        .font(.headline)

                    Spacer()
                    
                    if let report = reportData, let url = pdfURL {
                        ShareLink(item: url) {
                            Image(systemName: "square.and.arrow.up")
                                .font(.title3)
                        }
                    }
                }
                .padding()
                .background(Color.white)

                ScrollView {
                    VStack(spacing: 16) {

                        // MARK: - Period Selector
                        periodSelector
                        
                        // MARK: - Date Picker
                        datePickerSection

                        if isLoading {
                            ProgressView("Loading Report...")
                                .padding()
                        } else if !errorMessage.isEmpty {
                            Text(errorMessage)
                                .foregroundColor(.red)
                                .padding()
                            Button("Retry") { fetchReport() }
                        } else if let data = reportData {
                            
                            // MARK: - Profit Overview
                            profitSection(data.profit)
                            
                            // MARK: - Collection Section
                            collectionSection(data.collection)
                            
                            // MARK: - Sales Section
                            salesSection(data.sales)
                            
                            // MARK: - Expenses Section
                            expensesSection(data.expenses)
                            
                            // MARK: - Pending Section
                            pendingSection(data.pending)
                        }
                    }
                    .padding()
                }
            }
        }
        .onAppear(perform: fetchReport)
        .onChange(of: selectedPeriod) {
            fetchReport()
        }
        .onChange(of: selectedDate) {
            fetchReport()
        }
    }
    
    func fetchReport() {
        let userId = UserDefaults.standard.integer(forKey: "userId")
        guard userId > 0 else { return }
        
        isLoading = true
        errorMessage = ""
        self.pdfURL = nil // Reset PDF
        
        // Map period to API parameter
        let periodParam: String
        var dateParam = ""
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        switch selectedPeriod {
        case .daily:
            periodParam = "daily"
            dateParam = "&date=\(formatter.string(from: selectedDate))"
        case .weekly:
            periodParam = "weekly"
            // Calculate start of week (Monday)
            let calendar = Calendar.current
            let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: selectedDate)
            if let monday = calendar.date(from: components) {
                 // Adjust if Sunday is considered start, but PHP expects Monday. 
                 // Actually PHP 'monday this week' works relative to given date if we pass it? 
                 // No, PHP code uses `$_GET['week_start']`.
                 // Let's send the selected date's Monday.
                 // Swift's week starts on Sunday by default in US locale, but let's be explicit.
                 // Simple way: Send the selected date as `week_start`? No, backend expects the start date.
                 // Let's just send the selected date and let backend handle? No, backend code:
                 // $week_start = $_GET['week_start'] ?? date('Y-m-d', strtotime('monday this week'));
                 // It expects YYYY-MM-DD.
                 
                 // Let's find the Monday of the selected date.
                 let mondayDate = getMonday(for: selectedDate)
                 dateParam = "&week_start=\(formatter.string(from: mondayDate))"
            }
        case .monthly:
            periodParam = "monthly"
            formatter.dateFormat = "yyyy-MM"
            dateParam = "&month=\(formatter.string(from: selectedDate))"
        }
        
        let url = ServiceApi.reports + "?user_id=\(userId)&type=\(periodParam)" + dateParam
        
        APIHandler.shared.getAPIValues(type: ReportResponse.self, apiUrl: url) { result in
            DispatchQueue.main.async {
                isLoading = false
                switch result {
                case .success(let response):
                    if response.status {
                        self.reportData = response
                        // Generate PDF immediately
                        self.generatePDF(report: response)
                    } else {
                        self.errorMessage = response.message ?? "Failed to load report"
                    }
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }
    
    func getMonday(for date: Date) -> Date {
        let calendar = Calendar.current
        // Get the start of the week (Sunday usually)
        guard let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)) else { return date }
        // Add 1 day to get Monday (if week starts on Sunday)
        // Check first weekday
        if calendar.firstWeekday == 1 { // Sunday
             return calendar.date(byAdding: .day, value: 1, to: weekStart) ?? date
        }
        return weekStart
    }
    
    func generatePDF(report: ReportResponse) {
        // Format period string for PDF title
        let formatter = DateFormatter()
        var periodString = selectedPeriod.rawValue
        
        switch selectedPeriod {
        case .daily:
            formatter.dateFormat = "dd MMM yyyy"
            periodString += ": \(formatter.string(from: selectedDate))"
        case .weekly:
            formatter.dateFormat = "dd MMM"
            let monday = getMonday(for: selectedDate)
            let sunday = Calendar.current.date(byAdding: .day, value: 6, to: monday) ?? monday
            periodString += ": \(formatter.string(from: monday)) - \(formatter.string(from: sunday))"
        case .monthly:
            formatter.dateFormat = "MMMM yyyy"
            periodString += ": \(formatter.string(from: selectedDate))"
        }
        
        if let url = PDFManager.shared.generateOverallReportPDF(response: report, period: periodString) {
            self.pdfURL = url
        }
    }

    // MARK: - Period Selector
    var periodSelector: some View {
        HStack(spacing: 10) {
            ForEach(ReportPeriod.allCases, id: \.self) { period in
                Button {
                    selectedPeriod = period
                } label: {
                    Text(period.rawValue)
                        .font(.caption)
                        .foregroundColor(
                            selectedPeriod == period ? .white : .blue
                        )
                        .padding(.vertical, 8)
                        .padding(.horizontal, 14)
                        .background(
                            selectedPeriod == period
                            ? Color.blue
                            : Color.blue.opacity(0.1)
                        )
                        .cornerRadius(20)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Date Picker
    var datePickerSection: some View {
        HStack {
            Image(systemName: "calendar")
                .foregroundColor(.gray)
            
            if selectedPeriod == .monthly {
                // Custom Month Picker (Simplified as DatePicker with .date components displayed as Month/Year if possible, or just standard picker)
                // SwiftUI DatePicker doesn't support Month selection only easily.
                // We'll use standard DatePicker but label it "Select Month"
                DatePicker("Select Month", selection: $selectedDate, displayedComponents: .date)
                    .labelsHidden()
            } else {
                DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                    .labelsHidden()
            }
            
            Spacer()
            
            if selectedPeriod == .weekly {
                Text("(Week of \(formattedDate))")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM"
        return formatter.string(from: selectedDate)
    }

    // MARK: - Sections
    
    func profitSection(_ profit: ProfitStats?) -> some View {
        VStack(spacing: 12) {
            Text("Financial Overview")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                summaryCard(
                    title: "Gross Profit",
                    value: "₹ \(String(format: "%.0f", profit?.gross ?? 0))",
                    icon: "indianrupeesign.circle",
                    color: .blue
                )
                
                summaryCard(
                    title: "Net Profit",
                    value: "₹ \(String(format: "%.0f", profit?.net ?? 0))",
                    icon: "chart.line.uptrend.xyaxis",
                    color: (profit?.net ?? 0) >= 0 ? .green : .red
                )
            }
        }
    }
    
    func collectionSection(_ collection: CollectionStats?) -> some View {
        VStack(spacing: 12) {
            Text("Milk Collection")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                summaryCard(
                    title: "Litres",
                    value: "\(String(format: "%.1f", collection?.litres ?? 0)) L",
                    icon: "drop.fill",
                    color: .blue
                )
                
                summaryCard(
                    title: "Cost",
                    value: "₹ \(String(format: "%.0f", collection?.amount ?? 0))",
                    icon: "arrow.down.circle.fill",
                    color: .orange
                )
            }
            
            HStack {
                Text("Farmers: \(collection?.farmers ?? 0)")
                Spacer()
                Text("Avg Fat: \(String(format: "%.1f", collection?.avg_fat ?? 0))")
                Spacer()
                Text("Avg SNF: \(String(format: "%.1f", collection?.avg_snf ?? 0))")
            }
            .font(.caption)
            .foregroundColor(.gray)
            .padding(.horizontal)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
    
    func salesSection(_ sales: SalesStats?) -> some View {
        VStack(spacing: 12) {
            Text("Milk Sales")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                summaryCard(
                    title: "Litres",
                    value: "\(String(format: "%.1f", sales?.litres ?? 0)) L",
                    icon: "cart.fill",
                    color: .green
                )
                
                summaryCard(
                    title: "Income",
                    value: "₹ \(String(format: "%.0f", sales?.amount ?? 0))",
                    icon: "arrow.up.circle.fill",
                    color: .green
                )
            }
            
            HStack {
                Text("Buyers: \(sales?.buyers ?? 0)")
                Spacer()
                Text("Entries: \(sales?.entries ?? 0)")
            }
            .font(.caption)
            .foregroundColor(.gray)
            .padding(.horizontal)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
    
    func expensesSection(_ expenses: Double?) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Expenses")
                    .font(.headline)
                Text("Operational costs")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text("₹ \(String(format: "%.0f", expenses ?? 0))")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.red)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
    
    func pendingSection(_ pending: PendingStats?) -> some View {
        VStack(spacing: 12) {
            Text("Pending Payments")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            HStack(spacing: 12) {
                summaryCard(
                    title: "To Farmers",
                    value: "₹ \(String(format: "%.0f", pending?.to_farmers ?? 0))",
                    icon: "person.2.fill",
                    color: .orange
                )
                
                summaryCard(
                    title: "From Buyers",
                    value: "₹ \(String(format: "%.0f", pending?.from_buyers ?? 0))",
                    icon: "person.crop.circle.badge.checkmark",
                    color: .red
                )
            }
        }
    }

    func summaryCard(
        title: String,
        value: String,
        icon: String,
        color: Color
    ) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.gray)

                Text(value)
                    .font(.headline)
                    .fontWeight(.bold)
            }

            Spacer()

            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title2)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
    }
}




