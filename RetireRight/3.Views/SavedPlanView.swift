import SwiftUI
import SwiftData
import UniformTypeIdentifiers

// It observes the PlannerViewModel for state changes and triggers commands on it.
// Collaborates with SwiftData for persistence and reactive data fetching.
struct SavedPlanView: View {
    // Observes the PlannerViewModel, which is an ObservableObject.
    // Changes to @Published properties in the VM cause this view to re-render.
    @ObservedObject var viewModel: PlannerViewModel
    
    // Injected SwiftData modelContext from the environment.
    // Acts as a unit-of-work/session for database operations.
    // Read from Environment to share context across the view hierarchy.
    @Environment(\.modelContext) private var context
    
    // Reactive fetch request for RetirementPlan entities.
    // SwiftData keeps this array live and updates the view on changes.
    @Query private var plans: [RetirementPlan]
    
    // View-local state for controlling the file export sheet presentation.
    // Use @State for transient UI state that doesn't belong in the model.
    @State private var showExporter: Bool = false

    var body: some View {
        // Composes a read-only UI that reads from the VM state and triggers commands on it.
        // Follows unidirectional data flow: VM state drives UI, UI events send commands to VM.
        ScrollView {
            VStack(spacing: 24) {
                Text("My Retirement Plans")
                    .font(.title2.bold())

                Text("Save and manage your planning scenarios")
                    .font(.subheadline)
                    .foregroundStyle(.secondary) // adaptive color

                // --- Summary card displaying current plan details ---
                VStack(spacing: 12) {
                    Circle()
                        .fill(Color.yellow.opacity(0.2))
                        .frame(width: 40, height: 40)
                        .overlay(Image(systemName: "crown.fill").foregroundColor(.yellow))
                        .font(.system(size: 25))

                    Text("Current Plan Value")
                        .font(.subheadline)
                        .foregroundStyle(.secondary) // adaptive color

                    // The estimated value is a computed property in the VM (business logic).
                    // Formatting to zero decimal places is a view concern using specifier.
                    Text("£\(viewModel.estimatedValue, specifier: "%.0f")")
                        .font(.title.bold())
                        .foregroundColor(.purple)

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Age Range")
                                .font(.caption)
                                .foregroundStyle(.secondary) // adaptive color
                            Text("\(viewModel.plan.currentAge) - \(viewModel.plan.retirementAge)")
                        }
                        Spacer()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Monthly Contributions")
                                .font(.caption)
                                .foregroundStyle(.secondary) // adaptive color
                            Text("£\(Int(viewModel.plan.monthlyContribution))")
                        }
                        .frame(width: 120, alignment: .leading)
                    }

                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Current Savings")
                                .font(.caption)
                                .foregroundStyle(.secondary) // adaptive color
                            Text("£\(Int(viewModel.plan.currentSavings))")
                        }
                        Spacer()
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Return Rate")
                                .font(.caption)
                                .foregroundStyle(.secondary) // adaptive color
                            Text("\(Int(viewModel.plan.annualReturnRate))%")
                        }
                        .frame(width: 120, alignment: .leading)
                    }
                }
                .padding()
                .background(Color.cardBG) // adaptive color
                .cornerRadius(20)
                .shadow(radius: 5)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.gray.opacity(0.15), lineWidth: 1)
                )
               
                // Export button overlay:
                // Tapping sets showExporter = true, which triggers the file export sheet.
                .overlay(alignment: .topTrailing) {
                    Button {
                        showExporter = true
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .padding(10)
                            .background(Circle().fill(Color.purple))
                    }
                    .accessibilityLabel("Export CSV")
                    .padding(12)
                }
                .padding(.horizontal)

                // --- Save row ---
                // Command-style call into VM to save the current plan via SwiftData.
                // VM flips @Published alert state on completion; view reacts by showing alert.
                HStack(alignment: .center, spacing: 12) {
                    Circle()
                        .fill(Color.green.opacity(0.15))
                        .frame(width: 44, height: 44)
                        .overlay(Image(systemName: "square.and.arrow.down").foregroundColor(.green))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Save Current Plan")
                            .font(.subheadline).bold()
                        Text("Store your current retirement planning settings")
                            .font(.caption)
                            .foregroundStyle(.secondary) // adaptive color
                    }

                    Spacer()
                    // Added: Calls viewModel.savePlan with SwiftData context to persist the current plan
                    Button(action: { viewModel.savePlan(context: context) }) {
                        Text("Save Plan")
                            .font(.subheadline).bold()
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color.green))
                            .foregroundColor(.white)
                    }
                }
                .padding()
                .background(Color.cardBG) // adaptive color
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.green.opacity(0.5), lineWidth: 1)
                )
                .shadow(radius: 3)
                .padding(.horizontal)

                // --- Load row ---
                // Read path: VM fetches saved plan using a fetch descriptor.
                // State replacement: VM assigns loaded plan to `plan` property,
                // which propagates changes to all views observing it.
                HStack(alignment: .center, spacing: 12) {
                    Circle()
                        .fill(Color.blue.opacity(0.15))
                        .frame(width: 44, height: 44)
                        .overlay(Image(systemName: "folder.fill").foregroundColor(.blue))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Load Saved Plan")
                            .font(.subheadline).bold()
                        Text("Restore your previously saved retirement plan")
                            .font(.caption)
                            .foregroundStyle(.secondary) // adaptive color
                    }

                    Spacer()

                    Button(action: { viewModel.loadPlan(context: context) }) {
                        Text("Load Plan")
                            .font(.subheadline).bold()
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.cardBG) // adaptive color
                            .overlay(
                                Capsule()
                                    .stroke(Color.blue, lineWidth: 1)
                            )
                            .foregroundColor(.blue)
                    }
                }
                .padding()
                .background(Color.cardBG) // adaptive color
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.blue.opacity(0.5), lineWidth: 0.5)
                )
                .shadow(radius: 3)
                .padding(.horizontal)

                // --- Reset row ---
                // Restores default model instance in VM without any I/O.
                // Pure state mutation resets plan to initial values.
                HStack(alignment: .center, spacing: 12) {
                    Circle()
                        .fill(Color.red.opacity(0.15))
                        .frame(width: 44, height: 44)
                        .overlay(Image(systemName: "arrow.uturn.left.circle.fill").foregroundColor(.red))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Reset to Default")
                            .font(.subheadline).bold()
                        Text("Start over with default planning values")
                            .font(.caption)
                            .foregroundStyle(.secondary) // adaptive color
                    }

                    Spacer()

                    Button(action: { viewModel.resetPlan() }) {
                        Text("Reset Plan")
                            .font(.subheadline).bold()
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.cardBG) // adaptive color
                            .overlay(
                                Capsule()
                                    .stroke(Color.red, lineWidth: 1)
                            )
                            .foregroundColor(.red)
                    }
                }
                .padding()
                .background(Color.cardBG) // adaptive color
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.red.opacity(0.5), lineWidth: 0.5)
                )
                .shadow(radius: 3)
                .padding(.horizontal)
            }
            // Alert presentation bound to @Published alertMessage (String) and showAlert (Bool).
            // Decouples error and success reporting from UI logic.
            .alert(viewModel.alertMessage, isPresented: $viewModel.showAlert) {
                Button("OK", role: .cancel) { }
            }
        }
        .background(Color.canvasBG) // adaptive color for scroll background
        /*
         fileExporter presents the system share sheet to export files.
         Uses CSVDocument (a FileDocument) to encapsulate CSV data.
         UniformTypeIdentifiers advertise the content type (.commaSeparatedText).
         Completion handler maps success/failure to VM alert state for user feedback.
         */
        .fileExporter(
            isPresented: $showExporter,
            document: CSVDocument(data: viewModel.exportCSV().data),
            contentType: .commaSeparatedText,
            defaultFilename: "RetireRight_Export"
        ) { result in
            switch result {
            case .success:
                viewModel.alertMessage = "CSV saved."
            case .failure(let err):
                viewModel.alertMessage = "Export failed: \(err.localizedDescription)"
            }
            viewModel.showAlert = true
        }
    }
}

#Preview {
    // In-memory model container for isolation and determinism of previews and tests.
    NavigationStack {
        SavedPlanView(viewModel: PlannerViewModel(plan: RetirementPlan()))
            .modelContainer(for: RetirementPlan.self, inMemory: true)
    }
}
