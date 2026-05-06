import SwiftUI
import CoreLocation

struct OnboardingView: View {
    @EnvironmentObject var appState: AppState
    @StateObject private var vm = OnboardingViewModel()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            switch vm.currentPage {
            case 0: welcomePage
            case 1: locationPage
            case 2: healthKitPage
            default: EmptyView()
            }
        }
    }

    private var welcomePage: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.green.opacity(0.15))
                        .frame(width: 120, height: 120)
                    Image(systemName: "figure.run.circle.fill")
                        .font(.system(size: 64))
                        .foregroundColor(.green)
                }

                Text("Runtyme")
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .foregroundColor(.white)

                Text("Track every mile.\nOwe every stride.")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            Spacer()

            CTAButton(title: "Get Started", icon: "arrow.right") {
                vm.currentPage = 1
            }
            .padding(.horizontal, 32)
        }
        .padding(.bottom, 48)
    }

    private var locationPage: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.15))
                        .frame(width: 100, height: 100)
                    Image(systemName: "location.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.blue)
                }

                Text("Location Access")
                    .font(.title.bold())
                    .foregroundColor(.white)

                Text("Runtyme uses GPS to map your routes and calculate pace and distance accurately.\n\nSelect \"Always Allow\" so runs continue tracking when your screen is locked.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            VStack(spacing: 12) {
                if vm.locationGranted {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Location access granted")
                            .foregroundColor(.green)
                    }
                    CTAButton(title: "Next", icon: "arrow.right") {
                        vm.currentPage = 2
                    }
                } else {
                    CTAButton(title: "Enable Location") {
                        vm.requestLocation()
                    }
                    Button("Skip for now") { vm.currentPage = 2 }
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 32)
        }
        .padding(.bottom, 48)
    }

    private var healthKitPage: some View {
        VStack(spacing: 32) {
            Spacer()

            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.red.opacity(0.15))
                        .frame(width: 100, height: 100)
                    Image(systemName: "heart.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.red)
                }

                Text("Apple Health")
                    .font(.title.bold())
                    .foregroundColor(.white)

                Text("Save your runs to Apple Health to keep all your fitness data in one place. Workouts will appear in the Fitness and Health apps.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            Spacer()

            VStack(spacing: 12) {
                if vm.healthKitAuthorized {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Health access granted")
                            .foregroundColor(.green)
                    }
                    CTAButton(title: "Start Running", icon: "figure.run") {
                        appState.completeOnboarding()
                    }
                } else {
                    CTAButton(title: "Connect Health", icon: "heart.fill") {
                        vm.requestHealthKit {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                appState.completeOnboarding()
                            }
                        }
                    }
                    Button("Skip") { appState.completeOnboarding() }
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 32)
        }
        .padding(.bottom, 48)
    }
}
