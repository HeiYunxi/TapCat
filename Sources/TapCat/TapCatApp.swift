import AppKit
import Combine
import SwiftUI

@main
struct TapCatLauncher {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory) // Menu bar app, no Dock icon
        app.run()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem?
    private let popover = NSPopover()
    private let store = PetStore()
    private let inputMonitor = InputMonitor()
    private var overlayController: CatOverlayWindowController?
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusBar()
        setupOverlayWindow()
        setupInputMonitor()
        observeStoreUpdates()
    }

    func applicationWillTerminate(_ notification: Notification) {
        store.saveNow()
        inputMonitor.stop()
    }

    private func setupStatusBar() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = item.button {
            button.image = makeMenuBarCatIcon()
            button.imagePosition = .imageLeading
            button.title = " \(store.todayKeystrokes)"
            button.font = NSFont.monospacedDigitSystemFont(ofSize: 11.5, weight: .medium)
            button.target = self
            button.action = #selector(togglePopover(_:))
        }
        self.statusItem = item

        popover.behavior = .transient
        popover.animates = true
        popover.contentViewController = NSHostingController(
            rootView: MenuPopoverView(
                store: store,
                onRequestPermission: { [weak self] in
                    self?.inputMonitor.requestPermissionAndOpenSettings()
                },
                onRestartApp: { [weak self] in
                    self?.restartApp()
                },
                onQuitApp: {
                    NSApp.terminate(nil)
                }
            )
        )
    }

    private func setupOverlayWindow() {
        let controller = CatOverlayWindowController(
            store: store,
            onRequestPermission: { [weak self] in
                self?.inputMonitor.requestPermissionAndOpenSettings()
            },
            onOpenPopover: { [weak self] in
                self?.openPopoverFromOverlay()
            },
            onRestartApp: { [weak self] in
                self?.restartApp()
            },
            onQuitApp: {
                NSApp.terminate(nil)
            }
        )
        self.overlayController = controller

        store.onWindowConfigChanged = { [weak self] in
            self?.overlayController?.applyCurrentSettings()
        }
    }

    private func setupInputMonitor() {
        inputMonitor.onKeyDown = { [weak self] hit in
            Task { @MainActor [weak self] in
                self?.store.registerKeyDown(hit: hit)
            }
        }
        inputMonitor.onMouseMove = { [weak self] normalized in
            Task { @MainActor [weak self] in
                self?.store.registerMouseMove(normalized: normalized)
            }
        }
        inputMonitor.onMouseClick = { [weak self] isLeft, isDown in
            Task { @MainActor [weak self] in
                self?.store.registerMouseClick(isLeft: isLeft, isDown: isDown)
            }
        }
        inputMonitor.onOptionFlagChanged = { [weak self] isHeld in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if self.store.isOptionHeld != isHeld {
                    self.store.isOptionHeld = isHeld
                    self.overlayController?.updateMousePassthrough()
                }
            }
        }
        inputMonitor.onPermissionStatusChanged = { [weak self] granted in
            Task { @MainActor [weak self] in
                guard let self else { return }
                if self.store.hasInputPermission != granted {
                    self.store.hasInputPermission = granted
                    self.overlayController?.updateMousePassthrough()
                }
            }
        }

        inputMonitor.start()
    }

    private func observeStoreUpdates() {
        store.$state
            .map { state -> String in
                let today = DateKeyFormatter.string()
                let count = state.dailyHistory[today]?.keystrokes ?? 0
                return count > 0 ? " \(count.formatted())" : ""
            }
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] title in
                self?.statusItem?.button?.title = title
            }
            .store(in: &cancellables)
    }

    @objc private func togglePopover(_ sender: AnyObject?) {
        guard let button = statusItem?.button else { return }
        if popover.isShown {
            popover.performClose(sender)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    private func openPopoverFromOverlay() {
        guard let button = statusItem?.button else { return }
        if !popover.isShown {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    private func restartApp() {
        store.saveNow()
        let bundlePath = Bundle.main.bundlePath
        if bundlePath.hasSuffix(".app") {
            let task = Process()
            task.executableURL = URL(fileURLWithPath: "/usr/bin/open")
            task.arguments = ["-n", bundlePath]
            try? task.run()
        }
        NSApp.terminate(nil)
    }

    /// Crisp vector cat head silhouette for macOS menu bar (template image adapts to Light/Dark mode).
    private func makeMenuBarCatIcon() -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size, flipped: false) { _ in
            NSColor.labelColor.setFill()

            let path = NSBezierPath()
            // Cat head with two pointy ears
            path.move(to: NSPoint(x: 3.0, y: 8.5))
            path.line(to: NSPoint(x: 2.5, y: 15.2)) // Left ear tip
            path.line(to: NSPoint(x: 6.6, y: 12.6))
            path.curve(
                to: NSPoint(x: 11.4, y: 12.6),
                controlPoint1: NSPoint(x: 8.0, y: 13.1),
                controlPoint2: NSPoint(x: 10.0, y: 13.1)
            )
            path.line(to: NSPoint(x: 15.5, y: 15.2)) // Right ear tip
            path.line(to: NSPoint(x: 15.0, y: 8.5))
            path.curve(
                to: NSPoint(x: 9.0, y: 2.4),
                controlPoint1: NSPoint(x: 15.2, y: 4.5),
                controlPoint2: NSPoint(x: 12.4, y: 2.4)
            )
            path.curve(
                to: NSPoint(x: 3.0, y: 8.5),
                controlPoint1: NSPoint(x: 5.6, y: 2.4),
                controlPoint2: NSPoint(x: 2.8, y: 4.5)
            )
            path.close()
            path.fill()

            // Cut out two cute eyes
            NSGraphicsContext.current?.compositingOperation = .clear
            NSBezierPath(ovalIn: NSRect(x: 5.5, y: 7.4, width: 2.1, height: 2.4)).fill()
            NSBezierPath(ovalIn: NSRect(x: 10.4, y: 7.4, width: 2.1, height: 2.4)).fill()
            return true
        }
        image.isTemplate = true
        return image
    }
}
