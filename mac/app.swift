// Crossfade for Mac: shows index.html in a window with the web engine built into macOS.
import AppKit
import MediaPlayer
import UniformTypeIdentifiers
import WebKit

let audioTypes: Set<String> = ["mp3", "m4a", "aac", "wav", "flac", "ogg", "opus", "aif", "aiff", "webm"]

func isAudio(_ url: URL) -> Bool { audioTypes.contains(url.pathExtension.lowercased()) }

func handle(_ url: URL) -> [String: Any] {
    let folder = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
    return ["kind": folder ? "directory" : "file", "name": url.lastPathComponent, "path": url.path]
}

// MARK: Serving the page and the music

/// crossfade://app/index.html comes from the app itself, crossfade://app/file?<path> is a track on the disk.
final class Files: NSObject, WKURLSchemeHandler {
    private var live = Set<ObjectIdentifier>()

    func webView(_ webView: WKWebView, start task: WKURLSchemeTask) {
        let id = ObjectIdentifier(task), url = task.request.url!
        live.insert(id)
        var file: URL?, type = "application/octet-stream"
        switch url.path {
        case "/", "/index.html": file = Bundle.main.url(forResource: "index", withExtension: "html"); type = "text/html; charset=utf-8"
        case "/lame.min.js": file = Bundle.main.url(forResource: "lame.min", withExtension: "js"); type = "text/javascript; charset=utf-8"
        case "/file":
            // only music can be read this way, nothing else on the disk
            if let path = url.query(percentEncoded: false), isAudio(URL(fileURLWithPath: path)) { file = URL(fileURLWithPath: path) }
        default: break
        }
        DispatchQueue.global(qos: .userInitiated).async {
            let data = file.flatMap { try? Data(contentsOf: $0, options: .mappedIfSafe) }
            DispatchQueue.main.async {
                guard self.live.remove(id) != nil else { return }
                let head = ["Content-Type": type, "Content-Length": String(data?.count ?? 0), "Cache-Control": "no-store"]
                task.didReceive(HTTPURLResponse(url: url, statusCode: data == nil ? 404 : 200, httpVersion: "HTTP/1.1", headerFields: head)!)
                if let data { task.didReceive(data) }
                task.didFinish()
            }
        }
    }

    func webView(_ webView: WKWebView, stop task: WKURLSchemeTask) { live.remove(ObjectIdentifier(task)) }
}

// MARK: The web view, which remembers what was dropped on it

final class PlayerView: WKWebView {
    var dropped: [URL] = []

    override func performDragOperation(_ sender: NSDraggingInfo) -> Bool {
        dropped = sender.draggingPasteboard.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL] ?? []
        return super.performDragOperation(sender)
    }
}

// MARK: The app

final class App: NSObject, NSApplicationDelegate, WKScriptMessageHandlerWithReply, WKUIDelegate, WKNavigationDelegate, WKDownloadDelegate {
    var window: NSWindow!
    var web: PlayerView!
    private var exportFolders = Set<String>()
    private var writers: [Int: FileHandle] = [:]
    private var nextWriter = 1
    private var playing: NSObjectProtocol?
    private let writing = DispatchQueue(label: "export")

