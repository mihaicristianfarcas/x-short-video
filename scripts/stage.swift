import AppKit
import ApplicationServices
import ScreenCaptureKit
// Films an app on screen: brings it to the front, moves the real pointer, clicks, scrolls and records. stage.sh builds and runs it.
// Every other app that runs when it begins is left out of the picture, notifications too. The app’s own menus and popovers are in it.

struct Problem: Error { var text: String; init(_ text: String) { self.text = text } }

// MARK: What is in the window

struct Thing { var element: AXUIElement; var role: String; var names: [String]; var frame: CGRect }

func read(_ element: AXUIElement, _ name: String) -> CFTypeRef? {
    var value: CFTypeRef?
    return AXUIElementCopyAttributeValue(element, name as CFString, &value) == .success ? value : nil
}
func frame(_ element: AXUIElement) -> CGRect? {
    guard let p = read(element, kAXPositionAttribute), let s = read(element, kAXSizeAttribute), CFGetTypeID(p) == AXValueGetTypeID(), CFGetTypeID(s) == AXValueGetTypeID() else { return nil }
    var point = CGPoint.zero, size = CGSize.zero
    AXValueGetValue(p as! AXValue, .cgPoint, &point); AXValueGetValue(s as! AXValue, .cgSize, &size)
    return CGRect(origin: point, size: size)
}
func owner(_ element: AXUIElement) -> pid_t { var pid: pid_t = 0; AXUIElementGetPid(element, &pid); return pid }
func centre(_ r: CGRect) -> CGPoint { CGPoint(x: r.midX, y: r.midY) }

@MainActor final class Stage {
    let app: NSRunningApplication, root: AXUIElement, window: AXUIElement

    init(_ name: String) throws {
        guard AXIsProcessTrusted() else { throw Problem("The app this runs in, such as the terminal, needs Accessibility: System Settings, Privacy & Security.") }
        let found = Int32(name).map { [NSRunningApplication(processIdentifier: $0)].compactMap(\.self) } ?? NSRunningApplication.runningApplications(withBundleIdentifier: name)
        guard let app = found.first else { throw Problem("\(name) isn’t running. Start the copy with the made-up data first.") }
        guard found.count == 1 else { throw Problem("\(name) runs more than once. Give a process ID: \(found.map { "\($0.processIdentifier)" }.joined(separator: ", "))") }
        self.app = app
        root = AXUIElementCreateApplication(app.processIdentifier)
        guard let main = read(root, kAXMainWindowAttribute) ?? (read(root, kAXWindowsAttribute) as? [AXUIElement])?.first else { throw Problem("\(name) has no window") }
        window = main as! AXUIElement
    }

    var bounds: CGRect { get throws { guard let f = frame(window) else { throw Problem("the window is gone") }; return f } }

    /// Everything in the window that has a name, and what is in an open menu. Without the menu bar.
    func things() throws -> [Thing] {
        let inside = try bounds
        var list: [Thing] = [], waiting = ((read(root, kAXChildrenAttribute) as? [AXUIElement]) ?? []).filter { !CFEqual($0, window) && (read($0, kAXRoleAttribute) as? String) != kAXMenuBarRole }
        waiting.insert(window, at: 0)
        var next = 0
        while next < waiting.count, next < 20_000 {
            let element = waiting[next]; next += 1
            waiting += (read(element, kAXChildrenAttribute) as? [AXUIElement]) ?? []
            let names = [kAXTitleAttribute, kAXDescriptionAttribute, kAXValueAttribute, kAXIdentifierAttribute].compactMap { read(element, $0) as? String }.filter { !$0.isEmpty }
            guard !CFEqual(element, window), !names.isEmpty, let f = frame(element), f.width > 0, f.height > 0, inside.contains(centre(f)) else { continue }
            list.append(Thing(element: element, role: read(element, kAXRoleAttribute) as? String ?? "", names: names, frame: f))
        }
        return list
    }

