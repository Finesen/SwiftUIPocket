import SwiftUI

@main
struct SwiftUIPocketApp: App {
    var body: some Scene {
        WindowGroup { PocketView() }
    }
}

// A local counter for small wins. No account or network access.
struct PocketView: View {
    @AppStorage("wins") private var wins = 0
    @State private var confirmReset = false
    private let mint = Color(red: 0.60, green: 0.98, blue: 0.77)

    var body: some View {
        ZStack {
            LinearGradient(colors: [
                Color(red: 0.06, green: 0.17, blue: 0.19),
                Color(red: 0.04, green: 0.07, blue: 0.12)
            ], startPoint: .topLeading, endPoint: .bottomTrailing)
            .ignoresSafeArea()

            ViewThatFits(in: .vertical) {
                content
                ScrollView { content }
            }
            .padding(.horizontal, 26)
            .padding(.vertical, 20)
        }
        .preferredColorScheme(.dark)
        .alert("清空所有记录？", isPresented: $confirmReset) {
            Button("取消", role: .cancel) { }
            Button("清空", role: .destructive) { wins = 0 }
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Label("微光", systemImage: "sparkles")
                    .font(.title2.bold()).foregroundStyle(mint)
                Spacer()
                Button("清空") { confirmReset = true }
                    .disabled(wins == 0)
                    .foregroundStyle(.white.opacity(wins == 0 ? 0.35 : 0.85))
            }
            Spacer(minLength: 10)
            Text("每一小步，都算数。").font(.title.bold())
            Text("完成一件小事，就点亮一格。").foregroundStyle(.secondary)

            ZStack {
                ForEach(0..<12, id: \.self) { index in
                    Capsule()
                        .fill(index < lit ? mint : Color.white.opacity(0.12))
                        .frame(width: 11, height: 27)
                        .offset(y: -104)
                        .rotationEffect(.degrees(Double(index) * 30))
                }
                VStack(spacing: 2) {
                    Text("\(wins)")
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.3)
                        .frame(width: 160)
                    Text("件小事").font(.subheadline).foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 252)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("累计完成 \(wins) 件小事")
            .animation(.easeInOut(duration: 0.24), value: wins)

            Spacer(minLength: 10)
            Button {
                wins += 1
            } label: {
                Label("记下一件", systemImage: "plus")
                    .font(.headline)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(mint, in: Capsule())
                    .foregroundStyle(Color.black)
            }
            .buttonStyle(.plain)
            Button("撤销上一次") { wins = max(0, wins - 1) }
                .disabled(wins == 0)
                .frame(maxWidth: .infinity, minHeight: 44)
                .tint(mint)
        }
        .frame(maxWidth: 480)
    }

    private var lit: Int {
        wins == 0 ? 0 : (wins - 1) % 12 + 1
    }
}