    func applicationDidFinishLaunching(_ note: Notification) {
        NSApp.mainMenu = menu()
        let config = WKWebViewConfiguration()
        config.setURLSchemeHandler(Files(), forURLScheme: "crossfade")
        config.mediaTypesRequiringUserActionForPlayback = []
        if #available(macOS 14.0, *) { config.preferences.inactiveSchedulingPolicy = .none }
        let bridge = try! String(contentsOf: Bundle.main.url(forResource: "bridge", withExtension: "js")!, encoding: .utf8)
        config.userContentController.addUserScript(WKUserScript(source: bridge, injectionTime: .atDocumentStart, forMainFrameOnly: true))
        config.userContentController.addScriptMessageHandler(self, contentWorld: .page, name: "mac")

        web = PlayerView(frame: .zero, configuration: config)
        web.uiDelegate = self
        web.navigationDelegate = self
        web.underPageBackgroundColor = background

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1200, height: 860),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable], backing: .buffered, defer: false)
        window.title = "Crossfade"
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.titlebarAppearsTransparent = true
        window.backgroundColor = background
        window.minSize = NSSize(width: 480, height: 400)
        window.contentView = web
        window.center()
        window.setFrameAutosaveName("main")
        window.makeKeyAndOrderFront(nil)
        window.makeFirstResponder(web)
        NSApp.activate(ignoringOtherApps: true)
        web.load(URLRequest(url: URL(string: "crossfade://app/index.html")!))
        mediaKeys()
    }

    private let background = NSColor(srgbRed: 0x0f / 255, green: 0x11 / 255, blue: 0x13 / 255, alpha: 1)

    func applicationShouldTerminateAfterLastWindowClosed(_ app: NSApplication) -> Bool { true }

    // MARK: Requests from bridge.js

    func userContentController(_ controller: WKUserContentController, didReceive message: WKScriptMessage,
                               replyHandler reply: @escaping (Any?, String?) -> Void) {
        guard message.frameInfo.isMainFrame, message.frameInfo.securityOrigin.protocol == "crossfade",
              let m = message.body as? [String: Any], let what = m["do"] as? String else { return reply(nil, "Not allowed") }
        let url = (m["path"] as? String).map { URL(fileURLWithPath: $0) }
        switch what {
        case "size":
            DispatchQueue.global(qos: .userInitiated).async {
                let v = url.flatMap { try? $0.resourceValues(forKeys: [.fileSizeKey, .isRegularFileKey, .isReadableKey]) }
                let size = v?.isRegularFile == true && v?.isReadable == true ? v?.fileSize : nil
                DispatchQueue.main.async { reply(size.map { $0 as Any } ?? NSNull(), nil) }
            }
        case "list":
            DispatchQueue.global(qos: .userInitiated).async {
                let all = url.flatMap { try? FileManager.default.contentsOfDirectory(at: $0, includingPropertiesForKeys: [.isDirectoryKey], options: [.skipsHiddenFiles, .skipsPackageDescendants]) } ?? []
                let list = all.map(handle)
                DispatchQueue.main.async { reply(list, nil) }
            }
        case "pickFiles":
            open(files: true) { reply($0.map(handle), nil) }
        case "pickFolder":
            let write = m["write"] as? Bool == true
            open(files: false, prompt: write ? "Save here" : "Choose") { urls in
                guard let folder = urls.first else { return reply(NSNull(), nil) }
                if write { self.exportFolders.insert(folder.path) }
                reply(handle(folder), nil)
            }
        case "dropped":
            reply(web.dropped.map(handle), nil)
        case "create":
            // exports go only into a folder chosen for them
            guard let url, exportFolders.contains(url.deletingLastPathComponent().path), ["mp3", "txt"].contains(url.pathExtension),
                  FileManager.default.createFile(atPath: url.path, contents: nil), let file = try? FileHandle(forWritingTo: url)
            else { return reply(nil, "The file cannot be created") }
            writers[nextWriter] = file
            reply(nextWriter, nil)
            nextWriter += 1
        case "write":
            guard let file = writers[m["id"] as? Int ?? 0], let text = m["data"] as? String else { return reply(nil, "The file is not open") }
            writing.async {
                do {
                    try file.write(contentsOf: Data(base64Encoded: text) ?? Data())
                    DispatchQueue.main.async { reply(NSNull(), nil) }
                } catch { DispatchQueue.main.async { reply(nil, error.localizedDescription) } }
            }
        case "close":
            let file = writers.removeValue(forKey: m["id"] as? Int ?? 0)
            writing.async { try? file?.close(); DispatchQueue.main.async { reply(NSNull(), nil) } }
        case "nowPlaying":
            nowPlaying(title: m["title"] as? String ?? "", artist: m["artist"] as? String ?? "", on: m["playing"] as? Bool == true)
            reply(NSNull(), nil)
        default:
            reply(nil, "Unknown request")
        }
    }

    private func open(files: Bool, prompt: String? = nil, done: @escaping ([URL]) -> Void) {
        let panel = NSOpenPanel()
        panel.canChooseFiles = files
        panel.canChooseDirectories = !files
        panel.canCreateDirectories = !files
        panel.allowsMultipleSelection = files
        if files { panel.allowedContentTypes = audioTypes.compactMap { UTType(filenameExtension: $0) } }
        if let prompt { panel.prompt = prompt }
        panel.beginSheetModal(for: window) { done($0 == .OK ? panel.urls : []) }
    }

    // MARK: Media keys and Now Playing

    private func mediaKeys() {
        let c = MPRemoteCommandCenter.shared()
        let keys: [(MPRemoteCommand, String)] = [(c.playCommand, "play"), (c.pauseCommand, "pause"), (c.nextTrackCommand, "nexttrack"), (c.previousTrackCommand, "previoustrack")]
        for (command, name) in keys {
            command.addTarget { [weak self] _ in self?.web.evaluateJavaScript("macAction('\(name)')"); return .success }
        }
        c.togglePlayPauseCommand.addTarget { [weak self] _ in
            self?.web.evaluateJavaScript("macAction(navigator.mediaSession.playbackState === 'playing' ? 'pause' : 'play')"); return .success
        }
    }

    private func nowPlaying(title: String, artist: String, on: Bool) {
        let center = MPNowPlayingInfoCenter.default()
        center.nowPlayingInfo = title.isEmpty ? nil : [MPMediaItemPropertyTitle: title, MPMediaItemPropertyArtist: artist, MPNowPlayingInfoPropertyPlaybackRate: on ? 1.0 : 0.0]
        center.playbackState = on ? .playing : .paused
        // no naps and no sleep while music plays; the display may still turn off
        if on, playing == nil {
            playing = ProcessInfo.processInfo.beginActivity(options: [.userInitiated, .idleSystemSleepDisabled], reason: "Playing music")
        } else if !on, let p = playing { ProcessInfo.processInfo.endActivity(p); playing = nil }
    }

    // MARK: Dialogs, links and downloads

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler done: @escaping (Bool) -> Void) {
        let alert = NSAlert()
        alert.messageText = message
        alert.addButton(withTitle: "OK")
        alert.addButton(withTitle: "Cancel")
        alert.beginSheetModal(for: window) { done($0 == .alertFirstButtonReturn) }
    }

    func webView(_ webView: WKWebView, createWebViewWith config: WKWebViewConfiguration, for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url, url.scheme == "https" { NSWorkspace.shared.open(url) }
        return nil
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction, decisionHandler decide: @escaping (WKNavigationActionPolicy) -> Void) {
        if action.shouldPerformDownload { return decide(.download) }
        decide(action.request.url?.scheme == "crossfade" ? .allow : .cancel)
    }

    func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) { download.delegate = self }

    func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename name: String, completionHandler done: @escaping (URL?) -> Void) {
        let panel = NSSavePanel()
        panel.nameFieldStringValue = name
        panel.beginSheetModal(for: window) { answer in
            guard answer == .OK, let url = panel.url else { return done(nil) }
            try? FileManager.default.removeItem(at: url)   // the panel has already asked about replacing it
            done(url)
        }
    }

    func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
        if (error as NSError).code == NSURLErrorCancelled { return }
        NSAlert(error: error).beginSheetModal(for: window)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) { webView.reload() }

    // MARK: Menu

    private func menu() -> NSMenu {
        let bar = NSMenu()
        func add(_ title: String, _ items: [(String, Selector, String)?]) -> NSMenu {
            let sub = NSMenu(title: title)
            for item in items { sub.addItem(item.map { NSMenuItem(title: $0.0, action: $0.1, keyEquivalent: $0.2) } ?? .separator()) }
            let top = NSMenuItem(); top.submenu = sub; bar.addItem(top)
            return sub
        }
        _ = add("Crossfade", [
            ("About Crossfade", #selector(NSApplication.orderFrontStandardAboutPanel(_:)), ""), nil,
            ("Hide Crossfade", #selector(NSApplication.hide(_:)), "h"),
            ("Show All", #selector(NSApplication.unhideAllApplications(_:)), ""), nil,
            ("Quit Crossfade", #selector(NSApplication.terminate(_:)), "q")])
        _ = add("Edit", [
            ("Undo", Selector(("undo:")), "z"), ("Redo", Selector(("redo:")), "Z"), nil,
            ("Cut", #selector(NSText.cut(_:)), "x"), ("Copy", #selector(NSText.copy(_:)), "c"),
            ("Paste", #selector(NSText.paste(_:)), "v"), ("Select All", #selector(NSText.selectAll(_:)), "a")])
        NSApp.windowsMenu = add("Window", [
            ("Minimize", #selector(NSWindow.performMiniaturize(_:)), "m"), ("Zoom", #selector(NSWindow.performZoom(_:)), ""),
            ("Close", #selector(NSWindow.performClose(_:)), "w")])
        return bar
    }
}

let app = NSApplication.shared
let delegate = App()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