    /// The one thing with that name: as it is written, or else as a part of a longer one. Of several, the one that can be pressed.
    func find(_ name: String) throws -> Thing {
        let all = try things(), exact = all.filter { $0.names.contains(name) }
        let close = exact.isEmpty ? all.filter { $0.names.contains { $0.localizedCaseInsensitiveContains(name) } } : exact
        let press = close.filter { var a: CFArray?; AXUIElementCopyActionNames($0.element, &a); return (a as? [String])?.contains(kAXPressAction) == true }
        let best = press.isEmpty ? close : press
        guard let one = best.first else { throw Problem("nothing in the window is called “\(name)”. `list` says what there is") }
        guard best.allSatisfy({ one.frame.insetBy(dx: -4, dy: -4).contains(centre($0.frame)) }) else { throw Problem("\(best.count) things are called “\(name)”. Give a place instead") }
        return one
    }

    // MARK: The picture

    /// The app alone, on the piece of the display where its window is.
    func shot(pointer: Bool) async throws -> (SCContentFilter, SCStreamConfiguration) {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false), b = try bounds
        guard let display = content.displays.first(where: { $0.frame.contains(b) }) else { throw Problem("the window isn’t on one display as a whole") }
        // The display without the others. Naming only the app would put macOS’s sharing pill over the window’s buttons.
        let filter = SCContentFilter(display: display, excludingApplications: content.applications.filter { $0.processID != app.processIdentifier }, exceptingWindows: [])
        guard filter.pointPixelScale >= 2 else { throw Problem("this display isn’t Retina, so the text would be blurred. Move the window to one that is") }
        return (filter, Film.settings(b.size, part: b.offsetBy(dx: -display.frame.minX, dy: -display.frame.minY), pointer: pointer))
    }

    /// In front, in the size of the story, in the lower middle, where a menu at the bottom opens upwards and stays in the picture.
    func enter(_ size: CGSize?) throws {
        AXUIElementSetAttributeValue(root, kAXFrontmostAttribute as CFString, kCFBooleanTrue)
        AXUIElementPerformAction(window, kAXRaiseAction as CFString)
        if var size {
            guard let screen = NSScreen.screens.first(where: { $0.backingScaleFactor >= 2 }), let top = NSScreen.screens.first?.frame.maxY else { throw Problem("there is no Retina display") }
            let room = screen.visibleFrame
            var place = CGPoint(x: (room.midX - size.width / 2).rounded(), y: (top - room.minY - size.height - 24).rounded())
            // The place twice: an app may not grow beyond the edge it is at.
            AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, AXValueCreate(.cgPoint, &place)!)
            AXUIElementSetAttributeValue(window, kAXSizeAttribute as CFString, AXValueCreate(.cgSize, &size)!)
            AXUIElementSetAttributeValue(window, kAXPositionAttribute as CFString, AXValueCreate(.cgPoint, &place)!)
        }
        pause(until: now() + 0.8) // macOS moves the window to the front, and the app lays it out anew
        guard read(root, kAXFrontmostAttribute) as? Bool == true else { throw Problem("macOS didn’t let the app come to the front. Click it once, and try again") }
        if let size, try bounds.size != size { throw Problem("the window won’t be \(Int(size.width)) by \(Int(size.height)), it is \(Int(try bounds.width)) by \(Int(try bounds.height))") }
    }

    // MARK: The hand

    private(set) var hand = CGPoint.zero
    private var log: [(Double, String)] = []
    func now() -> Double { CACurrentMediaTime() }
    func pause(until time: Double) { let left = time - now(); if left > 0 { Thread.sleep(forTimeInterval: left) } }
    func note(_ what: String) { log.append((now(), what)) }

    /// Times as they are in the movie.
    func tell(since first: Double) { for (time, what) in log { print(String(format: "%.3f %@", time - first, what)) } }

    private func post(_ type: CGEventType, _ p: CGPoint) {
        let event = CGEvent(mouseEventSource: nil, mouseType: type, mouseCursorPosition: p, mouseButton: .left)
        if type != .mouseMoved { event?.setIntegerValueField(.mouseEventClickState, value: 1) }
        event?.post(tap: .cghidEventTap)
    }

    /// Whoever takes the mouse gets it: the take ends before the next click.
    func isStillOurs() throws {
        guard let at = CGEvent(source: nil)?.location, hypot(at.x - hand.x, at.y - hand.y) < 4 else { throw Problem("the pointer was moved by somebody else, so the take ended there") }
    }

    func put(_ p: CGPoint) { hand = p; post(.mouseMoved, p); Thread.sleep(forTimeInterval: 0.05) }

    /// Longer ways take longer, but not by as much (Fitts’s law).
    func length(to p: CGPoint) -> Double { min(0.88, max(0.46, 0.32 + 0.14 * log2(max(16, hypot(p.x - hand.x, p.y - hand.y)) / 14))) }

    func glide(to end: CGPoint, arriving time: Double) throws {
        let start = hand, far = hypot(end.x - start.x, end.y - start.y)
        guard far > 1 else { return }
        let takes = length(to: end)
        pause(until: time - takes)
        try isStillOurs()
        let began = now(), bend = min(38, far * 0.11), side = CGPoint(x: -(end.y - start.y) / far, y: (end.x - start.x) / far)
        note(String(format: "move %.0f %.0f", end.x - (try bounds.minX), end.y - (try bounds.minY)))
        var beat = 0
        while true {
            let t = min(1, (now() - began) / takes), blend = min(1, t / 0.35)
            let u = t * t * (3 - 2 * t) * (1 - blend) + (1 - pow(1 - t, 3.4)) * blend, b = 2 * u * (1 - u) * bend
            hand = CGPoint(x: start.x + (end.x - start.x) * u + side.x * b, y: start.y + (end.y - start.y) * u + side.y * b)
            post(.mouseMoved, hand)
            if t >= 1 { break }
            beat += 1; pause(until: began + Double(beat) / 120)
        }
    }

    func click() throws {
        try isStillOurs()
        var hit: AXUIElement?
        AXUIElementCopyElementAtPosition(AXUIElementCreateSystemWide(), Float(hand.x), Float(hand.y), &hit)
        // What a web page shows can belong to a helper, but its window is the app’s.
        let over = hit.map { [owner($0)] + [read($0, kAXWindowAttribute)].compactMap { $0.map { owner($0 as! AXUIElement) } } } ?? []
        guard over.contains(app.processIdentifier) else { throw Problem("something else lies over the app there, so nothing was clicked") }
        note(String(format: "click %.0f %.0f", hand.x - (try bounds.minX), hand.y - (try bounds.minY)))
        post(.leftMouseDown, hand); Thread.sleep(forTimeInterval: 0.07); post(.leftMouseUp, hand)
    }

    /// From where the hand is, with the button down all the way.
    func drag(to end: CGPoint, taking takes: Double) throws {
        try isStillOurs()
        let start = hand
        note(String(format: "drag %.0f %.0f", end.x - (try bounds.minX), end.y - (try bounds.minY)))
        post(.leftMouseDown, hand)
        defer { post(.leftMouseUp, hand) }
        Thread.sleep(forTimeInterval: 0.07)
        let began = now()
        var beat = 0
        while true {
            let t = min(1, (now() - began) / takes), u = t * t * (3 - 2 * t)
            hand = CGPoint(x: start.x + (end.x - start.x) * u, y: start.y + (end.y - start.y) * u)
            post(.leftMouseDragged, hand)
            if t >= 1 { break }
            beat += 1; pause(until: began + Double(beat) / 120)
        }
    }

    /// Like two fingers on a trackpad: a short push, then it rolls out.
    func scroll(_ far: Double) throws {
        try isStillOurs()
        note("scroll \(Int(far))")
        let began = now(), takes = 0.95, k = 4.6, norm = 1 - exp(-k)
        var sent = 0.0, beat = 0
        while true {
            let t = min(1, (now() - began) / takes), push = min(1, t / 0.08)
            let step = (t >= 1 ? far - sent : far * (1 - exp(-k * t)) / norm * push * push - sent).rounded(.towardZero)
            if step != 0 { CGEvent(scrollWheelEvent2Source: nil, units: .pixel, wheelCount: 1, wheel1: Int32(-step), wheel2: 0, wheel3: 0)?.post(tap: .cghidEventTap); sent += step }
            if t >= 1 { break }
            beat += 1; pause(until: began + Double(beat) / 120)
        }
    }
}

