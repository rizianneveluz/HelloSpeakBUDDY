# HelloSpeakBUDDY

A single-screen SwiftUI demo based on a supplied SpeakBUDDY design and graph animation reference. It presents the protty character, an animated growth graph, and Japanese promotional text.

## Running the app

The app was written using **Xcode 27.2**.

Minimum iOS requirement: **iOS 27.2**.

Open `HelloSpeakBUDDY.xcodeproj` in Xcode, select the `HelloSpeakBUDDY` scheme and an iPhone or iPad simulator, then run. A SwiftUI preview is also available in `ContentView.swift`.

## Architectural decisions

- **Keep the architecture proportional to the scope.** This is a presentation-only screen with no business functionality, networking, persistence, or registration flow. The implementation is centered in `HelloSpeakBUDDY/ContentView.swift`, with small private views for the controls, illustration, graph, and message. `MyApp.swift` provides the app entry point.
- **Use local SwiftUI state.** Alert presentation and animation replay are managed with `@State`. A separate view model or dependency layer would add complexity without serving the current requirements.
- **Adapt to the available space.** A custom SwiftUI `Layout` arranges the same views vertically in narrow windows and in two columns in wide or short landscape windows. Artwork and spacing adjust to the available height; scrolling remains a fallback for constrained windows. Text and buttons retain their own sizing rather than scaling the entire screen.
- **Preserve animation during resizing.** The graph keeps its identity across layout changes. The refresh button intentionally changes only the graph's identity to replay the animation.
- **Use the supplied asset and native drawing.** The character comes from `Assets.xcassets/protty.imageset`; SwiftUI shapes and gradients render the graph without a charting dependency.

As more functionality becomes necessary, architecture and design approaches such as **MVVM** and **Clean Architecture** will be considered. View models, domain logic, repositories, and dependency boundaries should be introduced where concrete requirements justify them.

## Current behavior

- All four bars grow together after an 800 ms delay, using a one-second ease-in-out animation.
- The refresh button to the left of X replays the graph animation.
- Reduce Motion displays the graph at its final heights without animation.
- X and **プランに登録する** display a Japanese unavailable-feature alert. They do not dismiss the screen or start registration.
- The layout supports portrait and landscape on iPhone and iPad, including the iPhone Duo's closed and open displays.

## Tests

Select the `HelloSpeakBUDDY` scheme and an iOS simulator, then choose **Product → Test** (⌘U).

- `HelloSpeakBUDDYTests` uses Swift Testing to check layout bounds, non-overlapping content, portrait ordering, the closed Duo landscape breakpoint, and scrolling fallback in very short windows.
- `HelloSpeakBUDDYUITests` uses XCUIAutomation to check both Japanese alerts and their dismissal, refresh-button placement, rendered bar reset and growth after refresh (including refreshing during playback), and registration-button visibility after device rotation.

The UI tests launch the app using `AppUnderTestBundleIdentifier` in the test target's `Info.plist`. Update it if the app's bundle identifier changes. Replay tests measure blue bar pixels in graph screenshots and allow timing tolerance for simulator scheduling. Exact easing and Reduce Motion behavior still require visual verification.

## Screenshots

### iPhone 17

| Portrait | Landscape |
| --- | --- |
| <img src="Screenshots/iPhone 17 - Portrait.png" /> | <img src="Screenshots/iPhone 17 - Landscape.png" /> |

### iPhone Duo

| Open - Portrait | Open - Landscape | Closed - Portrait | Closed - Landscape |
| --- | --- | --- | --- |
| <img src="Screenshots/iPhone Duo - Open - Portrait.png" /> | <img src="Screenshots/iPhone Duo - Open - Landscape.png" /> | <img src="Screenshots/iPhone Duo - Closed - Portrait.png" /> | <img src="Screenshots/iPhone Duo - Closed - Landscape.png" /> |


### iPad Pro 13-inch

| Portrait | Landscape |
| --- | --- |
| <img src="Screenshots/iPad Pro 13-inch - Portrait.png" /> | <img src="Screenshots/iPad Pro 13-inch - Landscape.png" /> |