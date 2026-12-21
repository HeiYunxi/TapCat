import Combine
import Foundation
import SwiftUI

enum CatSkin: String, CaseIterable, Codable, Identifiable {
    case kuro
    case orange
    case white
    case calico

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .kuro: return "酷黑猫"
        case .orange: return "软萌橘猫"
        case .white: return "奶白猫"
        case .calico: return "三花猫"
        }
    }

    var bodyColor: Color {
        switch self {
        case .kuro: return Color(red: 0.14, green: 0.15, blue: 0.18)
        case .orange: return Color(red: 0.94, green: 0.62, blue: 0.27)
        case .white: return Color(red: 0.96, green: 0.96, blue: 0.98)
        case .calico: return Color(red: 0.96, green: 0.94, blue: 0.90)
        }
    }

    var shadeColor: Color {
        switch self {
        case .kuro: return Color(red: 0.08, green: 0.09, blue: 0.11)
        case .orange: return Color(red: 0.80, green: 0.45, blue: 0.16)
        case .white: return Color(red: 0.84, green: 0.85, blue: 0.90)
        case .calico: return Color(red: 0.86, green: 0.82, blue: 0.77)
        }
    }

    var bellyColor: Color {
        switch self {
        case .kuro: return Color(red: 0.23, green: 0.24, blue: 0.28)
        case .orange: return Color(red: 0.99, green: 0.92, blue: 0.80)
        case .white: return Color(red: 1.0, green: 0.98, blue: 0.98)
        case .calico: return Color(red: 0.99, green: 0.98, blue: 0.96)
        }
    }

    var outlineColor: Color {
        switch self {
        case .kuro: return Color(red: 0.04, green: 0.04, blue: 0.06)
        case .orange: return Color(red: 0.36, green: 0.20, blue: 0.09)
        case .white: return Color(red: 0.34, green: 0.36, blue: 0.44)
        case .calico: return Color(red: 0.25, green: 0.21, blue: 0.19)
        }
    }

    var eyeColor: Color {
        switch self {
        case .kuro: return Color(red: 0.98, green: 0.78, blue: 0.24)
        case .orange: return Color(red: 0.26, green: 0.62, blue: 0.38)
        case .white: return Color(red: 0.32, green: 0.67, blue: 0.95)
        case .calico: return Color(red: 0.82, green: 0.54, blue: 0.20)
        }
    }

    var innerEarColor: Color {
        switch self {
        case .kuro: return Color(red: 0.84, green: 0.48, blue: 0.56)
        case .orange: return Color(red: 0.97, green: 0.71, blue: 0.72)
        case .white: return Color(red: 0.98, green: 0.72, blue: 0.78)
        case .calico: return Color(red: 0.96, green: 0.70, blue: 0.72)
        }
    }

    var pawPadColor: Color {
        switch self {
        case .kuro: return Color(red: 0.86, green: 0.54, blue: 0.62)
        case .orange: return Color(red: 0.96, green: 0.66, blue: 0.68)
        case .white: return Color(red: 0.98, green: 0.68, blue: 0.76)
        case .calico: return Color(red: 0.94, green: 0.64, blue: 0.68)
        }
    }
}

