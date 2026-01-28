import SwiftUI

struct TipView: View {
    @ObservedObject var viewModel: PlannerViewModel
    @State private var isLoading: Bool = true
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Text("Daily Wisdom")
                    .font(.title.bold())
                
                Text("Insights to guide your journey")
                    .font(.subheadline)
                    .foregroundStyle(.secondary) // Adaptive caption color for light/dark
                
                if isLoading {
                    ProgressView()
                        .scaleEffect(1.5)
                        .padding(.top, 40)
                } else {
                    VStack(alignment: .leading, spacing: 16){
                        HStack(spacing: 10) {
                            Circle()
                                .fill(Color(uiColor: .systemYellow).opacity(0.3)) // Adapts to dark/light mode
                                .frame(width: 30, height: 30)
                                .overlay(
                                    Text("“")
                                        .foregroundColor(Color(uiColor: .systemYellow)) // Adapts to dark/light mode
                                )
                        }
                            Text(viewModel.dailyTip)
                                .italic()
                        }
                        .padding()
                        .background(Color.cardBG) // Adaptive card background for light/dark
                        .cornerRadius(24)
                        .shadow(radius: 4)
                    }
                
            }
                    .padding()
                    .background(Color.canvasBG) // Adaptive screen background for light/dark
            }
            .task {
                await viewModel.fetchTip()
                isLoading = false
            }
        }
    }
#Preview {
    TipView(viewModel: PlannerViewModel(plan: RetirementPlan()))
}
