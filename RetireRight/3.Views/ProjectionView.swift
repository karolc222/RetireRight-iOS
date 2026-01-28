import SwiftUI

struct ProjectionView: View {
    @ObservedObject var viewModel: PlannerViewModel

    var body: some View {
        ScrollView {
            // Calculate the progress towards the £1,000,000 goal, clamped between 0 and 1
            let progress = min(max(viewModel.estimatedValue, 0) / 1_000_000, 1)
            
            // Main vertical stack holding all content with spacing between elements
            VStack(spacing: 40) {
                // Title of the projection section
                Text("Your Retirement Projection")
                    .font(.title2.bold())

                // Subtitle providing context about the projection
                Text("Based on your current plan")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                // Card-like VStack showing the estimated retirement value and progress
                VStack(spacing: 20) {
                    // Decorative circle with crown icon representing achievement or goal
                    Circle()
                        .fill(Color.yellow.opacity(0.2))
                        .frame(width: 30, height: 30)
                        .overlay(Image(systemName: "crown.fill").foregroundColor(.yellow))
                    
                    // Label for the estimated value
                    Text("Estimated Retirement Value")
                        .font(.headline)

                    // Display the actual estimated value formatted as currency
                    Text("£\(viewModel.estimatedValue, specifier: "%.0f")")
                        .font(.largeTitle.bold())
                        .foregroundColor(.purple)

                    // Progress bar showing how close the user is to the £1M goal
                    ProgressView(value: progress) {
                        HStack {
                            Text("Progress to £1M goal")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text(progress, format: .percent.precision(.fractionLength(1)))
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)
                        }
                    }
                    .tint(.yellow)
                    .padding(.vertical, 8)
                    .padding(.horizontal)
                }
                // Styling for the card-like container
                .background(Color.cardBG) // Adaptive card background
                .cornerRadius(20)
                .shadow(radius: 5)
                .padding(.bottom, 8)
                .background(Color.canvasBG) // Adaptive screen background

                // VStack holding navigation links to other views
                VStack{
                    // Navigation link to the TipView for daily wisdom
                    NavigationLink {TipView(viewModel: viewModel)
                    }
                    label: {
                        HStack(spacing: 10) {
                            Image(systemName: "book.fill")
                                .font(.headline)
                            Text("Get Daily Wisdom")
                                .fontWeight(.bold)
                        }
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color.purple)
                        .foregroundColor(.white)
                        .cornerRadius(40)
                        .padding(.horizontal)
                    }
                
                    // Navigation link to the SavedPlanView for managing plans
                    NavigationLink { SavedPlanView(viewModel: viewModel)
                    } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "square.and.arrow.down")
                            Text("Manage My Plans")
                            .fontWeight(.bold)
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .overlay(
                                RoundedRectangle(cornerRadius: 40)
                                    .stroke(Color.purple, lineWidth: 2)
                            )
                            .foregroundColor(.purple)
                                .cornerRadius(40)
                                .padding(.horizontal)
                                .contentShape(RoundedRectangle(cornerRadius: 40))
                    }
                }
            }
            
            // Fetch the data series for the projection chart from the view model
            let series = viewModel.projectionSeries()
            // Display the projection chart with some vertical padding
            ProjectionChartView(series: series)
                .padding(.vertical, 12)
           
            // Add padding around the entire scroll view content
            .padding()
        }
        .background(Color.canvasBG) // Adaptive screen background
    }
}

#Preview {
    NavigationStack {
        ProjectionView(viewModel: PlannerViewModel(plan: RetirementPlan()))
    }
}
