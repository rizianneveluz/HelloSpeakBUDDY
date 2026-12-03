import SwiftUI

struct ContentView: View {
    @State private var showsUnavailableAlert = false
    @State private var animationID = UUID()

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                HeaderButton(symbol: "arrow.clockwise", label: "アニメーションを再生") {
                    animationID = UUID()
                }
                HeaderButton(symbol: "xmark", label: "閉じる") {
                    showsUnavailableAlert = true
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)

            GeometryReader { geometry in
                ScrollView {
                    WelcomeContent(
                        availableHeight: max(0, geometry.size.height - 32),
                        animationID: animationID,
                        onRegister: { showsUnavailableAlert = true }
                    )
                    .frame(maxWidth: 1_000)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: geometry.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .background {
            LinearGradient(
                colors: [Color(red: 0.86, green: 0.84, blue: 1), .white],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        }
        .preferredColorScheme(.light)
        .alert("この機能は現在ご利用いただけません", isPresented: $showsUnavailableAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("今後のアップデートをお楽しみに！")
        }
    }
}

private struct HeaderButton: View {
    let symbol: String
    let label: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 19, weight: .bold))
                .foregroundStyle(Color.welcomeInk)
                .frame(width: 38, height: 38)
                .background(.white, in: Circle())
                .shadow(color: .black.opacity(0.15), radius: 5, y: 3)
                .frame(width: 44, height: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

private struct WelcomeContent: View {
    let availableHeight: CGFloat
    let animationID: UUID
    let onRegister: () -> Void

    var body: some View {
        WelcomeLayout(availableHeight: availableHeight) {
            Text("Hello\nSpeakBUDDY")
                .font(.system(size: 36, weight: .bold))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .foregroundStyle(Color.welcomeInk)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)

            GrowthIllustration(animationID: animationID)

            WelcomeMessage()
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .center)

            RegistrationButton(action: onRegister)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

// One layout keeps the same graph identity when the window changes width.
struct WelcomeLayout: Layout {
    let availableHeight: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = max(0, proposal.width ?? 353)
        let frames = frames(width: width, subviews: subviews)
        return CGSize(width: width, height: frames.map(\.maxY).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let frames = frames(width: bounds.width, subviews: subviews)
        for (subview, frame) in zip(subviews, frames) {
            subview.place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                anchor: .topLeading,
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func frames(width: CGFloat, subviews: Subviews) -> [CGRect] {
        guard subviews.count == 4 else { return [] }
        let textWidth = min(usesColumns(width: width) ? (width - 48) / 2 : width, 350)
        return frames(
            width: width,
            titleHeight: subviews[0].sizeThatFits(ProposedViewSize(width: textWidth, height: nil)).height,
            messageHeight: subviews[2].sizeThatFits(ProposedViewSize(width: textWidth, height: nil)).height,
            buttonHeight: subviews[3].sizeThatFits(ProposedViewSize(width: textWidth, height: nil)).height
        )
    }

    private func usesColumns(width: CGFloat) -> Bool {
        width >= 680 || (width >= 500 && width > availableHeight)
    }

    // Accept measured sizes so geometry can be verified independently of rendering.
    func frames(width: CGFloat, titleHeight: CGFloat, messageHeight: CGFloat, buttonHeight: CGFloat) -> [CGRect] {
        let isWide = usesColumns(width: width)
        let columnWidth = isWide ? (width - 48) / 2 : width
        let textWidth = min(columnWidth, 350)
        let fixedHeight = titleHeight + messageHeight + buttonHeight
        let idealIllustrationHeight = min(columnWidth, isWide ? 420 : 353) * 370 / 353
        // Preserve readable text and controls; reduce artwork and gaps to fit the viewport.
        let gap = isWide ? min(32, max(12, (availableHeight - fixedHeight) / 2)) :
            min(28, max(12, (availableHeight - fixedHeight - 200) / 3))
        let illustrationBudget = isWide ? availableHeight : availableHeight - fixedHeight - gap * 3
        let illustrationHeight = min(idealIllustrationHeight, max(160, illustrationBudget))
        let illustrationWidth = illustrationHeight * 353 / 370

        if isWide {
            let textHeight = fixedHeight + gap * 2
            let height = max(textHeight, illustrationHeight)
            let x = (columnWidth - textWidth) / 2
            let y = (height - textHeight) / 2
            return [
                CGRect(x: x, y: y, width: textWidth, height: titleHeight),
                CGRect(x: columnWidth + 48 + (columnWidth - illustrationWidth) / 2,
                       y: (height - illustrationHeight) / 2,
                       width: illustrationWidth, height: illustrationHeight),
                CGRect(x: x, y: y + titleHeight + gap, width: textWidth, height: messageHeight),
                CGRect(x: x, y: y + textHeight - buttonHeight, width: textWidth, height: buttonHeight)
            ]
        }

        let graphY = titleHeight + gap
        let messageY = graphY + illustrationHeight + gap
        return [
            CGRect(x: (width - textWidth) / 2, y: 0, width: textWidth, height: titleHeight),
            CGRect(x: (width - illustrationWidth) / 2, y: graphY,
                   width: illustrationWidth, height: illustrationHeight),
            CGRect(x: (width - textWidth) / 2, y: messageY, width: textWidth, height: messageHeight),
            CGRect(x: (width - textWidth) / 2, y: messageY + messageHeight + gap,
                   width: textWidth, height: buttonHeight)
        ]
    }
}

private struct GrowthIllustration: View {
    let animationID: UUID

    var body: some View {
        GeometryReader { geometry in
            let scale = geometry.size.width / 353
            ZStack(alignment: .topLeading) {
                GrowthGraph()
                    .id(animationID)
                    .frame(width: 270, height: 325)
                    .offset(x: 41.5, y: 45)

                Image("protty")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 170, height: 158)
                    .offset(x: 20, y: 0)
                    .accessibilityHidden(true)
            }
            .frame(width: 353, height: 370, alignment: .topLeading)
            .scaleEffect(scale, anchor: .topLeading)
        }
    }
}

private struct RegistrationButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("プランに登録する")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 17)
                .background(Color(red: 0.21, green: 0.64, blue: 1), in: Capsule())
                .overlay(Capsule().stroke(.white, lineWidth: 1.5))
                .shadow(color: .black.opacity(0.2), radius: 4, y: 3)
        }
        .buttonStyle(.plain)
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
        .accessibilityIdentifier("growthGraph")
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
