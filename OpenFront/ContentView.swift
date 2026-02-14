import SwiftUI

struct ContentView: View {
    @StateObject private var webViewModel = WebViewModel()
    @State private var showSettings = false
    @State private var showShareSheet = false

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if webViewModel.isOffline {
                OfflineView {
                    webViewModel.retry()
                }
                .transition(.opacity)
            } else {
                ZStack(alignment: .top) {
                    GameWebView(viewModel: webViewModel)
                        .ignoresSafeArea()

                    // Loading progress bar
                    if webViewModel.estimatedProgress < 1.0 {
                        ProgressView(value: webViewModel.estimatedProgress)
                            .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                            .frame(height: 3)
                            .animation(.easeInOut, value: webViewModel.estimatedProgress)
                    }
                }

                // Floating toolbar
                VStack {
                    Spacer()
                    HStack(spacing: 20) {
                        Spacer()

                        Button {
                            HapticManager.shared.impact(.light)
                            webViewModel.reload()
                        } label: {
                            Image(systemName: "arrow.clockwise")
                                .toolbarButtonStyle()
                        }

                        Button {
                            HapticManager.shared.impact(.light)
                            showShareSheet = true
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                                .toolbarButtonStyle()
                        }

                        Button {
                            HapticManager.shared.impact(.light)
                            showSettings = true
                        } label: {
                            Image(systemName: "gearshape")
                                .toolbarButtonStyle()
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)
                }
            }
        }
        .statusBarHidden(true)
        .sheet(isPresented: $showSettings) {
            SettingsView(viewModel: webViewModel)
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [URL(string: "https://openfront.io")!])
        }
        .animation(.easeInOut(duration: 0.3), value: webViewModel.isOffline)
    }
}

// MARK: - Toolbar Button Style

extension Image {
    func toolbarButtonStyle() -> some View {
        self
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(width: 40, height: 40)
            .background(.ultraThinMaterial, in: Circle())
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    ContentView()
}