enum KeyboardTheme: String, CaseIterable, Codable, Identifiable {
    case midnight
    case retro
    case sakura
    case cyber

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .midnight: return "暗夜黑"
        case .retro: return "复古灰白"
        case .sakura: return "樱花粉"
        case .cyber: return "赛博紫"
        }
    }

    var deskTop: Color {
        switch self {
        case .midnight: return Color(red: 0.16, green: 0.17, blue: 0.21)
        case .retro: return Color(red: 0.86, green: 0.82, blue: 0.75)
        case .sakura: return Color(red: 0.98, green: 0.90, blue: 0.93)
        case .cyber: return Color(red: 0.13, green: 0.10, blue: 0.22)
        }
    }

    var deskLip: Color {
        switch self {
        case .midnight: return Color(red: 0.09, green: 0.10, blue: 0.13)
        case .retro: return Color(red: 0.69, green: 0.64, blue: 0.56)
        case .sakura: return Color(red: 0.88, green: 0.72, blue: 0.78)
        case .cyber: return Color(red: 0.08, green: 0.06, blue: 0.14)
        }
    }

    var boardCase: Color {
        switch self {
        case .midnight: return Color(red: 0.11, green: 0.12, blue: 0.15)
        case .retro: return Color(red: 0.76, green: 0.74, blue: 0.69)
        case .sakura: return Color(red: 0.95, green: 0.78, blue: 0.84)
        case .cyber: return Color(red: 0.18, green: 0.13, blue: 0.30)
        }
    }

    var keycap: Color {
        switch self {
        case .midnight: return Color(red: 0.23, green: 0.25, blue: 0.30)
        case .retro: return Color(red: 0.93, green: 0.91, blue: 0.86)
        case .sakura: return Color(red: 1.0, green: 0.94, blue: 0.96)
        case .cyber: return Color(red: 0.28, green: 0.21, blue: 0.44)
        }
    }

    var keyGlow: Color {
        switch self {
        case .midnight: return Color(red: 0.32, green: 0.82, blue: 1.0)
        case .retro: return Color(red: 0.98, green: 0.56, blue: 0.24)
        case .sakura: return Color(red: 1.0, green: 0.42, blue: 0.66)
        case .cyber: return Color(red: 0.78, green: 0.38, blue: 1.0)
        }
    }

    var mousePad: Color {
        switch self {
        case .midnight: return Color(red: 0.10, green: 0.11, blue: 0.14)
        case .retro: return Color(red: 0.50, green: 0.56, blue: 0.54)
        case .sakura: return Color(red: 0.94, green: 0.76, blue: 0.83)
        case .cyber: return Color(red: 0.15, green: 0.10, blue: 0.28)
        }
    }

    var mouseBody: Color {
        switch self {
        case .midnight: return Color(red: 0.26, green: 0.28, blue: 0.34)
        case .retro: return Color(red: 0.92, green: 0.90, blue: 0.85)
        case .sakura: return Color(red: 1.0, green: 0.95, blue: 0.97)
        case .cyber: return Color(red: 0.32, green: 0.25, blue: 0.50)
        }
    }
}

enum PetAccessory: String, CaseIterable, Codable, Identifiable {
    case none
    case bowTie
    case sunglasses
    case headphones
    case crown

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .none: return "无配饰"
        case .bowTie: return "小领结"
        case .sunglasses: return "像素墨镜"
        case .headphones: return "电竞耳机"
        case .crown: return "黄金皇冠"
        }
    }

    var icon: String {
        switch self {
        case .none: return "✨"
        case .bowTie: return "🎀"
        case .sunglasses: return "🕶️"
        case .headphones: return "🎧"
        case .crown: return "👑"
        }
    }

    var requiredLevel: Int {
        switch self {
        case .none: return 1
        case .bowTie: return 3
        case .sunglasses: return 5
        case .headphones: return 10
        case .crown: return 20
        }
    }
}

enum PetMood: String {
    case sleeping
    case idle
    case typing
    case fever
    case happy

    var label: String {
        switch self {
        case .sleeping: return "打盹中 zZz"
        case .idle: return "摸鱼发呆"
        case .typing: return "努力敲键"
        case .fever: return "爆肝狂热"
        case .happy: return "开心蹭蹭"
        }
    }

    var emoji: String {
        switch self {
        case .sleeping: return "💤"
        case .idle: return "🐾"
        case .typing: return "⌨️"
        case .fever: return "🔥"
        case .happy: return "💖"
        }
    }
}

enum WindowSizePreset: String, CaseIterable, Codable, Identifiable {
    case small
    case medium
    case large

    var id: String { rawValue }

    var label: String {
        switch self {
        case .small: return "小"
        case .medium: return "中"
        case .large: return "大"
        }
    }

    var size: CGSize {
        switch self {
        case .small: return CGSize(width: 240, height: 210)
        case .medium: return CGSize(width: 300, height: 260)
        case .large: return CGSize(width: 360, height: 310)
        }
    }
}

