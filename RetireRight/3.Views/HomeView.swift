import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = PlannerViewModel(plan: RetirementPlan())
    @State private var crownPulse: Bool = false
    var body: some View {
        ZStack {
                LinearGradient(colors: [Color.purple.opacity(0.5), Color.purple],
                startPoint: .top,
                endPoint: .bottom)
            .ignoresSafeArea()
            
                VStack(spacing: 24) {
                    VStack(spacing: 8) {
                        Image(systemName: "crown")
                          .foregroundColor(.yellow)
                          .font(.system(size: 24))
                          .rotationEffect(.degrees(25))
                          .padding(.leading, 120)
                          .scaleEffect(crownPulse ? 1.08 : 0.92)
                          .animation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true), value: crownPulse)
                          .onAppear { crownPulse = true }
                        
                        Text("RR")
                            .font(.system(size: 100, weight: .bold))
                            .foregroundColor(.white)
                        
                        Text("RetireRight")
                            .font(.title2)
                            .bold()
                            .foregroundColor(.white)
                        
                        Text("Plan Your Future with Confidence")
                            .font(.subheadline)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    .padding()
                    
                    
                    NavigationLink(destination: InputFormView(viewModel: viewModel)) {
                        Text("Start Planning")
                            .fontWeight(.bold)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(
                                LinearGradient(colors: [Color.yellow, Color.orange], startPoint: .leading, endPoint: .trailing)
                            )
                            .foregroundColor(.white)
                            .cornerRadius(40)
                            .padding(.horizontal, 30)
                    }
                    
                    HStack(spacing: 12) {
                        Image(systemName: "circle.fill")
                            .foregroundColor(.green)
                        Text("Secure Data")
                            .foregroundStyle(.white) // visible in both light and dark mode
                        
                        Image(systemName: "circle.fill")
                            .foregroundColor(.orange)
                        Text("Privacy Protected")
                            .foregroundStyle(.white) //  visible in both light and dark mode
                        
                    }
                    .font(.caption)
                    Spacer()
                }
            .padding(.top, 60)
        }
    }
}
#Preview {
    NavigationStack { HomeView() }
}
