import SwiftUI

struct ContentView: View {
    @Environment(\.dismiss) private var dismiss

    var onRegister: () -> Void = {}

    var body: some View {
        GeometryReader { geometry in
            let scale = min(geometry.size.width / 393, geometry.size.height / 820)

            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.86, green: 0.84, blue: 1), .white],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                WelcomeContent(onClose: { dismiss() }, onRegister: onRegister)
                    .frame(width: 393, height: 820)
                    .scaleEffect(scale)
                    .frame(width: geometry.size.width, height: geometry.size.height)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.light)
    }
}

private struct WelcomeContent: View {
    let onClose: () -> Void
    let onRegister: () -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundStyle(Color.welcomeInk)
                    .frame(width: 38, height: 38)
                    .background(.white, in: Circle())
                    .shadow(color: .black.opacity(0.15), radius: 5, y: 3)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("閉じる")
            .position(x: 352, y: 74)

            Text("Hello\nSpeakBUDDY")
                .font(.system(size: 36, weight: .bold))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .foregroundStyle(Color.welcomeInk)
                .frame(width: 360, height: 100)
                .position(x: 196.5, y: 151)

            GrowthGraph()
                .frame(width: 270, height: 325)
                .position(x: 196.5, y: 444.5)

            Image("protty")
                .resizable()
                .scaledToFit()
                .frame(width: 170, height: 158)
                .position(x: 125, y: 312)
                .accessibilityHidden(true)

            WelcomeMessage()
                .position(x: 196.5, y: 674)

            Button(action: onRegister) {
                Text("プランに登録する")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Color(red: 0.21, green: 0.64, blue: 1), in: Capsule())
                    .overlay(Capsule().stroke(.white, lineWidth: 1.5))
                    .shadow(color: .black.opacity(0.2), radius: 4, y: 3)
            }
            .buttonStyle(.plain)
            .frame(width: 350)
            .position(x: 196.5, y: 765)
        }
    }
}

private struct GrowthGraph: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    var body: some View {
        HStack(alignment: .bottom, spacing: 26) {
            GrowthBar(label: "現在", height: 66, isVisible: hasAppeared)
            GrowthBar(label: "3ヶ月", height: 100, isVisible: hasAppeared)
            GrowthBar(label: "1年", height: 220, isVisible: hasAppeared)
            GrowthBar(label: "2年", height: 300, isVisible: hasAppeared)
        }
        .task {
            guard !hasAppeared else { return }
            if reduceMotion {
                hasAppeared = true
                return
            }

            do {
                try await Task.sleep(for: .milliseconds(800))
                withAnimation(.easeInOut(duration: 1.0)) {
                    hasAppeared = true
                }
            } catch {
                // SwiftUI cancels this task when the screen disappears.
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("英語力の成長。現在、3ヶ月、1年、2年の順にレベルアップ")
    }
}

private struct GrowthBar: View {
    let label: LocalizedStringKey
    let height: CGFloat
    let isVisible: Bool

    var body: some View {
        VStack(spacing: 8) {
            UnevenRoundedRectangle(topLeadingRadius: 3, topTrailingRadius: 3)
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.32, green: 0.77, blue: 0.99),
                            Color(red: 0.13, green: 0.56, blue: 1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 48, height: isVisible ? height : 0)
                .frame(height: 300, alignment: .bottom)

            Text(label)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.welcomeInk)
                .frame(height: 17)
        }
    }
}

private struct WelcomeMessage: View {
    var body: some View {
        VStack(spacing: 7) {
            Text("スピークバディで")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color.welcomeInk)

            Text("レベルアップ")
                .font(.system(size: 30, weight: .bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(red: 0.34, green: 0.79, blue: 1),
                            Color(red: 0.14, green: 0.56, blue: 1)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }
}

private extension Color {
    static let welcomeInk = Color(red: 0.19, green: 0.21, blue: 0.21)
}

#Preview {
    ContentView()
}