struct SavedPetState: Codable {
    var petName: String = "TapCat"
    var totalKeystrokes: Int = 0
    var totalMouseClicks: Int = 0
    var xp: Int = 0
    var fishTreats: Int = 3
    var hunger: Double = 85
    var happiness: Double = 90
    var skin: CatSkin = .kuro
    var keyboardTheme: KeyboardTheme = .midnight
    var equippedAccessory: PetAccessory = .none
    var dailyHistory: [String: DailyRecord] = [:]
    var isOverlayVisible: Bool = true
    var isClickThrough: Bool = false
    var showBottomPill: Bool = true
    var sizePreset: WindowSizePreset = .medium
    var windowOpacity: Double = 1.0
    var windowOriginX: Double? = nil
    var windowOriginY: Double? = nil
}

struct KeyVisualHit {
    enum Side {
        case left
        case right
        case center
    }

    let side: Side
    let row: Int
    let col: Int
}

@MainActor
final class PetStore: ObservableObject {
    @Published var state: SavedPetState
    @Published var currentKPM: Int = 0
    @Published var mood: PetMood = .idle
    @Published var hasInputPermission: Bool = false
    @Published var isOptionHeld: Bool = false

    // Real-time animation states
    @Published var leftPawDown: Bool = false
    @Published var rightPawDown: Bool = false
    @Published var leftPawCol: Double = 0.25
    @Published var leftPawRow: Double = 0.5
    @Published var rightPawCol: Double = 0.75
    @Published var rightPawRow: Double = 0.5
    @Published var activeKeys: [Int: Date] = [:] // keyIndex = row * 12 + col
    @Published var spacebarPressedUntil: Date = .distantPast
    @Published var mouseNormalized: CGPoint = CGPoint(x: 0.5, y: 0.5)
    @Published var leftMouseDown: Bool = false
    @Published var rightMouseDown: Bool = false
    @Published var lastMouseActivity: Date = .distantPast
    @Published var lastRightKeyActivity: Date = .distantPast
    @Published var lastKeyActivity: Date = .distantPast
    @Published var happyUntil: Date = .distantPast
    @Published var bubbleText: String? = nil
    @Published var bubbleExpiresAt: Date = .distantPast

    // Focus sprint timer
    @Published var isFocusRunning: Bool = false
    @Published var focusRemainingSeconds: Int = 25 * 60
    @Published var selectedPopoverTab: Int = 0

    var onWindowConfigChanged: (() -> Void)?

    private var recentKeyTimestamps: [Date] = []
    private var tickTimer: Timer?
    private var leftPawReleaseWork: DispatchWorkItem?
    private var rightPawReleaseWork: DispatchWorkItem?
    private var alternatePawToggle: Bool = false
    private var lastFeverBubbleAt: Date = .distantPast

    private let petQuips = [
        "呼噜呼噜~ 好舒服！",
        "再敲两行就下班啦！",
        "今天的手速很丝滑嘛 ✨",
        "摸摸头，代码零 Bug！",
        "喵呜~ 给我留条小鱼干！"
    ]

    private let feedQuips = [
        "小鱼干真香！🐟",
        "嚼嚼嚼... 满血复活！",
        "谢谢投喂！继续搬砖！",
        "美味！给你加个 Buff ✨"
    ]

    init() {
        self.state = PersistenceManager.shared.load()
        ensureTodayRecordExists()
        startHeartbeatTimer()
    }

    // MARK: - Computed Stats & Progression

    var todayKey: String { DateKeyFormatter.string() }

    var todayKeystrokes: Int {
        state.dailyHistory[todayKey]?.keystrokes ?? 0
    }

    var todayMouseClicks: Int {
        state.dailyHistory[todayKey]?.mouseClicks ?? 0
    }

    var todayPeakKPM: Int {
        state.dailyHistory[todayKey]?.peakKPM ?? 0
    }

    var levelInfo: (level: Int, currentXP: Int, neededXP: Int, progress: Double) {
        var level = 1
        var remaining = state.xp
        while true {
            let needed = 150 + (level - 1) * 120
            if remaining < needed {
                return (level, remaining, needed, Double(remaining) / Double(needed))
            }
            remaining -= needed
            level += 1
        }
    }

    var level: Int { levelInfo.level }

    var fishProgress: Int {
        state.totalKeystrokes % 100
    }