// MARK: The story

struct Story {
    enum Target { case place(Double, Double), name(String) }
    enum Act { case move(Target), click(Target), drag(Double, Double, Double), scroll(Double), end }
    var size: CGSize?, pointer = CGPoint(x: 40, y: 40), steps: [(at: Double, act: Act)] = []

    init(_ text: String) throws {
        for (number, raw) in text.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            let line = raw.prefix { $0 != "#" }.trimmingCharacters(in: .whitespaces)
            if line.isEmpty { continue }
            let w = line.split(separator: " ", omittingEmptySubsequences: true).map(String.init), n = w.map { Double($0) }
            let wrong = Problem("line \(number + 1) isn’t understood: \(line)")
            if w.count == 3, let a = n[1], let b = n[2], w[0] == "window" { size = CGSize(width: a, height: b); continue }
            if w.count == 3, let a = n[1], let b = n[2], w[0] == "pointer" { pointer = CGPoint(x: a, y: b); continue }
            guard w.count >= 2, let at = n[0], at >= 0, at > steps.last?.at ?? -1 else { throw wrong }
            let rest = line.split(separator: " ", maxSplits: 2, omittingEmptySubsequences: true).dropFirst(2).first.map(String.init) ?? ""
            let target: Target? = if w.count == 4, let x = n[2], let y = n[3] { .place(x, y) }
                else if rest.count > 2, rest.hasPrefix("\""), rest.hasSuffix("\"") { .name(String(rest.dropFirst().dropLast())) } else { nil }
            switch (w[1], target) {
            case ("move", let t?): steps.append((at, .move(t)))
            case ("click", let t?): steps.append((at, .click(t)))
            case ("drag", _): guard w.count == 5, let x = n[2], let y = n[3], let takes = n[4], takes > 0 else { throw wrong }; steps.append((at, .drag(x, y, takes)))
            case ("scroll", _): guard w.count == 3, let far = n[2] else { throw wrong }; steps.append((at, .scroll(far)))
            case ("end", _) where w.count == 2: steps.append((at, .end))
            default: throw wrong
            }
        }
        guard case .end? = steps.last?.act else { throw Problem("the last line has to be an end, such as: 8.0 end") }
    }

    var hasEndInside: Bool { steps.dropLast().contains { if case .end = $0.act { true } else { false } } }
}

