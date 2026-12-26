// Opens the bundled index.html in Chrome, Edge or Brave as a window of its own.
// Crossfade has its own browser profile, so the library stays apart from normal browsing.
import AppKit

let browsers = ["com.google.Chrome", "com.microsoft.edgemac", "com.brave.Browser"]
let files = FileManager.default

func fail(_ title: String, _ text: String) -> Never {
    NSApplication.shared.setActivationPolicy(.regular)
    NSApp.activate(ignoringOtherApps: true)
    let alert = NSAlert()
    alert.messageText = title
    alert.informativeText = text
    alert.runModal()
    exit(1)
}

guard let page = Bundle.main.url(forResource: "index", withExtension: "html") else {
    fail("Crossfade is damaged", "index.html is missing from the app. Install it again.")
}
let support = files.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
let profile = support.appendingPathComponent("Crossfade", isDirectory: true)

// The browser keeps a "SingletonLock" link named <host>-<pid> while the profile is in use.
func runningBrowser() -> NSRunningApplication? {
    let lock = profile.appendingPathComponent("SingletonLock").path
    guard let target = try? files.destinationOfSymbolicLink(atPath: lock),
          let pid = target.split(separator: "-").last.flatMap({ pid_t($0) }),
          let app = NSRunningApplication(processIdentifier: pid),
          let id = app.bundleIdentifier, browsers.contains(id) else { return nil }
    return app
}

func hasWindow(_ pid: pid_t) -> Bool {
    let list = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as? [[String: Any]] ?? []
    return list.contains { w in
        guard (w[kCGWindowOwnerPID as String] as? pid_t) == pid,
              (w[kCGWindowLayer as String] as? Int) == 0,
              (w[kCGWindowAlpha as String] as? Double ?? 0) > 0,
              let b = w[kCGWindowBounds as String] as? [String: Double] else { return false }
        return (b["Width"] ?? 0) > 200 && (b["Height"] ?? 0) > 200
    }
}

// A second window would play over the first one, so bring the open one to the front.
let running = runningBrowser()
if let app = running, hasWindow(app.processIdentifier) {
    app.unhide()
    app.activate(options: [.activateAllWindows])
    exit(0)
}

let workspace = NSWorkspace.shared
guard let browser = running?.bundleURL
    ?? browsers.lazy.compactMap({ workspace.urlForApplication(withBundleIdentifier: $0) }).first else {
    fail("Crossfade needs a browser", "Install Google Chrome, Microsoft Edge or Brave and open Crossfade again.")
}
try? files.createDirectory(at: profile, withIntermediateDirectories: true)

let config = NSWorkspace.OpenConfiguration()
config.createsNewApplicationInstance = true
config.arguments = [
    "--user-data-dir=\(profile.path)",
    "--app=\(page.absoluteString)",
    "--enable-features=FileSystemAccessAPI", // off by default in Brave
    "--no-first-run",
    "--no-default-browser-check",
]
workspace.openApplication(at: browser, configuration: config) { _, error in
    DispatchQueue.main.async {
        if let error { fail("The browser did not open", error.localizedDescription) }
        exit(0)
    }
}
RunLoop.main.run()
