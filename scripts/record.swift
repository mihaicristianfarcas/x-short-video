import AppKit
import ScreenCaptureKit
// ./record <window number> <seconds> raw.mov
// One window, wherever it is, also behind others, and without the pointer. take.sh builds and runs it.
@main struct Record {
    static func main() async throws {
        let given = CommandLine.arguments
        guard given.count == 4, let id = CGWindowID(given[1]), let seconds = Double(given[2]) else { print("usage: record <window number> <seconds> raw.mov"); exit(2) }
        guard !FileManager.default.fileExists(atPath: given[3]) else { print("\(given[3]) is already there"); exit(1) }
        _ = NSApplication.shared // without it there is no connection to the window server, and the capture crashes
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        guard let window = content.windows.first(where: { $0.windowID == id }) else { print("no window \(id)"); exit(1) }
        let film = try Film(SCContentFilter(desktopIndependentWindow: window), Film.settings(window.frame.size, pointer: false), to: URL(fileURLWithPath: given[3]))
        try await film.start()
        try await Task.sleep(for: .seconds(seconds))
        print(try await film.stop())
    }
}
