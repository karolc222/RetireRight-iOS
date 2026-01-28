import SwiftUI
import SwiftData

//SwiftUI can watch for changes, when something inside changes the view will auto-refresh
class PlannerViewModel: ObservableObject {
    @Published var plan: RetirementPlan
    @Published var dailyTip: String = "Loading tip..."
    @Published var showAlert: Bool = false
    @Published var alertMessage: String = ""
    
    // Initialize with a RetirementPlan instance
    init(plan: RetirementPlan) {
        self.plan = plan
    }
    
    // Computed property to estimate the future value of the retirement savings
    var estimatedValue: Double {
        let years = Double(plan.retirementAge - plan.currentAge)
        let months = years * 12
        let r = plan.annualReturnRate / 100 / 12
        // Future value of current savings compounded monthly
        let fvSavings = plan.currentSavings * pow(1 + r, months)
        // Future value of monthly contributions compounded monthly
        let fvContributions = plan.monthlyContribution * (pow(1 + r, months) - 1) / r
        return fvSavings + fvContributions
    }
        
    // Save the current plan to persistent storage using ModelContext
    func savePlan(context: ModelContext) {
        let recentPlan = RetirementPlan(
            currentAge: plan.currentAge,
            retirementAge: plan.retirementAge,
            currentSavings: plan.currentSavings,
            monthlyContribution: plan.monthlyContribution,
            annualReturnRate: plan.annualReturnRate
        )
        context.insert(recentPlan)
        do {
            try context.save()
            alertMessage = "Plan saved!"
        } catch {
            alertMessage = "Failed to save plan."
        }
        showAlert = true
    }
    
    // Load the most recently saved plan from persistent storage
    func loadPlan(context: ModelContext) {
        do {
            let saved = try context.fetch(FetchDescriptor<RetirementPlan>())
            if let latest = saved.last {
                // Update the current plan with loaded data
                self.plan = RetirementPlan(
                    currentAge: latest.currentAge,
                    retirementAge: latest.retirementAge,
                    currentSavings: latest.currentSavings,
                    monthlyContribution: latest.monthlyContribution,
                    annualReturnRate: latest.annualReturnRate
                )
                alertMessage = "Plan loaded!"
            } else {
                alertMessage = "No saved plan found."
            }
        } catch {
            alertMessage = "Failed to load plan."
        }
        showAlert = true
    }
        
    // Reset plan properties to default values (does not save)
    func resetPlan() {
        let d = RetirementPlan()
        plan.currentAge = d.currentAge
        plan.retirementAge = d.retirementAge
        plan.currentSavings = d.currentSavings
        plan.monthlyContribution = d.monthlyContribution
        plan.annualReturnRate = d.annualReturnRate
        alertMessage = "Defaults restored (not saved)."
        showAlert = true
    }
        
    // Struct for decoding JSON response from the tip API
    struct APITip: Codable {
        let q: String
        let a: String
    }
        
    // Fetch a daily tip asynchronously from an external API
    @MainActor
    func fetchTip() async {
        let defaults = UserDefaults.standard
        let last = defaults.string(forKey: "lastTip") ?? ""

        do {
            // Always try the API first (use a short timeout to feel snappy)
            var request = URLRequest(url: URL(string: "https://zenquotes.io/api/random")!)
            request.timeoutInterval = 6

            let (data, response) = try await URLSession.shared.data(for: request)
            if let http = response as? HTTPURLResponse, http.statusCode != 200 {
                throw URLError(.badServerResponse)
            }

            // Decode JSON response into APITip array
            let tips = try JSONDecoder().decode([APITip].self, from: data)
            guard let tip = tips.first else { throw URLError(.badServerResponse) }

            // Format and update dailyTip string
            let formatted = "\"\(tip.q)\"\n— \(tip.a)"
            dailyTip = formatted

            // Cache for true offline use later
            defaults.set(formatted, forKey: "lastTip")
            defaults.set(Date().timeIntervalSince1970, forKey: "lastTipDate")
        } catch {
            // Network or decode failed → use cache ONLY now (offline path)
            if !last.isEmpty {
                dailyTip = last + "\n(Offline)"
            } else {
                dailyTip = "Couldn't load today's tip."
            }
        }
    }

    // Validate user inputs for logical correctness before saving or calculating
    func validateInputs() -> Bool {
        if plan.currentAge < 18 || plan.currentAge >= plan.retirementAge {
            alertMessage = "Current age must be at least 18 and less than retirement age."
            showAlert = true
            return false
        }
        if plan.retirementAge > 80 || plan.retirementAge <= plan.currentAge {
            alertMessage = "Retirement age must be greater than current age and not above 80."
            showAlert = true
            return false
        }
        if plan.currentSavings < 0 || plan.monthlyContribution < 0 {
            alertMessage = "Savings and contributions cannot be negative."
            showAlert = true
            return false
        }
        return true
    }

    // CSV export helper (used by your ShareLink in the View)
    func exportCSV() -> PlanExport {
        PlanExport.csv(plan: plan, series: projectionSeries())
    }
    
    // Generate a monthly compounded time series projection of the retirement savings
    // Returns an array of tuples with year and projected value
    func projectionSeries() -> [(year: Int, value: Double)] {
        let years = max(0, plan.retirementAge - plan.currentAge)
        let monthlyRate = max(0.0, plan.annualReturnRate / 100.0 / 12.0)

        var value = plan.currentSavings
        var points: [(Int, Double)] = []
        // Starting point at current age with current savings
        points.append((plan.currentAge, value))

        if years > 0 {
            for _ in 1...years {
                // Compound monthly for each year
                for _ in 0..<12 {
                    value = value * (1 + monthlyRate) + plan.monthlyContribution
                }
                // Append value at the end of each year
                points.append((points.last!.0 + 1, value))
            }
        }
        return points
    }
}
