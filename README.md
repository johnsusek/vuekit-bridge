# vuekit-bridge

VueKitBridge is the Swift half of [VueKit](https://github.com/johnsusek/vuekit). It exposes AppKit classes to a JavaScriptCore context so your Vue components can create and update real AppKit views, and it sends control actions, input events and delegate calls back to the component that owns each view.

## Requirements

- macOS 10.15 or later
- Swift tools 5.3
- [FrameworkBridge](https://github.com/johnsusek/framework-bridge) and [SwiftyJSON](https://github.com/SwiftyJSON/SwiftyJSON), both tracked on their `master` branches

## Installation

The package has no tagged releases, so point SwiftPM at `master`:

```swift
dependencies: [
  .package(name: "VueKitBridge", url: "https://github.com/johnsusek/vuekit-bridge.git", .branch("master"))
],
targets: [
  .target(name: "MyApp", dependencies: ["VueKitBridge"])
]
```

Your app bundle needs two resources. If either is missing, the app exits at launch.

- `classesToRegister.json`: the class names to expose to JavaScript, grouped by framework
- `vuekit-bundle.es.js`: your compiled Vue app

## Usage

Pass a `JSContext` to `BridgeTender` and load the bundle. VueKit's Xcode template does this in its `AppDelegate`:

```swift
import AppKit
import JavaScriptCore
import VueKitBridge

@NSApplicationMain
class AppDelegate: NSObject, NSApplicationDelegate {
  func applicationDidFinishLaunching(_: Notification) {
    guard let context = JSContext() else {
      NSLog("Could not create JSContext!")
      return
    }

    let bridgeTender = BridgeTender(context: context)
    bridgeTender.loadJSBundle()
  }
}
```

## Main types

- `BridgeTender`: the only public type. `init(context:)` exposes the classes in `classesToRegister.json`, sets exception handlers, adds a `VueKitLog` global and starts the event monitor. `loadJSBundle()` evaluates `vuekit-bundle.es.js` from the main bundle.
- `VueKitNode`: pairs an AppKit object with a component's props. JavaScript makes one with `VueKitNode.create(instance, props, emitEvent, emitAction)`. When the object is an `NSControl`, the control targets the node, which passes actions to `emitAction`; table, outline, collection, browser and toolbar views get a delegate too.
- `Events`: a local `NSEvent` monitor. For each mouse, keyboard or gesture event it finds the view under the cursor and calls the `emitEvent` of that view's node.
- `JSDelegate`: the base class for delegates. Its `responds(to:)` returns true only if the node's props hold a function with the matching callback name, which it derives by dropping the view name from the selector: `numberOfRowsInTableView:` maps to `onNumberOfRows`.
- `TableViewDelegate`, `OutlineViewDelegate`, `CollectionViewDelegate`, `BrowserDelegate`: hand-written delegate and data source methods for `NSTableView`, `NSOutlineView`, `NSCollectionView` and `NSBrowser`.
- `AnyDelegate`: adds an implementation for each optional method of an Objective-C protocol at runtime with `class_addMethod`, so the protocol needs no hand-written class. `NSToolbar` uses it with `NSToolbarDelegate`. Only methods with one or three arguments get an implementation.

## JavaScript side

The Vue renderer, the components and the `create-vuekit-app` template are in [johnsusek/vuekit](https://github.com/johnsusek/vuekit).

A component that implements a delegate callback such as `onNumberOfRows`: [example needed]

## License

MIT
