import Foundation
import SwiftData

@Model
class RetirementPlan {
    @Attribute(.unique) var id: UUID = UUID()
    var currentAge: Int
    var retirementAge: Int
    var currentSavings: Double
    var monthlyContribution: Double
    var annualReturnRate: Double

    
    init(currentAge: Int = 30,
         retirementAge: Int = 65,
         currentSavings: Double = 5000,
         monthlyContribution: Double = 200,
         annualReturnRate: Double = 5.0)
    
    {
        self.currentAge = currentAge
        self.retirementAge = retirementAge
        self.currentSavings = currentSavings
        self.monthlyContribution = monthlyContribution
        self.annualReturnRate = annualReturnRate
    }
}
