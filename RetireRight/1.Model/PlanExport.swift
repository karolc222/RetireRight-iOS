import Foundation

struct PlanExport: Hashable {
    let filename: String
    let data: Data
}

extension PlanExport {
    static func csv(plan: RetirementPlan, series: [(year: Int, value: Double)]) -> PlanExport {
        var rows: [String] = []
        rows.append("field,value")
        rows.append("currentAge,\(plan.currentAge)")
        rows.append("retirementAge,\(plan.retirementAge)")
        rows.append("currentSavings,\(plan.currentSavings)")
        rows.append("monthlyContribution,\(plan.monthlyContribution)")
        rows.append("annualReturnRate,\(plan.annualReturnRate)")
        rows.append("")
        rows.append("year,value")
        for p in series {
            rows.append("\(p.year),\(p.value)")
        }
        let body = rows.joined(separator: "\n").data(using: .utf8) ?? Data()
        return .init(filename: "RetireRight_Export.csv", data: body)
    }
}
