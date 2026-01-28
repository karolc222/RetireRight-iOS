import SwiftUI

extension Color {
    static let canvasBG   = Color(uiColor: .systemGroupedBackground)
    static let cardBG     = Color(uiColor: .secondarySystemBackground)
    static let cardBorder = Color(uiColor: .separator)
}

private enum Layout {
    static let profileBoxWidth: CGFloat = 360
    static let sectionCorner: CGFloat = 24
    static let profileFieldHeight: CGFloat = 48
}

struct InputFormView: View {
    
    @ObservedObject var viewModel: PlannerViewModel
    
    @State private var goToProjection: Bool = false

    private var header: some View {
        VStack (spacing: 20){
            Text("Let's Plan Your Future")
                .font(.title.bold())
            Text("Tell us about yourself to get started")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var profileSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Current Age")
                .font(.caption).fontWeight(.semibold)
                .foregroundStyle(.secondary)
            
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBG)
                .frame(height: Layout.profileFieldHeight)
                .overlay(
                    AgeSelectorView(value: $viewModel.plan.currentAge)
                        .foregroundColor(.purple)
                        .padding(.horizontal, 14)
                )

            Text("Target Retirement Age")
                .font(.caption).fontWeight(.semibold)
                .foregroundStyle(.secondary)
            
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBG)
                .frame(height: Layout.profileFieldHeight)
                .overlay(
                    AgeSelectorView(value: $viewModel.plan.retirementAge)
                        .foregroundColor(.purple)
                        .padding(.horizontal, 14)
                )
        }
        .padding(16)
        .frame(width: Layout.profileBoxWidth, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Layout.sectionCorner)
                .fill(Color.cardBG)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Layout.sectionCorner)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
        .shadow(radius: 2)
    }

    private var savingsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 12) {
                Circle()
                    .fill(Color.yellow)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Image(systemName: "creditcard")
                            .foregroundColor(.white)
                            .font(.system(size: 14, weight: .bold))
                    )
                Text("Your Savings")
                    .font(.headline)
            }

            Text("Current Savings")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBG)
                .frame(height: Layout.profileFieldHeight)
                .overlay(
                    TextField("Current Savings",
                              value: $viewModel.plan.currentSavings,
                              format: .number)
                        .keyboardType(.decimalPad)
                        .padding(.horizontal, 14)
                )

            Text("Monthly Contribution")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)

            RoundedRectangle(cornerRadius: 16)
                .fill(Color.cardBG)
                .frame(height: Layout.profileFieldHeight)
                .overlay(
                    TextField("Monthly Contribution",
                              value: $viewModel.plan.monthlyContribution,
                              format: .number)
                        .keyboardType(.decimalPad)
                        .padding(.horizontal, 14)
                )

            Text("Expected Annual Return (%)")
                .font(.caption)
                .foregroundStyle(.secondary)

            Slider(value: $viewModel.plan.annualReturnRate, in: 2...12, step: 0.5)
                .tint(.purple)

            HStack {
                Spacer()
                Image(systemName: "bolt.fill")
                    .foregroundColor(.orange)
                Text("\(viewModel.plan.annualReturnRate, specifier: "%.1f")%")
                    .bold()
                    .foregroundColor(.orange)
                Spacer()
            }
        }
        .padding(16)
        .frame(width: Layout.profileBoxWidth, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: Layout.sectionCorner)
                .fill(Color.cardBG)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Layout.sectionCorner)
                .stroke(Color.cardBorder, lineWidth: 1)
        )
        .shadow(radius: 2)
    }
    
    private var projectionButton: some View {
        Button {
            if viewModel.validateInputs() {
                goToProjection = true
            }
        } label: {
            Text("View My Projection")
                .fontWeight(.bold)
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                )
                .foregroundColor(.white)
                .cornerRadius(40)
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                profileSection
                savingsSection
                projectionButton
                    .padding(.bottom, 12)
            }
            .padding()
        }
        .background(Color.canvasBG.ignoresSafeArea())
        .navigationDestination(isPresented: $goToProjection) {
            ProjectionView(viewModel: viewModel)
        }
        .alert(viewModel.alertMessage, isPresented: $viewModel.showAlert) {
            Button("OK", role: .cancel) { }
        }
    }
}

struct AgeSelectorView: View {
    @Binding var value: Int
    
    var body: some View {
        HStack {
            Button(action: { value = max(18, value - 1) }) {
                ZStack {
                    Circle()
                        .fill(Color.cardBG)
                    Circle()
                        .stroke(Color.purple, lineWidth: 1)

                    Image(systemName: "minus")
                        .foregroundStyle(.primary)
                }
                .frame(width: 20, height: 20)
                .padding(10)
            }
            Spacer()
            Text("\(value)")
                .font(.title3.bold())
                .baselineOffset(-2)
            Spacer()
            Button(action: { value = min(80, value + 1) }) {
                ZStack {
                    Circle()
                        .fill(Color.cardBG)
                    Circle()
                        .stroke(Color.purple, lineWidth: 1)

                    Image(systemName: "plus")
                        .foregroundStyle(.primary)
                }
                .frame(width: 20, height: 20)
                .padding(10)
            }
        }
    }
}
    

#Preview {
    NavigationStack {
        InputFormView(viewModel: PlannerViewModel(plan: RetirementPlan()))
            .modelContainer(for: RetirementPlan.self, inMemory: true)
    }
    .preferredColorScheme(nil) // Enables system dark/light mode
}
