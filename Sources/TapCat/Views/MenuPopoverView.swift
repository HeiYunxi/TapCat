import SwiftUI

struct MenuPopoverView: View {
    @ObservedObject var store: PetStore
    var onRequestPermission: () -> Void
    var onRestartApp: () -> Void
    var onQuitApp: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            headerSection

            if !store.hasInputPermission {
                permissionBanner
            }

            Picker("", selection: $store.selectedPopoverTab) {
                Text("🐾 养成与统计").tag(0)
                Text("🎨 外观与设置").tag(1)
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            if store.selectedPopoverTab == 0 {
                statsAndCareTab
            } else {
                customizeAndSettingsTab
            }

            Divider()
            footerBar
        }
        .padding(14)
        .frame(width: 344)
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(store.state.skin.bodyColor)
                    .frame(width: 42, height: 42)
                    .overlay(
                        Circle().stroke(store.state.keyboardTheme.keyGlow.opacity(0.7), lineWidth: 2)
                    )
                Text(store.mood.emoji)
                    .font(.system(size: 19))
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text("TapCat · 敲敲猫")
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                    Text("Lv.\(store.level)")
                        .font(.system(size: 10.5, weight: .bold, design: .rounded))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.orange.opacity(0.2)))
                        .foregroundStyle(.orange)
                    Spacer()
                    Text(store.mood.label)
                        .font(.system(size: 10.5, weight: .medium))
                        .foregroundStyle(.secondary)
                }

                // XP Progress Bar
                let info = store.levelInfo
                VStack(alignment: .leading, spacing: 2) {
                    ProgressView(value: info.progress)
                        .tint(store.state.keyboardTheme.keyGlow)
                    HStack {
                        Text(store.petTitle)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text("XP \(info.currentXP)/\(info.neededXP)")
                            .font(.system(size: 9.5, design: .monospaced))
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
    }

    private var permissionBanner: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "lock.shield.fill")
                    .foregroundStyle(.orange)
                Text("需要「输入监控」权限才能全局监听打字")
                    .font(.system(size: 11.5, weight: .semibold))
            }
            Text("仅统计敲击次数与键区位置，绝不读取输入内容。若重新编译后开关显示已打开但仍无效，请先选中 TapCat 点「−」移除，再重新勾选并重启。")
                .font(.system(size: 10.5))
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                Button("前往系统设置开启") {
                    onRequestPermission()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)

                Button("授权后点此重启") {
                    onRestartApp()
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.orange.opacity(0.12))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.orange.opacity(0.35), lineWidth: 1)
                )
        )
    }

    // MARK: - Tab 0: Stats & Pet Care

    private var statsAndCareTab: some View {
        VStack(spacing: 10) {
            // 2x2 Stats Grid
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                statCard(
                    title: "今日敲击",
                    value: store.todayKeystrokes.formatted(),
                    icon: "keyboard",
                    color: store.state.keyboardTheme.keyGlow
                )
                statCard(
                    title: "实时手速 (KPM)",
                    value: "\(store.currentKPM)",
                    icon: store.mood == .fever ? "flame.fill" : "bolt.fill",
                    color: store.mood == .fever ? .orange : .mint
                )
                statCard(
                    title: "今日峰值手速",
                    value: "\(store.todayPeakKPM)",
                    icon: "trophy.fill",
                    color: .yellow
                )
                statCard(
                    title: "累计总敲击",
                    value: store.state.totalKeystrokes.formatted(),
                    icon: "sum",
                    color: .purple
                )
            }

            // Pet Care Bars + Actions
            VStack(spacing: 8) {
                HStack(spacing: 12) {
                    statusBar(label: "饱食度", value: store.state.hunger / 100.0, color: .orange)
                    statusBar(label: "心情值", value: store.state.happiness / 100.0, color: .pink)
                }

                HStack(spacing: 8) {
                    Button {
                        store.feedCat()
                    } label: {
                        Label("喂鱼干 (\(store.state.fishTreats))", systemImage: "fish.fill")
                            .font(.system(size: 11.5, weight: .semibold))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .controlSize(.small)

                    Button {
                        store.petCat()
                    } label: {
                        Label("摸摸头", systemImage: "hand.raised.fill")
                            .font(.system(size: 11.5, weight: .semibold))
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Button {
                        store.simulateTypingBurst()
                    } label: {
                        Image(systemName: "play.fill")
                            .font(.system(size: 11))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .help("模拟一连串敲击，测试小猫动画")
                }

                HStack {
                    Text("再敲 \(100 - store.fishProgress) 下掉落下一条小鱼干 🐟")
                        .font(.system(size: 10.5))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Button {
                        store.toggleFocusSprint()
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: store.isFocusRunning ? "stop.circle.fill" : "timer")
                            Text(store.isFocusRunning ? store.focusTimeFormatted : "25m 专注")
                        }
                        .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                    }
                    .buttonStyle(.bordered)
                    .tint(store.isFocusRunning ? .mint : .secondary)
                    .controlSize(.mini)
                }
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
            )

            // 7-Day Trend Chart
            WeeklyChartView(
                bars: store.weeklyBars,
                accentColor: store.state.keyboardTheme.keyGlow
            )
        }
    }

    // MARK: - Tab 1: Appearance & Settings

    private var customizeAndSettingsTab: some View {
        VStack(alignment: .leading, spacing: 11) {
            // Cat Skin Picker
            VStack(alignment: .leading, spacing: 6) {
                Text("猫咪皮肤")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    ForEach(CatSkin.allCases) { skin in
                        Button {
                            store.selectSkin(skin)
                        } label: {
                            VStack(spacing: 4) {
                                Circle()
                                    .fill(skin.bodyColor)
                                    .frame(width: 24, height: 24)
                                    .overlay(
                                        Circle().stroke(
                                            store.state.skin == skin ? Color.accentColor : Color.primary.opacity(0.2),
                                            lineWidth: store.state.skin == skin ? 2.5 : 1
                                        )
                                    )
                                Text(skin.displayName)
                                    .font(.system(size: 10, weight: store.state.skin == skin ? .bold : .regular))
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(store.state.skin == skin ? Color.accentColor.opacity(0.14) : Color.primary.opacity(0.04))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Keyboard Theme Picker
            VStack(alignment: .leading, spacing: 6) {
                Text("键盘与桌台配色")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    ForEach(KeyboardTheme.allCases) { theme in
                        Button {
                            store.selectKeyboardTheme(theme)
                        } label: {
                            VStack(spacing: 4) {
                                RoundedRectangle(cornerRadius: 5, style: .continuous)
                                    .fill(theme.boardCase)
                                    .frame(width: 30, height: 18)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                                            .stroke(theme.keyGlow, lineWidth: 1.8)
                                    )
                                Text(theme.displayName)
                                    .font(.system(size: 10, weight: store.state.keyboardTheme == theme ? .bold : .regular))
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(store.state.keyboardTheme == theme ? Color.accentColor.opacity(0.14) : Color.primary.opacity(0.04))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Accessories Picker
            VStack(alignment: .leading, spacing: 6) {
                Text("配饰解锁（随等级自动解锁）")
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.secondary)
                HStack(spacing: 6) {
                    ForEach(PetAccessory.allCases) { acc in
                        let unlocked = store.level >= acc.requiredLevel
                        let equipped = store.state.equippedAccessory == acc
                        Button {
                            store.equipAccessory(acc)
                        } label: {
                            VStack(spacing: 2) {
                                Text(unlocked ? acc.icon : "🔒")
                                    .font(.system(size: 14))
                                Text(unlocked ? acc.displayName : "Lv.\(acc.requiredLevel)")
                                    .font(.system(size: 9.5, weight: equipped ? .bold : .regular))
                                    .lineLimit(1)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 5)
                            .background(
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(equipped ? Color.orange.opacity(0.18) : Color.primary.opacity(0.04))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                                            .stroke(equipped ? Color.orange : Color.clear, lineWidth: 1.2)
                                    )
                            )
                            .opacity(unlocked ? 1.0 : 0.6)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            // Desktop Window Settings
            VStack(spacing: 8) {
                Toggle("显示桌面悬浮猫", isOn: Binding(
                    get: { store.state.isOverlayVisible },
                    set: { store.setOverlayVisible($0) }
                ))
                .font(.system(size: 12))

                Toggle("鼠标穿透（开启后按住 ⌥ 可拖动）", isOn: Binding(
                    get: { store.state.isClickThrough },
                    set: { store.setClickThrough($0) }
                ))
                .font(.system(size: 12))

                Toggle("显示底部计数胶囊", isOn: Binding(
                    get: { store.state.showBottomPill },
                    set: { store.setShowBottomPill($0) }
                ))
                .font(.system(size: 12))

                HStack {
                    Text("窗口大小")
                        .font(.system(size: 12))
                    Spacer()
                    Picker("", selection: Binding(
                        get: { store.state.sizePreset },
                        set: { store.setSizePreset($0) }
                    )) {
                        ForEach(WindowSizePreset.allCases) { preset in
                            Text(preset.label).tag(preset)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 130)
                }

                HStack {
                    Text("透明度")
                        .font(.system(size: 12))
                    Slider(
                        value: Binding(
                            get: { store.state.windowOpacity },
                            set: { store.setWindowOpacity($0) }
                        ),
                        in: 0.4...1.0
                    )
                    Text("\(Int(store.state.windowOpacity * 100))%")
                        .font(.system(size: 10.5, design: .monospaced))
                        .foregroundStyle(.secondary)
                        .frame(width: 34, alignment: .trailing)
                }
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.primary.opacity(0.05))
            )
        }
    }

    // MARK: - Footer & Helpers

    private var footerBar: some View {
        HStack {
            Text("双击桌面猫可摸头")
                .font(.system(size: 10.5))
                .foregroundStyle(.tertiary)
            Spacer()
            Button("重启") {
                onRestartApp()
            }
            .buttonStyle(.borderless)
            .font(.system(size: 11.5))

            Button("退出 TapCat") {
                onQuitApp()
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.red)
            .font(.system(size: 11.5, weight: .medium))
        }
    }

    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 10.5, weight: .semibold))
                    .foregroundStyle(color)
                Text(title)
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
            }
            Text(value)
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .monospacedDigit()
        }
        .padding(9)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color.primary.opacity(0.05))
        )
    }

    private func statusBar(label: String, value: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack {
                Text(label)
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(value * 100))%")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: max(0, min(1, value)))
                .tint(color)
        }
    }
}
