import SwiftUI

struct RootView: View {
    @AppStorage("server") private var server: String = ""
    @State private var current: URL? = nil
    @State private var showSetup = false
    @State private var token = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if let url = current {
                RemoteWebView(url: url, reloadToken: token)
                    .ignoresSafeArea()

                VStack {
                    HStack {
                        Spacer()
                        Button(action: { showSetup = true }) {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white.opacity(0.55))
                                .padding(9)
                                .background(Color.black.opacity(0.4))
                                .clipShape(Circle())
                        }
                    }
                    .padding(.top, 6)
                    .padding(.trailing, 10)
                    Spacer()
                }
            } else {
                SetupView(server: $server, isFirstRun: true) { value in
                    open(value)
                }
            }
        }
        .onAppear {
            if current == nil && !server.isEmpty {
                open(server)
            }
        }
        .sheet(isPresented: $showSetup) {
            SetupView(server: $server, isFirstRun: false) { value in
                showSetup = false
                open(value)
            }
        }
    }

    private func open(_ raw: String) {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.isEmpty { return }
        if !s.lowercased().hasPrefix("http") { s = "http://" + s }
        if !s.hasSuffix("/") { s += "/" }
        guard let url = URL(string: s) else { return }
        server = s
        current = url
        token += 1
    }
}