import AppKit
import ApplicationServices
import Foundation

final class InputMonitor {
    var onKeyDown: ((KeyVisualHit) -> Void)?
    var onMouseMove: ((CGPoint) -> Void)?
    var onMouseClick: ((Bool, Bool) -> Void)? // (isLeft, isDown)
    var onOptionFlagChanged: ((Bool) -> Void)?
    var onPermissionStatusChanged: ((Bool) -> Void)?

    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var localKeyMonitor: Any?
    private var localFlagsMonitor: Any?
    private var globalFlagsMonitor: Any?
    private var permissionCheckTimer: Timer?
    private var lastMouseEmitTime: CFAbsoluteTime = 0
    private var fallbackToggle = false

    func start() {
        installLocalMonitors()
        refreshPermissionAndTap()

        permissionCheckTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            self?.refreshPermissionAndTap()
        }
    }

    func stop() {
        permissionCheckTimer?.invalidate()
        permissionCheckTimer = nil

        if let tap = eventTap {
            CGEvent.tapEnable(tap: tap, enable: false)
        }
        if let source = runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        eventTap = nil
        runLoopSource = nil

        if let m = localKeyMonitor { NSEvent.removeMonitor(m) }
        if let m = localFlagsMonitor { NSEvent.removeMonitor(m) }
        if let m = globalFlagsMonitor { NSEvent.removeMonitor(m) }
        localKeyMonitor = nil
        localFlagsMonitor = nil
        globalFlagsMonitor = nil
    }

    deinit {
        stop()
    }

    func checkPermission() -> Bool {
        CGPreflightListenEventAccess()
    }

    func requestPermissionAndOpenSettings() {
        _ = CGRequestListenEventAccess()
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent") {
            NSWorkspace.shared.open(url)
        }
    }

    private func refreshPermissionAndTap() {
        let granted = checkPermission()
        DispatchQueue.main.async { [weak self] in
            self?.onPermissionStatusChanged?(granted)
        }

        if granted && eventTap == nil {
            installEventTap()
        }
    }

    private func installLocalMonitors() {
        // Fallback local monitor so typing works inside TapCat even before Input Monitoring is granted
        localKeyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return event }
            if self.eventTap == nil {
                let hit = self.mapKeyCodeToZone(CGKeyCode(event.keyCode))
                DispatchQueue.main.async {
                    self.onKeyDown?(hit)
                }
            }
            return event
        }

        localFlagsMonitor = NSEvent.addLocalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            let isOption = event.modifierFlags.contains(.option)
            DispatchQueue.main.async {
                self?.onOptionFlagChanged?(isOption)
            }
            return event
        }

        globalFlagsMonitor = NSEvent.addGlobalMonitorForEvents(matching: .flagsChanged) { [weak self] event in
            let isOption = event.modifierFlags.contains(.option)
            DispatchQueue.main.async {
                self?.onOptionFlagChanged?(isOption)
            }
        }
    }

    private func installEventTap() {
        let eventMask: CGEventMask =
            (1 << CGEventType.keyDown.rawValue) |
            (1 << CGEventType.flagsChanged.rawValue) |
            (1 << CGEventType.mouseMoved.rawValue) |
            (1 << CGEventType.leftMouseDown.rawValue) |
            (1 << CGEventType.leftMouseUp.rawValue) |
            (1 << CGEventType.rightMouseDown.rawValue) |
            (1 << CGEventType.rightMouseUp.rawValue) |
            (1 << CGEventType.leftMouseDragged.rawValue) |
            (1 << CGEventType.rightMouseDragged.rawValue)

        let callback: CGEventTapCallBack = { _, type, event, userInfo in
            guard let userInfo else { return Unmanaged.passUnretained(event) }
            let monitor = Unmanaged<InputMonitor>.fromOpaque(userInfo).takeUnretainedValue()
            monitor.handleCGEvent(type: type, event: event)
            return Unmanaged.passUnretained(event)
        }

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: eventMask,
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            return
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)

        self.eventTap = tap
        self.runLoopSource = source
    }

    private func handleCGEvent(type: CGEventType, event: CGEvent) {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }

        case .keyDown:
            // Privacy-safe: only map hardware keyCode to a visual keyboard zone, never read or store characters.
            let keyCode = CGKeyCode(event.getIntegerValueField(.keyboardEventKeycode))
            let hit = mapKeyCodeToZone(keyCode)
            DispatchQueue.main.async { [weak self] in
                self?.onKeyDown?(hit)
            }

        case .flagsChanged:
            let isOption = event.flags.contains(.maskAlternate)
            DispatchQueue.main.async { [weak self] in
                self?.onOptionFlagChanged?(isOption)
            }

        case .mouseMoved, .leftMouseDragged, .rightMouseDragged:
            let now = CFAbsoluteTimeGetCurrent()
            if now - lastMouseEmitTime < 0.025 { return } // ~40 Hz smooth cap
            lastMouseEmitTime = now
            let loc = event.location
            let normalized = normalizeScreenPoint(loc)
            DispatchQueue.main.async { [weak self] in
                self?.onMouseMove?(normalized)
            }

        case .leftMouseDown:
            DispatchQueue.main.async { [weak self] in
                self?.onMouseClick?(true, true)
            }

        case .leftMouseUp:
            DispatchQueue.main.async { [weak self] in
                self?.onMouseClick?(true, false)
            }

        case .rightMouseDown:
            DispatchQueue.main.async { [weak self] in
                self?.onMouseClick?(false, true)
            }

        case .rightMouseUp:
            DispatchQueue.main.async { [weak self] in
                self?.onMouseClick?(false, false)
            }

        default:
            break
        }
    }

    private func normalizeScreenPoint(_ point: CGPoint) -> CGPoint {
        let bounds = CGDisplayBounds(CGMainDisplayID())
        guard bounds.width > 0, bounds.height > 0 else {
            return CGPoint(x: 0.5, y: 0.5)
        }
        let nx = (point.x - bounds.minX) / bounds.width
        let ny = (point.y - bounds.minY) / bounds.height
        return CGPoint(x: max(0, min(1, nx)), y: max(0, min(1, ny)))
    }

    /// Maps physical macOS keycodes to a 4x12 visual keyboard grid (+ row 4 spacebar).
    /// Never converts or logs characters.
    private func mapKeyCodeToZone(_ code: CGKeyCode) -> KeyVisualHit {
        switch code {
        // Row 0: Number row
        case 50: return KeyVisualHit(side: .left, row: 0, col: 0)
        case 18: return KeyVisualHit(side: .left, row: 0, col: 1)
        case 19: return KeyVisualHit(side: .left, row: 0, col: 2)
        case 20: return KeyVisualHit(side: .left, row: 0, col: 3)
        case 21: return KeyVisualHit(side: .left, row: 0, col: 4)
        case 23: return KeyVisualHit(side: .left, row: 0, col: 5)
        case 22: return KeyVisualHit(side: .right, row: 0, col: 6)
        case 26: return KeyVisualHit(side: .right, row: 0, col: 7)
        case 28: return KeyVisualHit(side: .right, row: 0, col: 8)
        case 25: return KeyVisualHit(side: .right, row: 0, col: 9)
        case 29: return KeyVisualHit(side: .right, row: 0, col: 10)
        case 27, 24, 51: return KeyVisualHit(side: .right, row: 0, col: 11)

        // Row 1: Top letter row
        case 48: return KeyVisualHit(side: .left, row: 1, col: 0)
        case 12: return KeyVisualHit(side: .left, row: 1, col: 1)
        case 13: return KeyVisualHit(side: .left, row: 1, col: 2)
        case 14: return KeyVisualHit(side: .left, row: 1, col: 3)
        case 15: return KeyVisualHit(side: .left, row: 1, col: 4)
        case 17: return KeyVisualHit(side: .left, row: 1, col: 5)
        case 16: return KeyVisualHit(side: .right, row: 1, col: 6)
        case 32: return KeyVisualHit(side: .right, row: 1, col: 7)
        case 34: return KeyVisualHit(side: .right, row: 1, col: 8)
        case 31: return KeyVisualHit(side: .right, row: 1, col: 9)
        case 35: return KeyVisualHit(side: .right, row: 1, col: 10)
        case 33, 30, 42: return KeyVisualHit(side: .right, row: 1, col: 11)

        // Row 2: Home row
        case 57, 53: return KeyVisualHit(side: .left, row: 2, col: 0)
        case 0: return KeyVisualHit(side: .left, row: 2, col: 1)
        case 1: return KeyVisualHit(side: .left, row: 2, col: 2)
        case 2: return KeyVisualHit(side: .left, row: 2, col: 3)
        case 3: return KeyVisualHit(side: .left, row: 2, col: 4)
        case 5: return KeyVisualHit(side: .left, row: 2, col: 5)
        case 4: return KeyVisualHit(side: .right, row: 2, col: 6)
        case 38: return KeyVisualHit(side: .right, row: 2, col: 7)
        case 40: return KeyVisualHit(side: .right, row: 2, col: 8)
        case 37: return KeyVisualHit(side: .right, row: 2, col: 9)
        case 41, 39: return KeyVisualHit(side: .right, row: 2, col: 10)
        case 36, 76: return KeyVisualHit(side: .right, row: 2, col: 11)

        // Row 3: Bottom row
        case 56: return KeyVisualHit(side: .left, row: 3, col: 0)
        case 6: return KeyVisualHit(side: .left, row: 3, col: 1)
        case 7: return KeyVisualHit(side: .left, row: 3, col: 2)
        case 8: return KeyVisualHit(side: .left, row: 3, col: 3)
        case 9: return KeyVisualHit(side: .left, row: 3, col: 4)
        case 11: return KeyVisualHit(side: .left, row: 3, col: 5)
        case 45: return KeyVisualHit(side: .right, row: 3, col: 6)
        case 46: return KeyVisualHit(side: .right, row: 3, col: 7)
        case 43: return KeyVisualHit(side: .right, row: 3, col: 8)
        case 47: return KeyVisualHit(side: .right, row: 3, col: 9)
        case 44: return KeyVisualHit(side: .right, row: 3, col: 10)
        case 60, 123, 124, 125, 126: return KeyVisualHit(side: .right, row: 3, col: 11)

        // Row 4: Spacebar
        case 49:
            return KeyVisualHit(side: .center, row: 4, col: 5)

        default:
            fallbackToggle.toggle()
            return fallbackToggle
                ? KeyVisualHit(side: .left, row: 2, col: 3)
                : KeyVisualHit(side: .right, row: 2, col: 8)
        }
    }
}