    var petTitle: String {
        switch level {
        case 1...2: return "实习奶猫"
        case 3...4: return "键盘学徒"
        case 5...9: return "见习码农猫"
        case 10...19: return "节奏大师猫"
        default: return "传说键神猫"
        }
    }

    var weeklyBars: [DayBarItem] {
        DateKeyFormatter.last7Days(from: state.dailyHistory)
    }

    var isRightPawOnMouse: Bool {
        let now = Date()
        let mouseRecent = now.timeIntervalSince(lastMouseActivity) < 1.6
        let rightKeyRecent = now.timeIntervalSince(lastRightKeyActivity) < 0.45
        return mouseRecent && !rightKeyRecent && mood != .sleeping
    }

    // MARK: - Input Handlers

    func registerKeyDown(hit: KeyVisualHit) {
        let now = Date()
        let prevLevel = level

        state.totalKeystrokes += 1
        ensureTodayRecordExists(for: now)
        let key = DateKeyFormatter.string(from: now)
        state.dailyHistory[key]?.keystrokes += 1

        // XP & fish treat reward
        let xpGain = (currentKPM >= 180 || isFocusRunning) ? 2 : 1
        state.xp += xpGain

        if state.totalKeystrokes % 100 == 0 {
            state.fishTreats += 1
            showBubble("达成 \(state.totalKeystrokes) 敲击！掉落小鱼干 🐟", duration: 2.6)
        }

        // Update KPM sliding window (last 10 seconds)
        recentKeyTimestamps.append(now)
        pruneKeyTimestamps(now: now)
        recomputeKPM()

        if let currentPeak = state.dailyHistory[key]?.peakKPM, currentKPM > currentPeak {
            state.dailyHistory[key]?.peakKPM = currentKPM
        }

        lastKeyActivity = now

        // Visual key highlight
        if hit.row == 4 {
            spacebarPressedUntil = now.addingTimeInterval(0.15)
        } else {
            let idx = max(0, min(3, hit.row)) * 12 + max(0, min(11, hit.col))
            activeKeys[idx] = now.addingTimeInterval(0.16)
        }

        // Drive paws
        let rowFrac = hit.row == 4 ? 0.0 : Double(4 - max(0, min(3, hit.row))) / 4.0
        switch hit.side {
        case .left:
            triggerLeftPaw(colFraction: Double(hit.col) / 11.0, rowFraction: rowFrac)
        case .right:
            lastRightKeyActivity = now
            triggerRightPaw(colFraction: Double(hit.col) / 11.0, rowFraction: rowFrac)
        case .center:
            alternatePawToggle.toggle()
            if alternatePawToggle {
                triggerLeftPaw(colFraction: 0.42, rowFraction: 0.0)
            } else {
                lastRightKeyActivity = now
                triggerRightPaw(colFraction: 0.58, rowFraction: 0.0)
            }
        }

        // Check Fever entry
        if currentKPM >= 180 && now.timeIntervalSince(lastFeverBubbleAt) > 25 {
            lastFeverBubbleAt = now
            showBubble("手速起飞！进入爆肝模式 🔥", duration: 2.5)
        }

        // Check Level Up
        let newLevel = level
        if newLevel > prevLevel {
            happyUntil = now.addingTimeInterval(4.0)
            if let unlocked = PetAccessory.allCases.first(where: { $0.requiredLevel == newLevel }) {
                showBubble("升级 Lv.\(newLevel)！解锁 \(unlocked.icon)\(unlocked.displayName)", duration: 4.0)
            } else {
                showBubble("升级啦！Lv.\(newLevel) 🎉", duration: 3.2)
            }
        }

        updateMood(now: now)
        scheduleSave()
    }

    func registerMouseMove(normalized: CGPoint) {
        mouseNormalized = CGPoint(
            x: max(0, min(1, normalized.x)),
            y: max(0, min(1, normalized.y))
        )
        lastMouseActivity = Date()
        if mood == .sleeping {
            mood = .idle
        }
    }

