import AppKit
import SwiftUI

/// Compiled into a copy of an app that is only for filming, never into the app itself. Its window stays behind everything
/// and takes clicks from here, so nothing comes to the front and the pointer of the Mac isn't moved.
@MainActor enum Backstage {
    /// Looks the way it does in front. Those names are AppKit's own, which is one more reason to keep this out of a real app.
    private final class Front: NSWindow {
        override var isKeyWindow: Bool { true }
        override var isMainWindow: Bool { true }
        @objc(_hasActiveAppearance) func active() -> Bool { true }
        @objc(_hasActiveAppearanceIgnoringKeyFocus) func activeAnyway() -> Bool { true }
        @objc(_hasActiveControls) func activeControls() -> Bool { true }
        @objc(hasKeyAppearance) func key() -> Bool { true }
        @objc(hasMainAppearance) func main() -> Bool { true }
    }

    private(set) static var window: NSWindow!

    static func show(_ view: some View, width: Double, height: Double, dark: Bool = false) {
        NSApplication.shared.setActivationPolicy(.accessory)
        NSApplication.shared.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
        window = Front(
            contentRect: NSRect(x: 60, y: 60, width: width, height: height),
            styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView], backing: .buffered, defer: false
        )
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.contentView = NSHostingView(rootView: view)
        window.setContentSize(NSSize(width: width, height: height))
        window.orderBack(nil)
    }

    /// Says the window's number and waits. A line "go" plays the story. "120 300" clicks there and "scroll 200" scrolls,
    /// to find out where things are before the story is written.
    static func play(_ story: @escaping @MainActor () async -> Void) {
        Task {
            try? await Task.sleep(for: .seconds(1.5))
            print("window \(window.windowNumber)"); fflush(stdout)
            let lines = AsyncStream<String> { c in Thread { while let line = readLine() { c.yield(line) }; c.finish() }.start() }
            for await line in lines {
                let words = line.split(separator: " ")
                if line == "go" { start = CACurrentMediaTime(); say("start"); await story(); say("end") }
                else if words.first == "scroll", let far = words.last.flatMap({ Double($0) }) { await scroll(far) }
                else if words.count == 2, let x = Double(words[0]), let y = Double(words[1]) { await click(x, y) }
            }
            exit(0)
        }
        NSApplication.shared.run()
    }

    private static var start = 0.0

    /// Waits until that second of the story, however long the steps before it took.
    static func at(_ second: Double) async { try? await Task.sleep(for: .seconds(max(0, start + second - CACurrentMediaTime()))) }

    static func say(_ what: String) { print(String(format: "%.4f %@", CACurrentMediaTime(), what)); fflush(stdout) }

    /// In points from the top left of the window.
    static func click(_ x: Double, _ y: Double) async {
        say("click \(x) \(y)")
        send(.leftMouseDown, x, y)
        try? await Task.sleep(for: .milliseconds(70))
        send(.leftMouseUp, x, y)
    }

    private static func send(_ type: NSEvent.EventType, _ x: Double, _ y: Double) {
        window.sendEvent(NSEvent.mouseEvent(
            with: type, location: NSPoint(x: x, y: window.contentView!.bounds.height - y), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseDown ? 1 : 0
        )!)
    }

    /// The first thing in the window that has more than it shows.
    static func scroll(_ far: Double, seconds: Double = 0.85) async {
        func find(_ view: NSView) -> NSScrollView? {
            if let s = view as? NSScrollView, (s.documentView?.frame.height ?? 0) > s.contentView.bounds.height + 1 { return s }
            return view.subviews.lazy.compactMap(find).first
        }
        guard let view = find(window.contentView!) else { return say("nothing to scroll") }
        view.verticalScroller?.alphaValue = 0
        let from = view.contentView.bounds.origin.y, most = view.documentView!.frame.height - view.contentView.bounds.height, began = CACurrentMediaTime()
        say("scroll \(far) of \(most)")
        while true {
            // A short push, then it rolls out.
            let t = min(1, (CACurrentMediaTime() - began) / seconds), push = min(1, t / 0.08)
            let p = (1 - exp(-4.6 * t)) / (1 - exp(-4.6)) * push * push
            view.contentView.scroll(to: NSPoint(x: 0, y: min(most, from + far * p)))
            view.reflectScrolledClipView(view.contentView)
            if t >= 1 { break }
            try? await Task.sleep(for: .milliseconds(4))
        }
    }
}
