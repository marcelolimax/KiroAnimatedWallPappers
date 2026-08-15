// KiroWallpaper — a live desktop wallpaper that hosts the animated AWS
// architecture scene (index.html) in a WKWebView pinned behind the desktop icons.
//
// Technique: one borderless NSWindow per screen at the `.desktopWindow` level
// (below the icon layer), present on every Space, ignoring mouse events, so it
// behaves as a live wallpaper. Same approach used by Plash / ScreenPlay and by
// the Kirinho desktop pet.

import Cocoa
import WebKit

final class WallpaperController {
    private var windows: [NSWindow] = []
    private var webViews: [WKWebView] = []

    /// Off-white "paper" background, shown before the page paints (avoids white flash).
    private let paper = NSColor(calibratedRed: 0.957, green: 0.945, blue: 0.914, alpha: 1)

    func rebuild() {
        windows.forEach { $0.orderOut(nil) }
        windows.removeAll()
        webViews.removeAll()

        // Sit BEHIND the desktop icons (icons live at .desktopIconWindow).
        let desktopLevel = Int(CGWindowLevelForKey(.desktopWindow))

        guard let indexURL = Self.indexURL() else {
            NSLog("KiroWallpaper: index.html not found in bundle Resources/web/")
            return
        }
        let readRoot = indexURL.deletingLastPathComponent()

        for screen in NSScreen.screens {
            let win = NSWindow(contentRect: screen.frame,
                               styleMask: .borderless,
                               backing: .buffered,
                               defer: false)
            win.level = NSWindow.Level(rawValue: desktopLevel)
            win.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
            win.isOpaque = true
            win.backgroundColor = paper
            win.ignoresMouseEvents = true
            win.hasShadow = false
            win.isReleasedWhenClosed = false
            win.setFrame(screen.frame, display: true)

            let conf = WKWebViewConfiguration()
            conf.suppressesIncrementalRendering = false
            let wv = WKWebView(frame: NSRect(origin: .zero, size: screen.frame.size),
                               configuration: conf)
            wv.autoresizingMask = [.width, .height]
            // Let the page's own (opaque) background show through instead of white.
            wv.setValue(false, forKey: "drawsBackground")
            wv.loadFileURL(indexURL, allowingReadAccessTo: readRoot)

            win.contentView = wv
            win.orderFront(nil)

            windows.append(win)
            webViews.append(wv)
        }
    }

    func reload() { webViews.forEach { $0.reload() } }

    /// Bundled web content lives at Contents/Resources/web/index.html
    static func indexURL() -> URL? {
        guard let res = Bundle.main.resourceURL else { return nil }
        let u = res.appendingPathComponent("web/index.html")
        return FileManager.default.fileExists(atPath: u.path) ? u : nil
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let controller = WallpaperController()
    private var statusItem: NSStatusItem!

    func applicationDidFinishLaunching(_ note: Notification) {
        controller.rebuild()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil)
        setupStatusItem()
    }

    @objc private func screensChanged() { controller.rebuild() }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "👻"
        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Recarregar cena", action: #selector(reload), keyEquivalent: "r"))
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Sair", action: #selector(quit), keyEquivalent: "q"))
        statusItem.menu = menu
    }

    @objc private func reload() { controller.reload() }
    @objc private func quit() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory) // agent app: no Dock icon, menu-bar only
let delegate = AppDelegate()
app.delegate = delegate
app.run()
