import CoreGraphics
import Testing
@testable import HelloSpeakBUDDY

@MainActor
struct WelcomeLayoutTests {
    @Test(arguments: [
        CGSize(width: 353, height: 600),
        CGSize(width: 426, height: 500),
        CGSize(width: 554, height: 314),
        CGSize(width: 960, height: 800)
    ])
    func contentFitsWithoutOverlap(in viewport: CGSize) {
        let frames = WelcomeLayout(availableHeight: viewport.height).frames(
            width: viewport.width, titleHeight: 92, messageHeight: 78, buttonHeight: 54
        )

        #expect(frames.count == 4)
        for frame in frames {
            #expect(frame.minX >= 0)
            #expect(frame.minY >= 0)
            #expect(frame.maxX <= viewport.width + 0.01)
            #expect(frame.maxY <= viewport.height + 0.01)
        }
        for first in frames.indices {
            for second in frames.indices where second > first {
                #expect(!frames[first].intersects(frames[second]))
            }
        }
        #expect(frames[3].height >= 44)
    }

    @Test
    func closedDuoLandscapeUsesTwoColumns() {
        let frames = WelcomeLayout(availableHeight: 314).frames(
            width: 554, titleHeight: 92, messageHeight: 78, buttonHeight: 54
        )
        #expect(frames[0].maxX < frames[1].minX)
        #expect(frames[3].midX == frames[0].midX)
    }

    @Test
    func portraitKeepsMessageAndButtonBelowGraph() {
        let frames = WelcomeLayout(availableHeight: 600).frames(
            width: 353, titleHeight: 92, messageHeight: 78, buttonHeight: 54
        )
        #expect(frames[0].maxY < frames[1].minY)
        #expect(frames[1].maxY < frames[2].minY)
        #expect(frames[2].maxY < frames[3].minY)
        #expect(abs(frames[2].midX - 176.5) < 0.01)
    }

    @Test
    func veryShortWindowsAllowOverflowInsteadOfOverlappingControls() {
        let frames = WelcomeLayout(availableHeight: 200).frames(
            width: 353, titleHeight: 92, messageHeight: 78, buttonHeight: 54
        )
        #expect(frames[3].maxY > 200)
        #expect(frames[1].maxY < frames[2].minY)
        #expect(frames[2].maxY < frames[3].minY)
        #expect(frames[3].height == 54)
    }
}
