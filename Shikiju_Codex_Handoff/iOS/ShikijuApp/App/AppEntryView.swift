import SwiftUI

struct AppEntryView: View {
    @EnvironmentObject private var store: AppStore
    var body: some View {
        if store.isSignedIn { RootTabView() } else { LoginView() }
    }
}

private struct LoginView: View {
    enum Mode: String, CaseIterable { case signIn = "登入", register = "註冊" }
    @EnvironmentObject private var store: AppStore
    @State private var mode: Mode = .signIn
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""
    @State private var googleNotice = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [ShikijuTheme.background, Color(red: 0.83, green: 0.94, blue: 0.85)], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
            ScrollView {
                VStack(spacing: 20) {
                    Spacer(minLength: 36)
                    Image(systemName: "tree.fill").font(.system(size: 82)).foregroundStyle(ShikijuTheme.primary)
                    VStack(spacing: 6) {
                        Text("識樹").font(.system(size: 40, weight: .bold))
                        Text("地圖承載生活，關係長成一棵樹。").foregroundStyle(.secondary)
                    }
                    VStack(spacing: 14) {
                        Picker("帳號動作", selection: $mode) { ForEach(Mode.allCases, id: \.self) { Text($0.rawValue).tag($0) } }.pickerStyle(.segmented)
                        if mode == .register {
                            TextField("你的名字", text: $name).textContentType(.name).textFieldStyle(.roundedBorder)
                        }
                        TextField("Email", text: $email).textContentType(.emailAddress).textInputAutocapitalization(.never).keyboardType(.emailAddress).textFieldStyle(.roundedBorder)
                        SecureField("密碼（至少 6 個字元）", text: $password).textContentType(mode == .register ? .newPassword : .password).textFieldStyle(.roundedBorder)
                        if let error = store.authError { Text(error).font(.footnote).foregroundStyle(.red).frame(maxWidth: .infinity, alignment: .leading) }
                        Button { submit() } label: { Text(mode.rawValue).font(.headline).frame(maxWidth: .infinity).padding(.vertical, 8) }
                            .buttonStyle(.borderedProminent).tint(ShikijuTheme.primary)
                        HStack { Rectangle().frame(height: 1).foregroundStyle(.tertiary); Text("或").font(.caption).foregroundStyle(.secondary); Rectangle().frame(height: 1).foregroundStyle(.tertiary) }
                        Button { googleNotice = true } label: { Label("使用 Google 登入", systemImage: "g.circle.fill").frame(maxWidth: .infinity).padding(.vertical, 7) }.buttonStyle(.bordered)
                        Button("先以訪客身分體驗") { store.signInDemo() }.foregroundStyle(.secondary)
                    }.padding(20).background(.ultraThinMaterial).clipShape(RoundedRectangle(cornerRadius: 26))
                    Text("本機帳號只供 MVP 測試；正式發布前應改接後端身分驗證並安全雜湊密碼。").font(.footnote).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }.padding()
            }
        }
        .onChange(of: mode) { _, _ in store.authError = nil }
        .alert("需要 Google OAuth 設定", isPresented: $googleNotice) {
            Button("知道了", role: .cancel) { }
        } message: {
            Text("請提供 Firebase 專案的 GoogleService-Info.plist 與 iOS OAuth Client ID，才能啟用真正的 Google 登入。")
        }
    }

    private func submit() {
        store.authError = nil
        if mode == .register {
            _ = store.register(email: email, password: password, name: name)
        } else {
            _ = store.signIn(email: email, password: password)
        }
    }
}