extension Stage {
    func play(_ story: Story) throws {
        let zero = now()
        note("start")
        func place(_ target: Story.Target) throws -> CGPoint {
            switch target {
            case .place(let x, let y): let b = try bounds; return CGPoint(x: b.minX + x, y: b.minY + y)
            case .name(let name): return centre(try find(name).frame)
            }
        }
        /// A menu or a page that was just opened takes a moment until it says what is in it. Nothing tells when, so this
        /// looks again every 50 ms, until it would be time for the step.
        func place(_ target: Story.Target, before time: Double) throws -> CGPoint {
            while now() < time { if let p = try? place(target) { return p }; pause(until: now() + 0.05) }
            return try place(target)
        }
        for (at, act) in story.steps {
            switch act {
            case .move(let target):
                pause(until: zero + at - 1) // looked up as late as possible, since a list may still be moving
                try glide(to: place(target, before: zero + at - 0.5), arriving: zero + at)
            case .click(let target):
                pause(until: zero + at - 1.25)
                try glide(to: place(target, before: zero + at - 0.7), arriving: zero + at - 0.24)
                let again = try place(target)
                if hypot(again.x - hand.x, again.y - hand.y) > 4 { try glide(to: again, arriving: now()) }
                pause(until: zero + at)
                try click()
            case .drag(let x, let y, let takes): pause(until: zero + at); try drag(to: place(.place(x, y)), taking: takes)
            case .scroll(let far): pause(until: zero + at); try scroll(far)
            case .end: pause(until: zero + at)
            }
            let late = now() - zero - at
            if case .scroll = act { continue }
            if case .drag = act { continue }
            if late > 0.15 { note(String(format: "late by %.2f s, so leave more time before %.2f", late, at)) }
        }
        note("end")
    }
}

