import SwiftUI

struct SetupView: View {
    @Binding var server: String
    var isFirstRun: Bool
    var onConnect: (String) -> Void

    @State private var text: String = ""
    @FocusState private var focused: Bool

    var body: some View {
        ZStack {
            Color(red: 0.055, green: 0.065, blue: 0.09).ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                HStack(spacing: 11) {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(LinearGradient(colors: [Color(red: 0.18, green: 0.49, blue: 0.98),
                                                      Color(red: 0.09, green: 0.30, blue: 0.86)],
                                             startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 40, height: 40)
                        .overlay(Text("远").font(.system(size: 21, weight: .bold)).foregroundColor(.white))
                    Text(isFirstRun ? "连接你的设备" : "服务器地址")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)
                }
                .padding(.top, isFirstRun ? 50 : 26)

                Text("填运行 RemoteServer.exe 的那台电脑地址。\n同一个 WiFi 填局域网 IP；出门在外填 Tailscale 的 100.x 地址。")
                    .font(.system(size: 13))
                    .foregroundColor(.white.opacity(0.55))
                    .lineSpacing(4)

                TextField("http://192.168.1.8:8000", text: $text)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .focused($focused)
                    .padding(14)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(10)
                    .foregroundColor(.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .onSubmit { onConnect(text) }

                Button(action: { onConnect(text) }) {
                    Text("连接")
                        .font(.system(size: 16, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(LinearGradient(colors: [Color(red: 0.18, green: 0.49, blue: 0.98),
                                                            Color(red: 0.09, green: 0.30, blue: 0.86)],
                                                   startPoint: .leading, endPoint: .trailing))
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }

                if !isFirstRun {
                    Button(action: { onConnect(server) }) {
                        Text("重新连接")
                            .font(.system(size: 14))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .foregroundColor(.white.opacity(0.75))
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
                            )
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 22)
        }
        .onAppear {
            text = server
        }
    }
}