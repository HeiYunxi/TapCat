import SwiftUI

struct CatSceneView: View {
    @ObservedObject var store: PetStore
    var onRequestPermission: () -> Void
    var onOpenPopover: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                let now = timeline.date
                let t = now.timeIntervalSinceReferenceDate

                Canvas { context, size in
                    let scale = min(size.width / 320.0, size.height / 275.0)
                    let xOffset = (size.width - 320.0 * scale) / 2.0
                    let yOffset = (size.height - 275.0 * scale) / 2.0

                    context.translateBy(x: xOffset, y: yOffset)
                    context.scaleBy(x: scale, y: scale)

                    drawScene(in: &context, time: t, now: now)
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                store.petCat()
            }

            // Floating speech bubble
            if let bubble = store.bubbleText {
                Text(bubble)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule()
                            .fill(Color.black.opacity(0.78))
                            .overlay(
                                Capsule().stroke(Color.white.opacity(0.22), lineWidth: 1)
                            )
                    )
                    .shadow(color: .black.opacity(0.28), radius: 6, y: 2)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .padding(.top, 4)
                    .transition(.opacity.combined(with: .scale(scale: 0.9)))
            }

            // Bottom pill: Permission prompt OR Stats capsule
            bottomPill
                .padding(.bottom, 6)
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(
                    (store.isOptionHeld && store.state.isClickThrough)
                        ? Color.cyan.opacity(0.75)
                        : Color.clear,
                    style: StrokeStyle(lineWidth: 2, dash: [6, 4])
                )
                .padding(4)
        )
        .animation(.easeOut(duration: 0.18), value: store.bubbleText)
    }

    @ViewBuilder
    private var bottomPill: some View {
        if store.isOptionHeld && store.state.isClickThrough {
            HStack(spacing: 5) {
                Image(systemName: "hand.draw.fill")
                    .font(.system(size: 10, weight: .semibold))
                Text("⌥ 拖动移动 · 右键打开菜单")
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(Color.cyan.opacity(0.85))
                    .shadow(color: .black.opacity(0.25), radius: 5, y: 2)
            )
        } else if !store.hasInputPermission {
            Button(action: onRequestPermission) {
                HStack(spacing: 5) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(.yellow)
                    Text("点击开启「输入监控」权限")
                        .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 11)
                .padding(.vertical, 5)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.82))
                        .overlay(
                            Capsule().stroke(Color.yellow.opacity(0.75), lineWidth: 1)
                        )
                )
                .shadow(color: .black.opacity(0.32), radius: 6, y: 2)
            }
            .buttonStyle(.plain)
            .help("前往 系统设置 -> 隐私与安全性 -> 输入监控 勾选 TapCat")
        } else if store.state.showBottomPill {
            Button(action: onOpenPopover) {
                HStack(spacing: 7) {
                    HStack(spacing: 3) {
                        Image(systemName: "keyboard")
                            .font(.system(size: 9.5, weight: .semibold))
                            .foregroundStyle(store.state.keyboardTheme.keyGlow)
                        Text(store.todayKeystrokes.formatted())
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                    }

                    Text("·")
                        .foregroundStyle(.white.opacity(0.4))

                    Text("Lv.\(store.level)")
                        .font(.system(size: 10.5, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(red: 1.0, green: 0.84, blue: 0.35))

                    if store.mood == .fever {
                        Text("🔥\(store.currentKPM)")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(.orange)
                    } else if store.isFocusRunning {
                        Text("⏱\(store.focusTimeFormatted)")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(.mint)
                    } else {
                        Text("🐟\(store.state.fishTreats)")
                            .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    }
                }
                .foregroundStyle(.white.opacity(0.95))
                .padding(.horizontal, 11)
                .padding(.vertical, 4.5)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.74))
                        .overlay(
                            Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1)
                        )
                )
                .shadow(color: .black.opacity(0.28), radius: 5, y: 2)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - 2.5D Canvas Renderer

    private func drawScene(in ctx: inout GraphicsContext, time t: Double, now: Date) {
        let skin = store.state.skin
        let theme = store.state.keyboardTheme
        let mood = store.mood

        // Subtle breathing & typing bounce
        let breathe = sin(t * (mood == .sleeping ? 1.6 : 2.8)) * (mood == .sleeping ? 2.2 : 1.5)
        let typingBounce: Double = (store.leftPawDown || store.rightPawDown) ? 1.8 : 0.0
        let feverJitter: Double = (mood == .fever) ? sin(t * 36.0) * 1.1 : 0.0

        let headCX = 166.0 + feverJitter
        let headCY = 96.0 + breathe + typingBounce + (mood == .sleeping ? 8.0 : 0.0)

        // 1. Fever Aura
        if mood == .fever {
            drawFeverAura(in: &ctx, center: CGPoint(x: headCX, y: headCY + 14), time: t)
        }

        // 2. Animated Tail
        drawTail(in: &ctx, skin: skin, time: t, mood: mood)

        // 3. Cat Body & Head
        drawCatBodyAndHead(
            in: &ctx,
            skin: skin,
            mood: mood,
            headCenter: CGPoint(x: headCX, y: headCY),
            time: t
        )

        // 4. Accessories (behind or over head)
        drawAccessory(
            in: &ctx,
            accessory: store.state.equippedAccessory,
            headCenter: CGPoint(x: headCX, y: headCY),
            time: t
        )

        // 5. 2.5D Desk
        drawDesk(in: &ctx, theme: theme, isFever: mood == .fever, time: t)

        // 6. Mini Mechanical Keyboard
        drawKeyboard(in: &ctx, theme: theme, now: now, isFever: mood == .fever, time: t)

        // 7. Mini Mousepad & Mouse
        let mousePos = computeMiniMousePosition()
        drawMouseAndPad(in: &ctx, theme: theme, mousePos: mousePos)

        // 8. Foreground Cat Paws
        drawPaws(
            in: &ctx,
            skin: skin,
            mood: mood,
            mousePos: mousePos,
            time: t
        )

        // 9. Mood particles (zZz / Hearts / Fever sparks)
        if mood == .sleeping {
            drawSleepingZzz(in: &ctx, origin: CGPoint(x: headCX + 46, y: headCY - 22), time: t)
        } else if mood == .happy {
            drawHappyHearts(in: &ctx, origin: CGPoint(x: headCX, y: headCY - 44), time: t)
        }
    }

    private func drawFeverAura(in ctx: inout GraphicsContext, center: CGPoint, time t: Double) {
        let pulse = 1.0 + sin(t * 14.0) * 0.08
        let r = 82.0 * pulse
        let rect = CGRect(x: center.x - r, y: center.y - r * 0.85, width: r * 2, height: r * 1.7)
        let gradient = Gradient(colors: [
            Color.orange.opacity(0.45),
            Color.red.opacity(0.18),
            Color.clear
        ])
        ctx.fill(
            Path(ellipseIn: rect),
            with: .radialGradient(gradient, center: center, startRadius: 15, endRadius: r)
        )

        // Floating sparks
        for i in 0..<7 {
            let phase = (t * 2.2 + Double(i) * 0.43).truncatingRemainder(dividingBy: 1.0)
            let angle = Double(i) * 0.92 + sin(t * 3.0 + Double(i)) * 0.3
            let sx = center.x + cos(angle) * (54 + phase * 24)
            let sy = center.y + 18 - phase * 92
            let sparkSize = (1.0 - phase) * 5.0
            let sparkRect = CGRect(x: sx - sparkSize / 2, y: sy - sparkSize / 2, width: sparkSize, height: sparkSize)
            ctx.fill(Path(ellipseIn: sparkRect), with: .color(Color.yellow.opacity((1.0 - phase) * 0.9)))
        }
    }

    private func drawTail(in ctx: inout GraphicsContext, skin: CatSkin, time t: Double, mood: PetMood) {
        let speed = mood == .fever ? 9.0 : (mood == .typing ? 5.2 : (mood == .sleeping ? 1.2 : 2.6))
        let sway = sin(t * speed) * (mood == .sleeping ? 4.0 : 12.0)

        var tail = Path()
        tail.move(to: CGPoint(x: 108, y: 152))
        tail.addCurve(
            to: CGPoint(x: 64 + sway * 0.6, y: 102 + abs(sway) * 0.25),
            control1: CGPoint(x: 70, y: 156),
            control2: CGPoint(x: 56 + sway, y: 132)
        )

        ctx.stroke(
            tail,
            with: .color(skin.outlineColor),
            style: StrokeStyle(lineWidth: 16, lineCap: .round)
        )
        ctx.stroke(
            tail,
            with: .color(skin.bodyColor),
            style: StrokeStyle(lineWidth: 11, lineCap: .round)
        )
    }

    private func drawCatBodyAndHead(
        in ctx: inout GraphicsContext,
        skin: CatSkin,
        mood: PetMood,
        headCenter: CGPoint,
        time t: Double
    ) {
        let cx = headCenter.x
        let cy = headCenter.y

        // Plump body behind desk
        let bodyRect = CGRect(x: cx - 64, y: cy + 16, width: 128, height: 84)
        let bodyPath = Path(roundedRect: bodyRect, cornerRadius: 46)
        ctx.fill(bodyPath, with: .color(skin.bodyColor))

        // Belly highlight
        let bellyRect = CGRect(x: cx - 34, y: cy + 36, width: 68, height: 50)
        ctx.fill(Path(ellipseIn: bellyRect), with: .color(skin.bellyColor.opacity(0.85)))

        ctx.stroke(bodyPath, with: .color(skin.outlineColor), lineWidth: 2.6)

        // Ears (with gentle twitch)
        let earTwitch = (sin(t * 2.1) > 0.96) ? 3.5 : 0.0
        drawEar(in: &ctx, baseLeft: CGPoint(x: cx - 44, y: cy - 14), tip: CGPoint(x: cx - 48 - earTwitch, y: cy - 54), baseRight: CGPoint(x: cx - 12, y: cy - 32), skin: skin)
        drawEar(in: &ctx, baseLeft: CGPoint(x: cx + 12, y: cy - 32), tip: CGPoint(x: cx + 48 + earTwitch, y: cy - 54), baseRight: CGPoint(x: cx + 44, y: cy - 14), skin: skin)

        // Head base (cute wide plump cat oval)
        let headRect = CGRect(x: cx - 53, y: cy - 39, width: 106, height: 82)
        let headPath = Path(ellipseIn: headRect)
        ctx.fill(headPath, with: .color(skin.bodyColor))

        // Skin-specific coat patterns clipped inside head
        var clipped = ctx
        clipped.clip(to: headPath)

        // Soft bottom chin shadow
        let chinShade = Path(ellipseIn: CGRect(x: cx - 55, y: cy + 20, width: 110, height: 34))
        clipped.fill(chinShade, with: .color(skin.shadeColor.opacity(0.35)))

        switch skin {
        case .kuro:
            // Sleek highlight arc on top-left
            var sheen = Path()
            sheen.addArc(center: CGPoint(x: cx - 10, y: cy - 12), radius: 34, startAngle: .degrees(200), endAngle: .degrees(265), clockwise: false)
            clipped.stroke(sheen, with: .color(.white.opacity(0.14)), style: StrokeStyle(lineWidth: 5, lineCap: .round))

        case .orange:
            // Classic forehead tabby stripes
            for dx in [-10.0, 0.0, 10.0] {
                let stripe = Path(roundedRect: CGRect(x: cx + dx - 2.5, y: cy - 41, width: 5, height: dx == 0 ? 18 : 14), cornerRadius: 2.5)
                clipped.fill(stripe, with: .color(skin.shadeColor.opacity(0.85)))
            }

        case .calico:
            // Asymmetric orange & charcoal patches
            let orangePatch = Path(ellipseIn: CGRect(x: cx - 58, y: cy - 46, width: 56, height: 48))
            clipped.fill(orangePatch, with: .color(Color(red: 0.93, green: 0.56, blue: 0.22)))
            let darkPatch = Path(ellipseIn: CGRect(x: cx + 10, y: cy - 46, width: 52, height: 44))
            clipped.fill(darkPatch, with: .color(Color(red: 0.20, green: 0.20, blue: 0.24)))

        case .white:
            break
        }

        // Head outline
        ctx.stroke(headPath, with: .color(skin.outlineColor), lineWidth: 2.6)

        // Rosy cheeks
        let cheekAlpha = (mood == .happy || mood == .fever) ? 0.55 : (skin == .white ? 0.35 : 0.22)
        ctx.fill(Path(ellipseIn: CGRect(x: cx - 39, y: cy + 9, width: 14, height: 8)), with: .color(Color.pink.opacity(cheekAlpha)))
        ctx.fill(Path(ellipseIn: CGRect(x: cx + 25, y: cy + 9, width: 14, height: 8)), with: .color(Color.pink.opacity(cheekAlpha)))

        // Eyes
        drawEyes(in: &ctx, skin: skin, mood: mood, headCenter: headCenter, time: t)

        // Nose & :3 mouth
        var nose = Path()
        nose.move(to: CGPoint(x: cx - 4, y: cy + 11))
        nose.addLine(to: CGPoint(x: cx + 4, y: cy + 11))
        nose.addLine(to: CGPoint(x: cx, y: cy + 15.5))
        nose.closeSubpath()
        ctx.fill(nose, with: .color(skin == .kuro ? Color(red: 0.92, green: 0.56, blue: 0.64) : Color(red: 0.90, green: 0.45, blue: 0.52)))

        let mouthColor = skin == .kuro ? Color.white.opacity(0.75) : skin.outlineColor
        if mood == .fever {
            // Excited open mouth
            let openMouth = Path(ellipseIn: CGRect(x: cx - 5.5, y: cy + 16, width: 11, height: 8))
            ctx.fill(openMouth, with: .color(Color(red: 0.90, green: 0.38, blue: 0.48)))
            ctx.stroke(openMouth, with: .color(mouthColor), lineWidth: 1.5)
        } else {
            var mouth = Path()
            mouth.move(to: CGPoint(x: cx - 9, y: cy + 18))
            mouth.addQuadCurve(to: CGPoint(x: cx, y: cy + 16.5), control: CGPoint(x: cx - 4.5, y: cy + 23))
            mouth.addQuadCurve(to: CGPoint(x: cx + 9, y: cy + 18), control: CGPoint(x: cx + 4.5, y: cy + 23))
            ctx.stroke(mouth, with: .color(mouthColor), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
        }

        // Whiskers
        let whiskerColor = skin == .kuro ? Color.white.opacity(0.35) : skin.outlineColor.opacity(0.45)
        for side in [-1.0, 1.0] {
            for (idx, dy) in [-3.0, 3.0, 9.0].enumerated() {
                var w = Path()
                w.move(to: CGPoint(x: cx + side * 37, y: cy + 7 + dy * 0.7))
                w.addLine(to: CGPoint(x: cx + side * 56, y: cy + 5 + dy + Double(idx - 1) * 1.4))
                ctx.stroke(w, with: .color(whiskerColor), style: StrokeStyle(lineWidth: 1.3, lineCap: .round))
            }
        }
    }

    private func drawEar(
        in ctx: inout GraphicsContext,
        baseLeft: CGPoint,
        tip: CGPoint,
        baseRight: CGPoint,
        skin: CatSkin
    ) {
        var outer = Path()
        outer.move(to: baseLeft)
        outer.addQuadCurve(to: tip, control: CGPoint(x: (baseLeft.x + tip.x) * 0.5, y: (baseLeft.y + tip.y) * 0.5 - 3))
        outer.addQuadCurve(to: baseRight, control: CGPoint(x: (baseRight.x + tip.x) * 0.5, y: (baseRight.y + tip.y) * 0.5 - 3))
        outer.closeSubpath()

        ctx.fill(outer, with: .color(skin.bodyColor))
        ctx.stroke(outer, with: .color(skin.outlineColor), style: StrokeStyle(lineWidth: 2.5, lineJoin: .round))

        // Inner pink ear
        let centerX = (baseLeft.x + tip.x + baseRight.x) / 3.0
        let centerY = (baseLeft.y + tip.y + baseRight.y) / 3.0
        func shrink(_ p: CGPoint) -> CGPoint {
            CGPoint(x: centerX + (p.x - centerX) * 0.55, y: centerY + (p.y - centerY) * 0.55)
        }
        var inner = Path()
        inner.move(to: shrink(baseLeft))
        inner.addLine(to: shrink(tip))
        inner.addLine(to: shrink(baseRight))
        inner.closeSubpath()
        ctx.fill(inner, with: .color(skin.innerEarColor))
    }

    private func drawEyes(
        in ctx: inout GraphicsContext,
        skin: CatSkin,
        mood: PetMood,
        headCenter: CGPoint,
        time t: Double
    ) {
        let leftEye = CGPoint(x: headCenter.x - 20, y: headCenter.y + 1)
        let rightEye = CGPoint(x: headCenter.x + 20, y: headCenter.y + 1)
        let lineColor = skin == .kuro ? Color.white.opacity(0.88) : skin.outlineColor

        // Blink every ~3.8s
        let blinkCycle = t.truncatingRemainder(dividingBy: 3.8)
        let isBlinking = blinkCycle > 3.66

        if mood == .sleeping {
            for pt in [leftEye, rightEye] {
                var arc = Path()
                arc.move(to: CGPoint(x: pt.x - 9, y: pt.y))
                arc.addQuadCurve(to: CGPoint(x: pt.x + 9, y: pt.y), control: CGPoint(x: pt.x, y: pt.y + 7))
                ctx.stroke(arc, with: .color(lineColor), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            }
            return
        }

        if mood == .happy {
            for pt in [leftEye, rightEye] {
                var arc = Path()
                arc.move(to: CGPoint(x: pt.x - 9, y: pt.y + 3))
                arc.addQuadCurve(to: CGPoint(x: pt.x + 9, y: pt.y + 3), control: CGPoint(x: pt.x, y: pt.y - 8))
                ctx.stroke(arc, with: .color(lineColor), style: StrokeStyle(lineWidth: 2.6, lineCap: .round))
            }
            return
        }

        if isBlinking {
            for pt in [leftEye, rightEye] {
                var line = Path()
                line.move(to: CGPoint(x: pt.x - 8, y: pt.y + 1))
                line.addLine(to: CGPoint(x: pt.x + 8, y: pt.y + 1))
                ctx.stroke(line, with: .color(lineColor), style: StrokeStyle(lineWidth: 2.4, lineCap: .round))
            }
            return
        }

        // Gaze offset toward user's mouse cursor (mirrored X because cat faces viewer)
        let gazeX = (0.5 - store.mouseNormalized.x) * 4.5
        let gazeY = (store.mouseNormalized.y - 0.5) * 3.0

        for pt in [leftEye, rightEye] {
            let irisRect = CGRect(x: pt.x - 9.5, y: pt.y - 10.5, width: 19, height: 21)
            let irisColor = mood == .fever ? Color(red: 1.0, green: 0.55, blue: 0.14) : skin.eyeColor
            ctx.fill(Path(ellipseIn: irisRect), with: .color(irisColor))
            ctx.stroke(Path(ellipseIn: irisRect), with: .color(skin.outlineColor), lineWidth: 1.6)

            // Pupil
            let pupilW: Double = mood == .fever ? 9.5 : 11.0
            let pupilH: Double = mood == .fever ? 13.0 : 14.5
            let pupilRect = CGRect(
                x: pt.x - pupilW / 2 + gazeX,
                y: pt.y - pupilH / 2 + gazeY,
                width: pupilW,
                height: pupilH
            )
            ctx.fill(Path(ellipseIn: pupilRect), with: .color(Color(red: 0.06, green: 0.06, blue: 0.09)))

            // Glossy catchlights
            let catchBig = CGRect(x: pt.x - 4.5 + gazeX * 0.4, y: pt.y - 6.5 + gazeY * 0.4, width: 4.8, height: 4.8)
            ctx.fill(Path(ellipseIn: catchBig), with: .color(.white))
            let catchSmall = CGRect(x: pt.x + 2.5 + gazeX * 0.4, y: pt.y + 2.0 + gazeY * 0.4, width: 2.4, height: 2.4)
            ctx.fill(Path(ellipseIn: catchSmall), with: .color(.white.opacity(0.85)))
        }
    }

    private func drawAccessory(
        in ctx: inout GraphicsContext,
        accessory: PetAccessory,
        headCenter: CGPoint,
        time t: Double
    ) {
        let cx = headCenter.x
        let cy = headCenter.y

        switch accessory {
        case .none:
            break

        case .bowTie:
            let y = cy + 40
            var leftWing = Path()
            leftWing.move(to: CGPoint(x: cx, y: y))
            leftWing.addLine(to: CGPoint(x: cx - 15, y: y - 7))
            leftWing.addLine(to: CGPoint(x: cx - 15, y: y + 7))
            leftWing.closeSubpath()

            var rightWing = Path()
            rightWing.move(to: CGPoint(x: cx, y: y))
            rightWing.addLine(to: CGPoint(x: cx + 15, y: y - 7))
            rightWing.addLine(to: CGPoint(x: cx + 15, y: y + 7))
            rightWing.closeSubpath()

            ctx.fill(leftWing, with: .color(Color(red: 0.92, green: 0.22, blue: 0.30)))
            ctx.fill(rightWing, with: .color(Color(red: 0.92, green: 0.22, blue: 0.30)))
            ctx.stroke(leftWing, with: .color(.black.opacity(0.7)), lineWidth: 1.4)
            ctx.stroke(rightWing, with: .color(.black.opacity(0.7)), lineWidth: 1.4)
            ctx.fill(Path(ellipseIn: CGRect(x: cx - 4, y: y - 4, width: 8, height: 8)), with: .color(Color(red: 1.0, green: 0.80, blue: 0.25)))

        case .sunglasses:
            let y = cy - 6
            let leftLens = Path(roundedRect: CGRect(x: cx - 36, y: y, width: 31, height: 16), cornerRadius: 4)
            let rightLens = Path(roundedRect: CGRect(x: cx + 5, y: y, width: 31, height: 16), cornerRadius: 4)
            ctx.fill(leftLens, with: .color(Color(red: 0.08, green: 0.09, blue: 0.13)))
            ctx.fill(rightLens, with: .color(Color(red: 0.08, green: 0.09, blue: 0.13)))
            ctx.stroke(leftLens, with: .color(.white.opacity(0.35)), lineWidth: 1.4)
            ctx.stroke(rightLens, with: .color(.white.opacity(0.35)), lineWidth: 1.4)

            // Bridge
            var bridge = Path()
            bridge.move(to: CGPoint(x: cx - 5, y: y + 5))
            bridge.addLine(to: CGPoint(x: cx + 5, y: y + 5))
            ctx.stroke(bridge, with: .color(Color(red: 0.18, green: 0.20, blue: 0.26)), lineWidth: 3)

            // Specular pixel shine
            for offset in [-29.0, 12.0] {
                var shine = Path()
                shine.move(to: CGPoint(x: cx + offset, y: y + 12))
                shine.addLine(to: CGPoint(x: cx + offset + 8, y: y + 3))
                ctx.stroke(shine, with: .color(.white.opacity(0.65)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))
            }

        case .headphones:
            // Headband arch
            var arch = Path()
            arch.addArc(center: CGPoint(x: cx, y: cy + 2), radius: 55, startAngle: .degrees(194), endAngle: .degrees(346), clockwise: false)
            ctx.stroke(arch, with: .color(Color(red: 0.18, green: 0.20, blue: 0.26)), style: StrokeStyle(lineWidth: 7, lineCap: .round))
            ctx.stroke(arch, with: .color(Color.cyan.opacity(0.65)), style: StrokeStyle(lineWidth: 2, lineCap: .round))

            // Earcups with LED glow
            let glow = store.state.keyboardTheme.keyGlow
            let leftCup = Path(roundedRect: CGRect(x: cx - 60, y: cy - 11, width: 14, height: 28), cornerRadius: 6)
            let rightCup = Path(roundedRect: CGRect(x: cx + 46, y: cy - 11, width: 14, height: 28), cornerRadius: 6)
            ctx.fill(leftCup, with: .color(Color(red: 0.16, green: 0.18, blue: 0.24)))
            ctx.fill(rightCup, with: .color(Color(red: 0.16, green: 0.18, blue: 0.24)))
            ctx.stroke(leftCup, with: .color(glow), lineWidth: 2)
            ctx.stroke(rightCup, with: .color(glow), lineWidth: 2)

        case .crown:
            let bob = sin(t * 3.0) * 1.2
            let baseY = cy - 37 + bob
            var crown = Path()
            crown.move(to: CGPoint(x: cx - 17, y: baseY))
            crown.addLine(to: CGPoint(x: cx - 20, y: baseY - 17))
            crown.addLine(to: CGPoint(x: cx - 8, y: baseY - 9))
            crown.addLine(to: CGPoint(x: cx, y: baseY - 22))
            crown.addLine(to: CGPoint(x: cx + 8, y: baseY - 9))
            crown.addLine(to: CGPoint(x: cx + 20, y: baseY - 17))
            crown.addLine(to: CGPoint(x: cx + 17, y: baseY))
            crown.closeSubpath()

            ctx.fill(crown, with: .color(Color(red: 1.0, green: 0.82, blue: 0.22)))
            ctx.stroke(crown, with: .color(Color(red: 0.65, green: 0.44, blue: 0.06)), style: StrokeStyle(lineWidth: 1.8, lineJoin: .round))
            ctx.fill(Path(ellipseIn: CGRect(x: cx - 3, y: baseY - 8, width: 6, height: 6)), with: .color(.red))
        }
    }

    private func drawDesk(in ctx: inout GraphicsContext, theme: KeyboardTheme, isFever: Bool, time t: Double) {
        // Soft drop shadow
        let shadowRect = CGRect(x: 16, y: 218, width: 288, height: 22)
        ctx.fill(Path(ellipseIn: shadowRect), with: .color(.black.opacity(0.28)))

        // 2.5D tabletop trapezoid
        var topSurface = Path()
        topSurface.move(to: CGPoint(x: 26, y: 152))
        topSurface.addLine(to: CGPoint(x: 294, y: 152))
        topSurface.addLine(to: CGPoint(x: 310, y: 220))
        topSurface.addLine(to: CGPoint(x: 10, y: 220))
        topSurface.closeSubpath()

        ctx.fill(topSurface, with: .color(theme.deskTop))
        ctx.stroke(topSurface, with: .color(.black.opacity(0.32)), lineWidth: 1.6)

        // Front 3D thickness lip
        let lipRect = CGRect(x: 10, y: 219, width: 300, height: 11)
        let lipPath = Path(roundedRect: lipRect, cornerRadius: 5)
        ctx.fill(lipPath, with: .color(theme.deskLip))

        // Subtle glowing edge strip on desk front
        let stripGlow = isFever ? Color.orange.opacity(0.7 + sin(t * 16.0) * 0.25) : theme.keyGlow.opacity(0.35)
        var strip = Path()
        strip.move(to: CGPoint(x: 22, y: 220))
        strip.addLine(to: CGPoint(x: 298, y: 220))
        ctx.stroke(strip, with: .color(stripGlow), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
    }

    private func drawKeyboard(
        in ctx: inout GraphicsContext,
        theme: KeyboardTheme,
        now: Date,
        isFever: Bool,
        time t: Double
    ) {
        // Keyboard 2.5D housing on center-right of desk (cat's left-hand side),
        // rotated 180° so the keyboard faces the cat (spacebar at top near cat, number row at bottom near viewer).
        var board = Path()
        board.move(to: CGPoint(x: 112, y: 159))
        board.addLine(to: CGPoint(x: 280, y: 159))
        board.addLine(to: CGPoint(x: 292, y: 211))
        board.addLine(to: CGPoint(x: 106, y: 211))
        board.closeSubpath()

        ctx.fill(board, with: .color(theme.boardCase))
        ctx.stroke(board, with: .color(.black.opacity(0.38)), lineWidth: 1.4)

        // Underglow line at keyboard bottom edge (facing viewer)
        let underglow = isFever
            ? Color(hue: (t * 0.35).truncatingRemainder(dividingBy: 1.0), saturation: 0.9, brightness: 1.0)
            : theme.keyGlow
        var glowLine = Path()
        glowLine.move(to: CGPoint(x: 110, y: 211.5))
        glowLine.addLine(to: CGPoint(x: 288, y: 211.5))
        ctx.stroke(glowLine, with: .color(underglow.opacity(0.75)), style: StrokeStyle(lineWidth: 2.2, lineCap: .round))

        let activeColor = isFever ? Color.orange : theme.keyGlow

        // Top row (closest to cat): Spacebar + flanking modifier keycaps
        let spaceLit = store.spacebarPressedUntil > now
        let topY = 163.2
        let spaceRect = CGRect(x: 158, y: topY + (spaceLit ? 1.4 : 0.0), width: 76, height: 6.6)
        ctx.fill(Path(roundedRect: spaceRect, cornerRadius: 2.0), with: .color(spaceLit ? activeColor : theme.keycap))

        // Flanking modifier caps beside spacebar (left & right)
        for modRect in [
            CGRect(x: 116, y: topY, width: 18, height: 6.6),
            CGRect(x: 137, y: topY, width: 18, height: 6.6),
            CGRect(x: 237, y: topY, width: 18, height: 6.6),
            CGRect(x: 258, y: topY, width: 18, height: 6.6)
        ] {
            ctx.fill(Path(roundedRect: modRect, cornerRadius: 1.6), with: .color(theme.keycap))
        }

        // 4 letter/number rows below spacebar, flipped top-to-bottom & mirrored left-to-right to face the cat:
        // visualRow 0 (just below spacebar) = logical row 3 (ZXCV)
        // visualRow 1 = logical row 2 (ASDF)
        // visualRow 2 = logical row 1 (QWERTY)
        // visualRow 3 (bottom edge, farthest from cat) = logical row 0 (1234567890)
        let rows = 4
        let cols = 12
        for visualRow in 0..<rows {
            let logicalRow = (rows - 1) - visualRow
            let rowProgress = Double(visualRow + 1) / Double(rows + 1)
            let y = 172.2 + Double(visualRow) * 9.0
            let leftX = 115.0 - rowProgress * 5.5
            let rightX = 277.0 + rowProgress * 10.5
            let totalW = rightX - leftX
            let gap = 2.0
            let keyW = (totalW - gap * Double(cols - 1)) / Double(cols)

            for visualCol in 0..<cols {
                // Mirror columns so cat's left hand (viewer's right) presses col 0..5
                let logicalCol = (cols - 1) - visualCol
                let idx = logicalRow * 12 + logicalCol
                let isLit = (store.activeKeys[idx] ?? .distantPast) > now
                let kx = leftX + Double(visualCol) * (keyW + gap)
                let ky = y + (isLit ? 1.4 : 0.0)
                let keyRect = CGRect(x: kx, y: ky, width: keyW, height: 6.6)
                let keyPath = Path(roundedRect: keyRect, cornerRadius: 1.6)

                ctx.fill(keyPath, with: .color(isLit ? activeColor : theme.keycap))
            }
        }
    }

    private func computeMiniMousePosition() -> CGPoint {
        // Mousepad on LEFT side of desk (cat's right hand).
        // Mirrored in both X and Y because the cat faces us:
        // moving cursor right -> cat's right paw moves left; moving cursor up -> cat's paw reaches forward (down).
        let padMinX = 36.0
        let padMaxX = 82.0
        let padMinY = 173.0
        let padMaxY = 198.0
        let mx = padMinX + (1.0 - store.mouseNormalized.x) * (padMaxX - padMinX)
        let my = padMinY + (1.0 - store.mouseNormalized.y) * (padMaxY - padMinY)
        return CGPoint(x: mx, y: my)
    }

    private func drawMouseAndPad(in ctx: inout GraphicsContext, theme: KeyboardTheme, mousePos: CGPoint) {
        // 2.5D Mousepad on LEFT side of desk (cat's right hand)
        var pad = Path()
        pad.move(to: CGPoint(x: 32, y: 161))
        pad.addLine(to: CGPoint(x: 98, y: 161))
        pad.addLine(to: CGPoint(x: 94, y: 211))
        pad.addLine(to: CGPoint(x: 20, y: 211))
        pad.closeSubpath()

        ctx.fill(pad, with: .color(theme.mousePad))
        ctx.stroke(pad, with: .color(theme.keyGlow.opacity(0.28)), lineWidth: 1.2)

        // Mouse shadow
        ctx.fill(
            Path(ellipseIn: CGRect(x: mousePos.x - 13, y: mousePos.y - 3, width: 26, height: 18)),
            with: .color(.black.opacity(0.32))
        )

        // Mini mouse body pointing DOWNWARD (away from cat toward viewer)
        let mouseRect = CGRect(x: mousePos.x - 12, y: mousePos.y - 10, width: 24, height: 22)
        let mousePath = Path(roundedRect: mouseRect, cornerRadius: 10)
        ctx.fill(mousePath, with: .color(theme.mouseBody))
        ctx.stroke(mousePath, with: .color(.black.opacity(0.45)), lineWidth: 1.3)

        // Front buttons face DOWN (away from cat):
        // Cat's right-hand index finger (Left Click) is on the inner/keyboard side (viewer's RIGHT half of mouse).
        // Cat's middle finger (Right Click) is on the outer side (viewer's LEFT half of mouse).
        if store.leftMouseDown {
            let leftBtn = Path(roundedRect: CGRect(x: mousePos.x + 0.5, y: mousePos.y + 1, width: 10, height: 10), cornerRadius: 4)
            ctx.fill(leftBtn, with: .color(theme.keyGlow))
        }
        if store.rightMouseDown {
            let rightBtn = Path(roundedRect: CGRect(x: mousePos.x - 10.5, y: mousePos.y + 1, width: 10, height: 10), cornerRadius: 4)
            ctx.fill(rightBtn, with: .color(theme.keyGlow))
        }

        // Scroll wheel at bottom front between the two buttons
        let wheel = Path(roundedRect: CGRect(x: mousePos.x - 1.5, y: mousePos.y + 3, width: 3, height: 6), cornerRadius: 1.5)
        ctx.fill(wheel, with: .color(theme.keyGlow.opacity(0.85)))
    }

    private func drawPaws(
        in ctx: inout GraphicsContext,
        skin: CatSkin,
        mood: PetMood,
        mousePos: CGPoint,
        time t: Double
    ) {
        if mood == .sleeping {
            // Both paws tucked softly on desk rim
            drawSinglePaw(in: &ctx, center: CGPoint(x: 132, y: 158), skin: skin, isDown: true, showPads: false)
            drawSinglePaw(in: &ctx, center: CGPoint(x: 200, y: 158), skin: skin, isDown: true, showPads: false)
            return
        }

        let idleBob = sin(t * 3.0) * 2.0

        // Helper mapping logical keyboard (colFraction 0..1, rowFraction 0..1) -> rotated desk coordinates
        func keyboardPoint(colFrac: Double, rowFrac: Double) -> CGPoint {
            let mirroredX = 1.0 - colFrac
            let x = 118.0 + mirroredX * 160.0
            let y = 166.0 + rowFrac * 34.0
            return CGPoint(x: x, y: y)
        }

        // CAT'S LEFT PAW (Viewer's RIGHT side -> right half of keyboard, WASD/QWER side)
        let leftTarget = keyboardPoint(colFrac: store.leftPawCol, rowFrac: store.leftPawRow)
        let leftPos = store.leftPawDown
            ? leftTarget
            : CGPoint(x: 222, y: 147 + idleBob)

        if store.leftPawDown {
            drawTapRing(in: &ctx, center: CGPoint(x: leftPos.x, y: leftPos.y + 6), color: store.state.keyboardTheme.keyGlow)
        }
        drawSinglePaw(in: &ctx, center: leftPos, skin: skin, isDown: store.leftPawDown, showPads: !store.leftPawDown)

        // CAT'S RIGHT PAW (Viewer's LEFT side -> switches seamlessly between Mouse on left & left half of keyboard!)
        if store.isRightPawOnMouse {
            let pressOffset = (store.leftMouseDown || store.rightMouseDown) ? 3.0 : 0.0
            // Grips the rounded palm back of the mouse from the cat's side (slightly above center)
            let pawPos = CGPoint(x: mousePos.x + 2, y: mousePos.y - 6 + pressOffset)
            drawSinglePaw(in: &ctx, center: pawPos, skin: skin, isDown: true, showPads: false)
        } else {
            let rightTarget = keyboardPoint(colFrac: store.rightPawCol, rowFrac: store.rightPawRow)
            let rightPos = store.rightPawDown
                ? rightTarget
                : CGPoint(x: 118, y: 147 - idleBob)

            if store.rightPawDown {
                drawTapRing(in: &ctx, center: CGPoint(x: rightPos.x, y: rightPos.y + 6), color: store.state.keyboardTheme.keyGlow)
            }
            drawSinglePaw(in: &ctx, center: rightPos, skin: skin, isDown: store.rightPawDown, showPads: !store.rightPawDown)
        }
    }

    private func drawSinglePaw(
        in ctx: inout GraphicsContext,
        center: CGPoint,
        skin: CatSkin,
        isDown: Bool,
        showPads: Bool
    ) {
        let w: Double = isDown ? 30 : 28
        let h: Double = isDown ? 21 : 24
        let rect = CGRect(x: center.x - w / 2, y: center.y - h / 2, width: w, height: h)
        let pawPath = Path(roundedRect: rect, cornerRadius: 12)

        // Shadow under paw
        ctx.fill(
            Path(ellipseIn: CGRect(x: center.x - w * 0.45, y: center.y + h * 0.25, width: w * 0.9, height: 8)),
            with: .color(.black.opacity(0.24))
        )

        ctx.fill(pawPath, with: .color(skin.bodyColor))
        ctx.stroke(pawPath, with: .color(skin.outlineColor), lineWidth: 2.2)

        if showPads {
            // Cute pink toe beans!
            let mainPad = Path(ellipseIn: CGRect(x: center.x - 5.5, y: center.y + 0.5, width: 11, height: 7.5))
            ctx.fill(mainPad, with: .color(skin.pawPadColor))
            for dx in [-6.5, 0.0, 6.5] {
                let dy = dx == 0 ? -5.5 : -3.5
                let bean = Path(ellipseIn: CGRect(x: center.x + dx - 2.3, y: center.y + dy - 2.3, width: 4.6, height: 4.6))
                ctx.fill(bean, with: .color(skin.pawPadColor))
            }
        }
    }

    private func drawTapRing(in ctx: inout GraphicsContext, center: CGPoint, color: Color) {
        let ring = Path(ellipseIn: CGRect(x: center.x - 18, y: center.y - 7, width: 36, height: 14))
        ctx.stroke(ring, with: .color(color.opacity(0.65)), lineWidth: 2.0)
    }

    private func drawSleepingZzz(in ctx: inout GraphicsContext, origin: CGPoint, time t: Double) {
        for i in 0..<3 {
            let phase = (t * 0.45 + Double(i) * 0.33).truncatingRemainder(dividingBy: 1.0)
            let x = origin.x + phase * 22.0 + sin(phase * 6.0) * 4.0
            let y = origin.y - phase * 38.0
            let alpha = sin(phase * .pi)
            let size = 10.0 + phase * 6.0
            let text = Text("z")
                .font(.system(size: size, weight: .bold, design: .rounded))
                .foregroundStyle(Color.white.opacity(alpha * 0.9))
            ctx.draw(text, at: CGPoint(x: x, y: y))
        }
    }

    private func drawHappyHearts(in ctx: inout GraphicsContext, origin: CGPoint, time t: Double) {
        for i in 0..<3 {
            let phase = (t * 0.85 + Double(i) * 0.33).truncatingRemainder(dividingBy: 1.0)
            let spread = Double(i - 1) * 24.0
            let x = origin.x + spread + sin(phase * 5.0 + Double(i)) * 5.0
            let y = origin.y - phase * 28.0
            let alpha = sin(phase * .pi)
            let text = Text("♥")
                .font(.system(size: 13 + phase * 4, weight: .bold))
                .foregroundStyle(Color.pink.opacity(alpha))
            ctx.draw(text, at: CGPoint(x: x, y: y))
        }
    }
}