// MARK: Running it

@main struct Main {
    static func main() async {
        do { try await run() } catch let problem as Problem { print("✗ " + problem.text); exit(1) } catch { print("✗ \(error)"); exit(1) }
    }

    @MainActor static func run() async throws {
        let given = Array(CommandLine.arguments.dropFirst())
        guard given.count >= 2 else { print("usage: stage.sh <bundle or process ID> list | still out.png | story.txt raw.mov"); exit(2) }
        _ = NSApplication.shared // without it there is no connection to the window server
        if given[1] == "list" {
            let stage = try Stage(given[0]), b = try stage.bounds
            print("window \(Int(b.width)) \(Int(b.height))")
            for t in try stage.things() { print(String(format: "%5.0f %5.0f  %@  %@", t.frame.midX - b.minX, t.frame.midY - b.minY, t.role, t.names.joined(separator: " | ").replacingOccurrences(of: "\n", with: " "))) }
            return
        }
        guard given.count == 3 else { throw Problem("the file to write is missing") }
        guard !FileManager.default.fileExists(atPath: given[2]) else { throw Problem("\(given[2]) is already there") }
        let url = URL(fileURLWithPath: given[2])
        if given[1] == "still" {
            let (filter, settings) = try await Stage(given[0]).shot(pointer: false)
            let image = try await SCScreenshotManager.captureImage(contentFilter: filter, configuration: settings)
            guard let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]) else { throw Problem("no picture") }
            try png.write(to: url)
            return
        }
        let story = try Story(String(contentsOfFile: given[1], encoding: .utf8))
        guard !story.hasEndInside else { throw Problem("there is a step after the end") }
        let stage = try Stage(given[0])

        // What the person had in front, and where their pointer was, comes back whatever happens.
        let before = NSWorkspace.shared.frontmostApplication, place = CGEvent(source: nil)?.location
        func leave() {
            if let place, (try? stage.isStillOurs()) != nil { stage.put(place) }
            if let before { AXUIElementSetAttributeValue(AXUIElementCreateApplication(before.processIdentifier), kAXFrontmostAttribute as CFString, kCFBooleanTrue) }
            // An app without a window, such as the Finder, doesn’t always come back that way. Hiding the filmed one leaves the front to it.
            stage.pause(until: stage.now() + 0.3)
            if before != stage.app, read(stage.root, kAXFrontmostAttribute) as? Bool == true { AXUIElementSetAttributeValue(stage.root, kAXHiddenAttribute as CFString, kCFBooleanTrue) }
        }
        do {
            try stage.enter(story.size)
            let b = try stage.bounds
            stage.put(CGPoint(x: b.minX + story.pointer.x, y: b.minY + story.pointer.y))
            let (filter, settings) = try await stage.shot(pointer: true)
            let film = try Film(filter, settings, to: url)
            try await film.start()
            stage.pause(until: stage.now() + 0.5)
            let went = Result { try stage.play(story) }
            stage.pause(until: stage.now() + 0.3)
            print(try await film.stop())
            if let first = film.first { stage.tell(since: first) }
            try went.get()
        } catch { leave(); throw error }
        leave()
    }
}
