import SwiftUI
import Charts

// Defines a SwiftUI view for displaying a projection chart.
struct ProjectionChartView: View {
    // Holds year-value data points for the chart.
    let series: [(year: Int, value: Double)]

    var body: some View {
        // Conditional iOS version check to ensure Charts API is available.
        if #available(iOS 16.0, *) {
            // Plots the series as a line chart.
            Chart {
                // Iterates through all data points.
                ForEach(Array(series.enumerated()), id: \.offset) { _, point in
                    // Maps the x-axis to year and y-axis to value, with orange styling.
                    LineMark(
                        x: .value("Age", point.year),
                        y: .value("Value", point.value)
                    )
                    .foregroundStyle(.orange)
                }
            }
            // Sets the chart height.
            .frame(height: 220)
            // Adds label to the x-axis.
            .chartXAxisLabel("Age")
            // Adds label to the y-axis.
            .chartYAxisLabel("£")
            // Adds an accessibility label describing the chart.
            .accessibilityLabel("Projected balance over time")
        } else {
            // Displays a message for older iOS versions that do not support charts.
            Text("Update iOS to view the projection chart.")
                .font(.footnote)
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    ProjectionChartView(series: [(30, 5000), (65, 200000)])
        .preferredColorScheme(nil) // Allow system dark/light mode
}