    func registerMouseClick(isLeft: Bool, isDown: Bool) {
        let now = Date()
        if isLeft {
            leftMouseDown = isDown
        } else {
            rightMouseDown = isDown
        }
        lastMouseActivity = now

        if isDown {
            state.totalMouseClicks += 1
            ensureTodayRecordExists(for: now)
            let key = DateKeyFormatter.string(from: now)
            state.dailyHistory[key]?.mouseClicks += 1
            if mood == .sleeping {
                mood = .idle
            }
            scheduleSave()
        }
    }

    func simulateTypingBurst() {
        let sampleHits: [KeyVisualHit] = [
            KeyVisualHit(side: .left, row: 1, col: 2),
            KeyVisualHit(side: .right, row: 2, col: 8),
            KeyVisualHit(side: .left, row: 2, col: 3),
            KeyVisualHit(side: .right, row: 1, col: 7),
            KeyVisualHit(side: .center, row: 4, col: 5)
        ]
        for (idx, hit) in sampleHits.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(idx) * 0.085) { [weak self] in
                self?.registerKeyDown(hit: hit)
            }
        }
    }

    // MARK: - Pet Interactions

    func feedCat() {
        guard state.fishTreats > 0 else {
            showBubble("小鱼干吃光啦，再敲 \(100 - fishProgress) 下就有啦！", duration: 2.5)
            return
        }
        state.fishTreats -= 1
        state.hunger = min(100, state.hunger + 22)
        state.happiness = min(100, state.happiness + 14)
        state.xp += 15
        happyUntil = Date().addingTimeInterval(3.2)
        showBubble(feedQuips.randomElement() ?? "小鱼干真香！🐟", duration: 2.8)
        updateMood(now: Date())
        scheduleSave()
    }

    func petCat() {
        state.happiness = min(100, state.happiness + 8)
        happyUntil = Date().addingTimeInterval(2.8)
        showBubble(petQuips.randomElement() ?? "呼噜呼噜~", duration: 2.6)
        updateMood(now: Date())
        scheduleSave()
    }

    func selectSkin(_ skin: CatSkin) {
        state.skin = skin
        happyUntil = Date().addingTimeInterval(1.8)
        showBubble("换上「\(skin.displayName)」皮肤啦 ✨", duration: 2.2)
        scheduleSave()
    }

    func selectKeyboardTheme(_ theme: KeyboardTheme) {
        state.keyboardTheme = theme
        scheduleSave()
    }

    func equipAccessory(_ accessory: PetAccessory) {
        guard level >= accessory.requiredLevel else {
            showBubble("需要 Lv.\(accessory.requiredLevel) 解锁 \(accessory.displayName) 哦~", duration: 2.4)
            return
        }
        state.equippedAccessory = accessory
        happyUntil = Date().addingTimeInterval(2.0)
        if accessory == .none {
            showBubble("摘下配饰，清爽登场！", duration: 2.0)
        } else {
            showBubble("戴上 \(accessory.icon) \(accessory.displayName)！帅不帅？", duration: 2.4)
        }
        scheduleSave()
    }

    // MARK: - Focus Sprint

    func toggleFocusSprint() {
        if isFocusRunning {
            isFocusRunning = false
            focusRemainingSeconds = 25 * 60
            showBubble("已暂停本次专注冲刺", duration: 2.0)
        } else {
            focusRemainingSeconds = 25 * 60
            isFocusRunning = true
            happyUntil = Date().addingTimeInterval(2.2)
            showBubble("25分钟专注开启！敲击经验 2x 🚀", duration: 2.6)
        }
    }

    var focusTimeFormatted: String {
        let mins = focusRemainingSeconds / 60
        let secs = focusRemainingSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    // MARK: - Window Settings

    func setOverlayVisible(_ visible: Bool) {
        state.isOverlayVisible = visible
        onWindowConfigChanged?()
        scheduleSave()
    }

    func setClickThrough(_ enabled: Bool) {
        state.isClickThrough = enabled
        onWindowConfigChanged?()
        if enabled {
            showBubble("已开启鼠标穿透，按住 ⌥ 可拖动我", duration: 2.6)
        }
        scheduleSave()
    }

    func setShowBottomPill(_ show: Bool) {
        state.showBottomPill = show
        scheduleSave()
    }

    func setSizePreset(_ preset: WindowSizePreset) {
        state.sizePreset = preset
        onWindowConfigChanged?()
        scheduleSave()
    }

    func setWindowOpacity(_ opacity: Double) {
        state.windowOpacity = max(0.35, min(1.0, opacity))
        onWindowConfigChanged?()
        scheduleSave()
    }

    func saveWindowOrigin(_ origin: CGPoint) {
        state.windowOriginX = Double(origin.x)
        state.windowOriginY = Double(origin.y)
        scheduleSave()
    }

    func saveNow() {
        PersistenceManager.shared.saveImmediately(state)
    }

    // MARK: - Private Helpers

    private func triggerLeftPaw(colFraction: Double, rowFraction: Double) {
        leftPawCol = max(0.05, min(0.48, colFraction))
        leftPawRow = max(0.0, min(1.0, rowFraction))
        leftPawDown = true
        leftPawReleaseWork?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.leftPawDown = false
        }
        leftPawReleaseWork = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.11, execute: item)
    }

    private func triggerRightPaw(colFraction: Double, rowFraction: Double) {
        rightPawCol = max(0.52, min(0.95, colFraction))
        rightPawRow = max(0.0, min(1.0, rowFraction))
        rightPawDown = true
        rightPawReleaseWork?.cancel()
        let item = DispatchWorkItem { [weak self] in
            self?.rightPawDown = false
        }
        rightPawReleaseWork = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.11, execute: item)
    }

    private func showBubble(_ text: String, duration: TimeInterval) {
        bubbleText = text
        bubbleExpiresAt = Date().addingTimeInterval(duration)
    }

    private func ensureTodayRecordExists(for date: Date = Date()) {
        let key = DateKeyFormatter.string(from: date)
        if state.dailyHistory[key] == nil {
            state.dailyHistory[key] = DailyRecord(date: key, keystrokes: 0, mouseClicks: 0, peakKPM: 0)
        }
    }

    private func pruneKeyTimestamps(now: Date) {
        let cutoff = now.addingTimeInterval(-10.0)
        if let firstValid = recentKeyTimestamps.firstIndex(where: { $0 >= cutoff }) {
            if firstValid > 0 {
                recentKeyTimestamps.removeFirst(firstValid)
            }
        } else {
            recentKeyTimestamps.removeAll()
        }
    }

    private func recomputeKPM() {
        // Count in last 10s * 6 = live KPM
        currentKPM = recentKeyTimestamps.count * 6
    }

    private func updateMood(now: Date) {
        if now < happyUntil {
            mood = .happy
        } else if currentKPM >= 180 {
            mood = .fever
        } else if now.timeIntervalSince(lastKeyActivity) < 3.0 {
            mood = .typing
        } else if now.timeIntervalSince(lastKeyActivity) > 60.0 && now.timeIntervalSince(lastMouseActivity) > 60.0 {
            mood = .sleeping
        } else {
            mood = .idle
        }
    }

    private func startHeartbeatTimer() {
        tickTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.onSecondTick()
            }
        }
    }

    private func onSecondTick() {
        let now = Date()
        pruneKeyTimestamps(now: now)
        recomputeKPM()

        // Clean expired active key highlights
        activeKeys = activeKeys.filter { $0.value > now }

        // Clear expired bubble
        if bubbleText != nil && now > bubbleExpiresAt {
            bubbleText = nil
        }

        // Gentle hunger & happiness decay
        if state.hunger > 15 {
            state.hunger = max(15, state.hunger - 0.012)
        }
        if state.happiness > 25 && mood == .sleeping {
            state.happiness = max(25, state.happiness - 0.008)
        }

        // Focus countdown
        if isFocusRunning {
            if focusRemainingSeconds > 0 {
                focusRemainingSeconds -= 1
            } else {
                isFocusRunning = false
                focusRemainingSeconds = 25 * 60
                state.fishTreats += 5
                state.xp += 120
                happyUntil = now.addingTimeInterval(4.5)
                showBubble("专注冲刺完成！奖励 5 条小鱼干 🎉🐟", duration: 4.5)
                scheduleSave()
            }
        }

        updateMood(now: now)
    }

    private func scheduleSave() {
        PersistenceManager.shared.scheduleSave(state)
    }
}
