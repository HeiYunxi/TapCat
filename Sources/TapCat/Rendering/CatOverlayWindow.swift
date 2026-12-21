import AppKit
import SwiftUI

final class CatOverlayPanel: NSPanel {
    var onContextMenuRequested: ((NSEvent) -> Void)?

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    override func rightMouseDown(with event: NSEvent) {
        onContextMenuRequested?(event)
    }
}

@MainActor
final class CatOverlayWindowController: NSObject, NSWindowDelegate {
    private let panel: CatOverlayPanel
    private let store: PetStore
    private let onRequestPermission: () -> Void
    private let onOpenPopover: () -> Void
    private let onRestartApp: () -> Void
    private let onQuitApp: () -> Void

    init(
        store: PetStore,
        onRequestPermission: @escaping () -> Void,
        onOpenPopover: @escaping () -> Void,
        onRestartApp: @escaping () -> Void,
        onQuitApp: @escaping () -> Void
    ) {
        self.store = store
        self.onRequestPermission = onRequestPermission
        self.onOpenPopover = onOpenPopover
        self.onRestartApp = onRestartApp
        self.onQuitApp = onQuitApp

        let initialSize = store.state.sizePreset.size
        let initialRect = CGRect(origin: .zero, size: initialSize)

        self.panel = CatOverlayPanel(
            contentRect: initialRect,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        super.init()

        configurePanel()
        positionPanel()
        applyCurrentSettings()
    }

    private func configurePanel() {
        panel.delegate = self
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        panel.isMovableByWindowBackground = true
        panel.hidesOnDeactivate = false

        let rootView = CatSceneView(
            store: store,
            onRequestPermission: onRequestPermission,
            onOpenPopover: onOpenPopover
        )
        let hostingView = NSHostingView(rootView: rootView)
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = NSColor.clear.cgColor
        panel.contentView = hostingView

        panel.onContextMenuRequested = { [weak self] event in
            self?.showContextMenu(with: event)
        }
    }

    private func positionPanel() {
        let size = store.state.sizePreset.size
        if let x = store.state.windowOriginX, let y = store.state.windowOriginY {
            panel.setFrame(CGRect(x: x, y: y, width: size.width, height: size.height), display: true)
            return
        }

        // Default bottom-right corner of main screen
        if let screen = NSScreen.main {
            let visible = screen.visibleFrame
            let origin = CGPoint(
                x: visible.maxX - size.width - 28,
                y: visible.minY + 24
            )
            panel.setFrame(CGRect(origin: origin, size: size), display: true)
        }
    }

    func applyCurrentSettings() {
        let targetSize = store.state.sizePreset.size
        if panel.frame.size != targetSize {
            var frame = panel.frame
            // Anchor bottom-right when resizing so cat stays neat in its corner
            let dx = targetSize.width - frame.width
            frame.origin.x -= dx * 0.5
            frame.size = targetSize
            panel.setFrame(frame, display: true, animate: true)
        }

        panel.alphaValue = CGFloat(store.state.windowOpacity)
        updateMousePassthrough()

        if store.state.isOverlayVisible {
            panel.orderFrontRegardless()
        } else {
            panel.orderOut(nil)
        }
    }

    func updateMousePassthrough() {
        // Keep clickable when permission is missing so user can click the bottom prompt pill,
        // or when user holds Option key to drag / right-click while Click-Through is active.
        let shouldIgnore = store.state.isClickThrough && !store.isOptionHeld && store.hasInputPermission
        panel.ignoresMouseEvents = shouldIgnore
    }

    func windowDidMove(_ notification: Notification) {
        store.saveWindowOrigin(panel.frame.origin)
    }

    private func showContextMenu(with event: NSEvent) {
        let menu = NSMenu()

        let openItem = NSMenuItem(title: "打开 TapCat 面板", action: #selector(handleOpenPopover), keyEquivalent: "")
        openItem.target = self
        menu.addItem(openItem)

        let feedItem = NSMenuItem(title: "喂一条小鱼干 (剩余 \(store.state.fishTreats))", action: #selector(handleFeed), keyEquivalent: "")
        feedItem.target = self
        menu.addItem(feedItem)

        let petItem = NSMenuItem(title: "摸摸头 🐾", action: #selector(handlePet), keyEquivalent: "")
        petItem.target = self
        menu.addItem(petItem)

        menu.addItem(.separator())

        let clickThroughTitle = store.state.isClickThrough ? "✓ 鼠标穿透（按 ⌥ 拖动）" : "开启鼠标穿透"
        let ctItem = NSMenuItem(title: clickThroughTitle, action: #selector(handleToggleClickThrough), keyEquivalent: "")
        ctItem.target = self
        menu.addItem(ctItem)

        // Size submenu
        let sizeMenu = NSMenu()
        for preset in WindowSizePreset.allCases {
            let item = NSMenuItem(title: "尺寸：\(preset.label)", action: #selector(handleSelectSize(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = preset
            item.state = (store.state.sizePreset == preset) ? .on : .off
            sizeMenu.addItem(item)
        }
        let sizeRoot = NSMenuItem(title: "窗口大小", action: nil, keyEquivalent: "")
        sizeRoot.submenu = sizeMenu
        menu.addItem(sizeRoot)

        // Skin submenu
        let skinMenu = NSMenu()
        for skin in CatSkin.allCases {
            let item = NSMenuItem(title: skin.displayName, action: #selector(handleSelectSkin(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = skin
            item.state = (store.state.skin == skin) ? .on : .off
            skinMenu.addItem(item)
        }
        let skinRoot = NSMenuItem(title: "切换猫咪皮肤", action: nil, keyEquivalent: "")
        skinRoot.submenu = skinMenu
        menu.addItem(skinRoot)

        menu.addItem(.separator())

        let hideItem = NSMenuItem(title: "隐藏桌面猫", action: #selector(handleHide), keyEquivalent: "")
        hideItem.target = self
        menu.addItem(hideItem)

        let restartItem = NSMenuItem(title: "重启 TapCat", action: #selector(handleRestart), keyEquivalent: "")
        restartItem.target = self
        menu.addItem(restartItem)

        let quitItem = NSMenuItem(title: "退出 TapCat", action: #selector(handleQuit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        if let view = panel.contentView {
            NSMenu.popUpContextMenu(menu, with: event, for: view)
        }
    }

    @objc private func handleOpenPopover() { onOpenPopover() }
    @objc private func handleFeed() { store.feedCat() }
    @objc private func handlePet() { store.petCat() }
    @objc private func handleToggleClickThrough() { store.setClickThrough(!store.state.isClickThrough) }
    @objc private func handleHide() { store.setOverlayVisible(false) }
    @objc private func handleRestart() { onRestartApp() }
    @objc private func handleQuit() { onQuitApp() }

    @objc private func handleSelectSize(_ sender: NSMenuItem) {
        if let preset = sender.representedObject as? WindowSizePreset {
            store.setSizePreset(preset)
        }
    }

    @objc private func handleSelectSkin(_ sender: NSMenuItem) {
        if let skin = sender.representedObject as? CatSkin {
            store.selectSkin(skin)
        }
    }
}
