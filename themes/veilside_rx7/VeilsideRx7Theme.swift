// Copyright (c) 2026 ZEE5Dash Contributors (GPL-3.0-only)
// Veilside Mazda Rx7 v1.0 — Sunset-Orange & Obsidian Widebody Triple-Pod Rotary Cluster (1024x480)
// Pure visual JDM triple-dial (no car/livery text) + high-RPM bi-directional 13B Wankel rotor (ctx.fx.rotorPhase)

import Foundation

// @ninebot-theme
// id: veilside_rx7
// name: Veilside Mazda Rx7
// shortTag: ROTARY
// subtitle: 日落橙黑宽体三联大表 · 高转 13B 三角转子（正转/0功率静止/回收反转）· 动态满刻度 · 七档映射
// author: Waynedotapk & MUSE
// appearance: dark
// brands: all
// screens: all
// tags: racing, mechanical, gear, music
// entry: drawVeilsideRx7Theme
// nitroEntry: drawVeilsideRx7Nitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let rxRad: Double = 0.017453292519943295
private let rxPi: Double = 3.141592653589793

private func rxModeFromGear(_ gear: VehicleGearReading) -> Int {
    if !gear.hasData { return 3 }
    if let raw = gear.rawValue {
        if raw == -3 { return -2 }
        if raw == -2 { return 0 }
        if raw == -1 { return -1 }
        if raw == 0 { return 5 }
        if raw == 1 { return 1 }
        if raw == 2 { return 2 }
        if raw == 3 { return 3 }
        if raw == 4 { return 4 }
        return 3
    }
    let lbl = gear.label
    if lbl == "P" { return -2 }
    if lbl == "H" { return 0 }
    if lbl == "R" { return -1 }
    if lbl == "N" { return 5 }
    if lbl == "1" { return 1 }
    if lbl == "2" { return 2 }
    if lbl == "3" { return 3 }
    if lbl == "4" || lbl == "S" || lbl == "S+" { return 4 }
    return 3
}

private func rxGearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func rxGearColor(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 90.0, 20.0)
}

private func rxLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func rxPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos((deg - 90.0) * rxRad)
}

private func rxPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin((deg - 90.0) * rxRad)
}

private func rxArc(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    if dAbs(a1 - a0) < 0.5 { return }
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0 - 90.0, endDeg: a1 - 90.0, color: col, lineWidth: w, cap: cap)
}

private func rxPoly4(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ col: DashColor) {
    let p = DashPath()
    p.moveTo(x1, y1)
    p.lineTo(x2, y2)
    p.lineTo(x3, y3)
    p.lineTo(x4, y4)
    p.close()
    canvas.fillPath(path: p, color: col)
}

// Reuleaux triangular Wankel rotor with curved convex flanks
private func rxBuildRotorPath(_ cx: Double, _ cy: Double, _ rad: Double, _ rotDeg: Double) -> DashPath {
    let a0 = rotDeg
    let a1 = rotDeg + 120.0
    let a2 = rotDeg + 240.0
    let x0 = rxPtX(cx, rad, a0)
    let y0 = rxPtY(cy, rad, a0)
    let x1 = rxPtX(cx, rad, a1)
    let y1 = rxPtY(cy, rad, a1)
    let x2 = rxPtX(cx, rad, a2)
    let y2 = rxPtY(cy, rad, a2)

    let ctrlR = rad * 0.90
    let c01x = rxPtX(cx, ctrlR, a0 + 60.0)
    let c01y = rxPtY(cy, ctrlR, a0 + 60.0)
    let c12x = rxPtX(cx, ctrlR, a1 + 60.0)
    let c12y = rxPtY(cy, ctrlR, a1 + 60.0)
    let c20x = rxPtX(cx, ctrlR, a2 + 60.0)
    let c20y = rxPtY(cy, ctrlR, a2 + 60.0)

    let p = DashPath()
    p.moveTo(x0, y0)
    p.quadTo(c01x, c01y, x1, y1)
    p.quadTo(c12x, c12y, x2, y2)
    p.quadTo(c20x, c20y, x0, y0)
    p.close()
    return p
}

private func rxDrawRotaryPod(
    canvas: DashCanvas,
    cx: Double,
    cy: Double,
    r: Double,
    kw: Double,
    rotDeg: Double,
    alpha: Double,
    gearCol: DashColor
) {
    let orCol = rgba(255.0, 90.0, 20.0)
    let or2 = rgba(255.0, 146.0, 43.0)
    let regCol = rgba(34.0, 211.0, 238.0)
    let redCol = rgba(255.0, 42.0, 60.0)
    let isRegen = kw < -0.05
    let isZero = dAbs(kw) <= 0.05
    let absKw = dAbs(kw)
    let activeCol = isRegen ? regCol : (isZero ? rgba(100.0, 116.0, 139.0) : gearCol)
    let glowCol = isRegen ? rgba(56.0, 189.0, 248.0) : (isZero ? rgba(148.0, 163.0, 184.0) : gearCol)

    // Bezel + obsidian well
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 7.0, color: rgba(35.0, 39.0, 52.0, alpha))
    canvas.drawArc(cx: cx, cy: cy, radius: r + 7.0, startDeg: 0.0, endDeg: 360.0, color: withAlpha(activeCol, alpha), lineWidth: 2.8, cap: DashLineCap.butt)
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(7.0, 8.0, 12.0, alpha))

    // Power / Regen outer arc (zero at -75 deg; regen CCW -75..-135, drive CW -75..+135)
    let zeroDeg = -75.0
    rxArc(canvas, cx, cy, r - 11.0, -135.0, 135.0, rgba(255.0, 255.0, 255.0, 0.10 * alpha), 10.0, DashLineCap.round)
    rxArc(canvas, cx, cy, r - 11.0, -135.0, zeroDeg, withAlpha(regCol, 0.22 * alpha), 10.0, DashLineCap.butt)
    rxArc(canvas, cx, cy, r - 11.0, 88.0, 135.0, withAlpha(redCol, 0.45 * alpha), 10.0, DashLineCap.butt)
    if isRegen {
        let rf = dClamp(absKw / 3.0, 0.0, 1.0)
        rxArc(canvas, cx, cy, r - 11.0, zeroDeg - rf * 60.0, zeroDeg, withAlpha(regCol, alpha), 10.0, DashLineCap.round)
    } else if !isZero {
        let df = dClamp(kw / 6.0, 0.0, 1.0)
        rxArc(canvas, cx, cy, r - 11.0, zeroDeg, zeroDeg + df * 210.0, withAlpha(activeCol, alpha), 10.0, DashLineCap.round)
    }
    canvas.drawLine(
        x1: rxPtX(cx, r - 20.0, zeroDeg), y1: rxPtY(cy, r - 20.0, zeroDeg),
        x2: rxPtX(cx, r - 2.0, zeroDeg), y2: rxPtY(cy, r - 2.0, zeroDeg),
        color: rgba(255.0, 255.0, 255.0, alpha), width: 3.0, cap: DashLineCap.butt
    )

    // Epitrochoid 2-lobe Wankel housing outline
    let rad = 102.0
    let housing = DashPath()
    var hi = 0
    while hi <= 36 {
        let th = (toDouble(hi) / 36.0) * 2.0 * rxPi
        let hx = cx + (rad * 1.07) * dCos(th) + (rad * 0.11) * dCos(3.0 * th)
        let hy = cy + (rad * 1.07) * dSin(th) + (rad * 0.11) * dSin(3.0 * th)
        if hi == 0 { housing.moveTo(hx, hy) } else { housing.lineTo(hx, hy) }
        hi = hi + 1
    }
    housing.close()
    canvas.fillPath(path: housing, color: rgba(255.0, 255.0, 255.0, 0.03 * alpha))
    canvas.strokePath(path: housing, color: withAlpha(activeCol, 0.38 * alpha), lineWidth: 2.2, cap: DashLineCap.round, join: DashLineJoin.round)

    // High-RPM motion blur ghost rotors & glowing apex sweep arcs (intensity scales with |kW|)
    if !isZero {
        let dir = isRegen ? -1.0 : 1.0
        let intensity = dClamp(absKw / 5.5, 0.0, 1.0)
        let trailSpan = 12.0 + intensity * 32.0
        let g2 = rxBuildRotorPath(cx, cy, rad, rotDeg - dir * trailSpan * 0.65)
        let g1 = rxBuildRotorPath(cx, cy, rad, rotDeg - dir * trailSpan * 0.32)
        canvas.strokePath(path: g2, color: withAlpha(glowCol, 0.16 * intensity * alpha), lineWidth: 2.5, cap: DashLineCap.round, join: DashLineJoin.round)
        canvas.strokePath(path: g1, color: withAlpha(glowCol, 0.32 * intensity * alpha), lineWidth: 3.2, cap: DashLineCap.round, join: DashLineJoin.round)
        let streakLen = 16.0 + intensity * 44.0
        var si = 0
        while si < 3 {
            let aHead = toDouble(si) * 120.0 + rotDeg
            let aTail = aHead - dir * streakLen
            let sMin = dir > 0.0 ? aTail : aHead
            let sMax = dir > 0.0 ? aHead : aTail
            rxArc(canvas, cx, cy, rad, sMin, sMax, withAlpha(glowCol, (0.45 + 0.45 * intensity) * alpha), 3.2 + intensity * 2.5, DashLineCap.round)
            si = si + 1
        }
    }

    // Main curved Reuleaux Wankel Rotor
    let mainRotor = rxBuildRotorPath(cx, cy, rad, rotDeg)
    canvas.fillPath(path: mainRotor, color: withAlpha(activeCol, (isZero ? 0.09 : 0.22) * alpha))
    canvas.strokePath(path: mainRotor, color: withAlpha(glowCol, alpha), lineWidth: 4.2, cap: DashLineCap.round, join: DashLineJoin.round)

    // 12-tooth inner eccentric phaser ring spinning at 3x eccentric shaft ratio
    let gearAng = rotDeg * 3.0
    var gi = 0
    while gi < 12 {
        let dg = gearAng + toDouble(gi) * 30.0
        canvas.drawLine(
            x1: rxPtX(cx, 62.0, dg), y1: rxPtY(cy, 62.0, dg),
            x2: rxPtX(cx, 71.0, dg), y2: rxPtY(cy, 71.0, dg),
            color: withAlpha(glowCol, 0.55 * alpha), width: 3.0, cap: DashLineCap.butt
        )
        gi = gi + 1
    }

    // 3 Luminous Apex Seals
    var ai = 0
    while ai < 3 {
        let aDeg = rotDeg + toDouble(ai) * 120.0
        let ax = rxPtX(cx, rad, aDeg)
        let ay = rxPtY(cy, rad, aDeg)
        canvas.fillCircle(cx: ax, cy: ay, radius: 6.5, color: withAlpha(glowCol, alpha))
        canvas.fillCircle(cx: ax, cy: ay, radius: 3.8, color: rgba(255.0, 255.0, 255.0, alpha))
        ai = ai + 1
    }

    // Crisp Dark Center Hub so Numbers Pop at 100% Contrast
    canvas.fillCircle(cx: cx, cy: cy, radius: 58.0, color: rgba(7.0, 9.0, 13.0, 0.92 * alpha))
    canvas.drawArc(cx: cx, cy: cy, radius: 58.0, startDeg: 0.0, endDeg: 360.0, color: withAlpha(activeCol, alpha), lineWidth: 2.2, cap: DashLineCap.butt)
    let kwVal = isRegen ? "-\(fmt1(absKw))" : (isZero ? "0.0" : fmt1(kw))
    canvas.drawText(
        text: kwVal, x: cx, y: cy - 4.0, size: 44.0, weight: DashFontWeight.heavy,
        color: withAlpha(isRegen ? regCol : rgba(255.0, 255.0, 255.0), alpha),
        align: DashTextAlign.center, monoDigits: true
    )
    canvas.drawText(
        text: "kW", x: cx, y: cy + 30.0, size: 16.0, weight: DashFontWeight.heavy,
        color: withAlpha(glowCol, alpha), align: DashTextAlign.center, kern: 1.6
    )

    // Direction Status Pill (DRIVE / IDLE / REGEN)
    let dirLabel = isRegen ? "◀ REGEN" : (isZero ? "IDLE · 0" : "DRIVE ▶")
    canvas.drawPill(rect: DashRect(x: cx - 54.0, y: cy + 84.0, width: 108.0, height: 28.0), fill: rgba(7.0, 9.0, 13.0, 0.92 * alpha), stroke: withAlpha(activeCol, alpha), radius: 14.0)
    canvas.drawText(text: dirLabel, x: cx, y: cy + 99.0, size: 13.0, weight: DashFontWeight.heavy, color: withAlpha(glowCol, alpha), align: DashTextAlign.center, kern: 1.2)
}

private func rxDrawSpeedDial(canvas: DashCanvas, s: TelemetrySnapshot, cx: Double, cy: Double, r: Double, mode: Int, nm: Double, t: Double) {
    let orCol = rgba(255.0, 90.0, 20.0)
    let gearCol = rxGearColor(mode)
    let red = rgba(226.0, 35.0, 26.0)
    let ringCol = rgba(42.0, 47.0, 61.0)
    let tickCol = rgba(255.0, 228.0, 196.0)
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 65 ? 15 : 20)

    canvas.fillCircle(cx: cx + 3.0, cy: cy + 6.0, radius: r + 8.0, color: rgba(0.0, 0.0, 0.0, 0.45))
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 7.0, color: ringCol)
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(8.0, 9.0, 14.0))
    rxArc(canvas, cx, cy, r - 10.0, 81.0, 135.0, rgba(226.0, 35.0, 26.0, 0.92), 7.0, DashLineCap.butt)

    var ti = 0
    while ti <= 20 {
        let dg = -135.0 + toDouble(ti) * 13.5
        let major = ti % 2 == 0
        canvas.drawLine(
            x1: rxPtX(cx, r * (major ? 0.79 : 0.87), dg), y1: rxPtY(cy, r * (major ? 0.79 : 0.87), dg),
            x2: rxPtX(cx, r * 0.955, dg), y2: rxPtY(cy, r * 0.955, dg),
            color: withAlpha(ti >= 16 ? red : tickCol, major ? 0.96 : 0.50), width: major ? 3.0 : 1.4, cap: DashLineCap.butt
        )
        ti = ti + 1
    }

    var nv = 0
    while nv <= maxInt {
        let pct = toDouble(nv) / scaleMax
        let dg = -135.0 + pct * 270.0
        canvas.drawText(
            text: "\(nv)", x: rxPtX(cx, r * 0.64, dg), y: rxPtY(cy, r * 0.64, dg),
            size: maxInt >= 120 ? 18.0 : 21.0, weight: DashFontWeight.heavy,
            color: pct >= 0.80 ? red : tickCol, align: DashTextAlign.center, monoDigits: true
        )
        nv = nv + nStep
    }

    let frac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let ang = -135.0 + frac * 270.0 + nm * 2.2 * dSin(t * 50.0)
    canvas.drawLine(
        x1: rxPtX(cx, -r * 0.16, ang), y1: rxPtY(cy, -r * 0.16, ang),
        x2: rxPtX(cx, r * 0.77, ang), y2: rxPtY(cy, r * 0.77, ang),
        color: gearCol, width: 5.5, cap: DashLineCap.round
    )
    canvas.fillCircle(cx: cx, cy: cy, radius: 12.0, color: ringCol)
    canvas.fillCircle(cx: cx, cy: cy, radius: 5.0, color: rgba(16.0, 18.0, 22.0))

    let lock = rxLockGlyph(mode)
    let mainText = lock != "" ? lock : "\(roundInt(dClamp(s.speedKmh, 0.0, 999.0)))"
    canvas.drawPill(rect: DashRect(x: cx - 77.0, y: cy + 24.0, width: 154.0, height: 80.0), fill: rgba(7.0, 9.0, 13.0, 0.94), stroke: withAlpha(gearCol, 0.90), radius: 14.0)
    canvas.drawText(
        text: mainText, x: cx, y: cy + 65.0, size: 75.0, weight: DashFontWeight.heavy,
        color: lock != "" ? gearCol : rgba(255.0, 255.0, 255.0), align: DashTextAlign.center, monoDigits: true,
        glowColor: withAlpha(gearCol, 0.45)
    )
    canvas.drawText(
        text: lock != "" ? rxGearName(mode) : "KM/H", x: cx, y: cy + 124.0, size: 15.5,
        weight: DashFontWeight.heavy, color: gearCol, align: DashTextAlign.center, kern: 2.6
    )
}

private func rxDrawMusicCard(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, alpha: Double, gearCol: DashColor) {
    let x0 = 26.0
    let y0 = 94.0
    let w = 314.0
    let h = 342.0
    let orCol = rgba(255.0, 90.0, 20.0, alpha)
    let or2 = rgba(255.0, 146.0, 43.0, alpha)
    let white = rgba(252.0, 252.0, 255.0, alpha)
    let sub = rgba(168.0, 180.0, 198.0, alpha)

    canvas.drawPill(rect: DashRect(x: x0, y: y0, width: w, height: h), fill: rgba(17.0, 19.0, 26.0, 0.96 * alpha), stroke: withAlpha(gearCol, alpha), radius: 16.0)
    let asz = 78.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: x0 + 16.0 + asz * 0.5, cy: y0 + 16.0 + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawPill(rect: DashRect(x: x0 + 16.0, y: y0 + 16.0, width: asz, height: asz), fill: rgba(46.0, 20.0, 10.0, alpha), stroke: or2, radius: 10.0)
        canvas.drawText(text: "♪", x: x0 + 16.0 + asz * 0.5, y: y0 + 16.0 + asz * 0.54, size: 32.0, weight: DashFontWeight.heavy, color: or2, align: DashTextAlign.center)
    }
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : s.mediaTitle
    canvas.drawText(text: strWrapLine(titleRaw, 10, 0), x: x0 + 106.0, y: y0 + 40.0, size: 19.0, weight: DashFontWeight.bold, color: white, align: DashTextAlign.left)
    canvas.drawText(text: strWrapLine(s.mediaArtist, 14, 0), x: x0 + 106.0, y: y0 + 68.0, size: 13.5, weight: DashFontWeight.medium, color: sub, align: DashTextAlign.left)

    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.drawPill(rect: DashRect(x: x0 + 106.0, y: y0 + 84.0, width: w - 122.0, height: 5.0), fill: rgba(255.0, 255.0, 255.0, 0.18 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    if prog > 0.01 {
        canvas.drawPill(rect: DashRect(x: x0 + 106.0, y: y0 + 84.0, width: dMax(6.0, (w - 122.0) * prog), height: 5.0), fill: or2, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    }
    canvas.fillRect(rect: DashRect(x: x0 + 16.0, y: y0 + 112.0, width: w - 32.0, height: 1.2), color: rgba(255.0, 255.0, 255.0, 0.16 * alpha))

    let prev = ctx.fx.previousMediaTitle
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.36, 0.0, 1.0))
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 18, 0), x: x0 + 16.0, y: y0 + 144.0, size: 14.0, weight: DashFontWeight.medium, color: withAlpha(sub, 0.70 * alpha), align: DashTextAlign.left)
    }
    let l0 = strWrapLine(lyric, 11, 0)
    let l1 = strWrapLine(lyric, 11, 1)
    if strLen(l0) > 0 {
        canvas.drawText(text: l0, x: x0 + 16.0, y: y0 + 206.0, size: 26.0, weight: DashFontWeight.heavy, color: withAlpha(white, alpha * (0.3 + 0.7 * lFade)), align: DashTextAlign.left, glowColor: withAlpha(gearCol, 0.36 * alpha))
    }
    if strLen(l1) > 0 {
        canvas.drawText(text: l1, x: x0 + 16.0, y: y0 + 250.0, size: 26.0, weight: DashFontWeight.heavy, color: withAlpha(white, 0.94 * alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

private func rxCinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.32, 0.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(9.0, 10.0, 14.0, 0.96 * a))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 138.0, width: 1024.0 * p, height: 8.0), color: rgba(255.0, 90.0, 20.0, 0.96 * a))
    canvas.fillRect(rect: DashRect(x: 1024.0 * (1.0 - p), y: 338.0, width: 1024.0 * p, height: 8.0), color: rgba(255.0, 146.0, 43.0, 0.96 * a))
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 238.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, a), align: DashTextAlign.center, kern: 8.0, glowColor: rgba(255.0, 90.0, 20.0, 0.55 * a))
    canvas.drawText(text: "HIGH-RPM OVERDRIVE", x: 512.0, y: 306.0, size: 19.0, weight: DashFontWeight.bold, color: rgba(255.0, 146.0, 43.0, a), align: DashTextAlign.center, kern: 5.0)
}

public func drawVeilsideRx7Theme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "veilside_rx7", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let mode = rxModeFromGear(ctx.effectiveGear)
    let gearName = rxGearName(mode)
    let gearCol = rxGearColor(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isParkedOrHold = mode == -2 || mode == 0
    let displayKw = isParkedOrHold ? 0.0 : kw
    let rotDeg = ctx.fx.rotorPhase * 360.0
    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)

    let orCol = rgba(255.0, 90.0, 20.0)
    let orDark = rgba(214.0, 62.0, 10.0)
    let or2 = rgba(255.0, 146.0, 43.0)
    let amb = rgba(255.0, 176.0, 32.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(8.0, 9.0, 13.0))
    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()
    canvas.clipRect(rect: work)
    let isoU = dMin(sx, sy)
    let isoDx = (work.width - 1024.0 * isoU) * 0.5
    let isoDy = (work.height - 480.0 * isoU) * 0.5
    let yTop = -isoDy / dMax(0.001, isoU)
    let yBot = 480.0 + isoDy / dMax(0.001, isoU)
    let fullH = yBot - yTop
    canvas.translate(dx: work.minX + isoDx, dy: work.minY + isoDy)
    canvas.scale(sx: isoU, sy: isoU)

    // Pure Sunset-Orange & Obsidian Widebody Sculpted Cockpit (ZERO text branding)
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: 480.0,
        colors: [rgba(20.0, 22.0, 30.0), rgba(6.0, 7.0, 10.0)],
        locations: [0.0, 1.0]
    )
    let slL = (92.0 - 186.0) / 480.0
    let slR = (946.0 - 884.0) / 480.0
    let dLt = slL * yTop
    let dLb = slL * (yBot - 480.0)
    let dRt = slR * yTop
    let dRb = slR * (yBot - 480.0)
    rxPoly4(canvas, 0.0, yTop, 186.0 + dLt, yTop, 92.0 + dLb, yBot, 0.0, yBot, orDark)
    rxPoly4(canvas, 884.0 + dRt, yTop, 1024.0, yTop, 1024.0, yBot, 946.0 + dRb, yBot, orDark)
    canvas.fillRect(rect: DashRect(x: 0.0, y: yTop, width: 1024.0, height: 18.0), color: orCol)
    canvas.fillRect(rect: DashRect(x: 0.0, y: yBot - 16.0, width: 1024.0, height: 16.0), color: orCol)
    canvas.drawLine(x1: 186.0 + dLt, y1: yTop, x2: 92.0 + dLb, y2: yBot, color: rgba(255.0, 192.0, 120.0, 0.80), width: 2.5, cap: DashLineCap.butt)
    canvas.drawLine(x1: 884.0 + dRt, y1: yTop, x2: 946.0 + dRb, y2: yBot, color: rgba(255.0, 192.0, 120.0, 0.80), width: 2.5, cap: DashLineCap.butt)

    // Recessed Carbon Cockpit Shell
    let shell = DashPath()
    shell.moveTo(104.0, 30.0)
    shell.lineTo(920.0, 30.0)
    shell.lineTo(956.0, 450.0)
    shell.lineTo(68.0, 450.0)
    shell.close()
    canvas.fillPath(path: shell, color: rgba(9.0, 11.0, 16.0))
    canvas.strokePath(path: shell, color: withAlpha(orCol, 0.85), lineWidth: 2.2, cap: DashLineCap.butt, join: DashLineJoin.miter)

    // Clean Top Status Bar (Clock | Gear Pill | Voltage)
    canvas.drawText(text: snapshotClockText(s), x: 128.0, y: 60.0, size: 22.0, weight: DashFontWeight.heavy, color: rgba(248.0, 250.0, 252.0), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: "TRIP \(fmt1(s.displayedTripDistanceKm)) km", x: 212.0, y: 60.0, size: 16.0, weight: DashFontWeight.bold, color: rgba(156.0, 163.0, 175.0), align: DashTextAlign.left, monoDigits: true)

    canvas.drawPill(rect: DashRect(x: 412.0, y: 40.0, width: 216.0, height: 42.0), fill: gearCol, stroke: withAlpha(gearCol, 0.9), radius: 21.0)
    canvas.drawText(text: gearName, x: 520.0, y: 62.0, size: strLen(gearName) > 8 ? 18.0 : 22.0, weight: DashFontWeight.heavy, color: (mode == -2 || mode == 0 || mode == 1 || mode == 2 || mode == 5) ? rgba(10.0, 14.0, 22.0) : rgba(255.0, 255.0, 255.0), align: DashTextAlign.center, kern: 2.0)

    var voltStr = "-- V"
    if let v = ctx.battery.voltageVolts { voltStr = "\(fmt1(v)) V" }
    canvas.drawText(text: voltStr, x: 900.0, y: 60.0, size: 21.0, weight: DashFontWeight.heavy, color: amb, align: DashTextAlign.right, monoDigits: true)

    // Left Pod: High-RPM Bi-Directional Wankel Rotary Dial <-> Music Card
    let aDial = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aDial > 0.02 {
        rxDrawRotaryPod(canvas, cx: 186.0, cy: 264.0, r: 148.0, kw: displayKw, rotDeg: rotDeg, alpha: aDial, gearCol: gearCol)
    }
    let aMus = smoothstep(dClamp((musicMix - 0.25) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        rxDrawMusicCard(canvas, ctx, s, alpha: aMus, gearCol: gearCol)
    }

    // Center Pod: Massive Hero Speedometer
    rxDrawSpeedDial(canvas, s, cx: 520.0, cy: 266.0, r: 164.0, mode: mode, nm: nm, t: t)

    // Right Pod: Massive Battery & Range Dial
    let bx = 842.0
    let by = 264.0
    let br = 142.0
    let batPct = ctx.battery.percent ?? 0
    let pctD = ctx.battery.hasData ? dClamp(toDouble(batPct), 0.0, 100.0) : 0.0
    let low = ctx.battery.hasData && batPct <= 20
    let batArcCol = low ? rgba(255.0, 42.0, 60.0) : amb

    canvas.fillCircle(cx: bx, cy: by, radius: br + 7.0, color: rgba(35.0, 39.0, 52.0))
    canvas.drawArc(cx: bx, cy: by, radius: br + 7.0, startDeg: 0.0, endDeg: 360.0, color: gearCol, lineWidth: 2.5, cap: DashLineCap.butt)
    canvas.fillCircle(cx: bx, cy: by, radius: br, color: rgba(7.0, 8.0, 12.0))
    rxArc(canvas, bx, by, br - 12.0, -135.0, 135.0, rgba(255.0, 255.0, 255.0, 0.11), 11.0, DashLineCap.round)
    if pctD > 0.5 {
        rxArc(canvas, bx, by, br - 12.0, -135.0, -135.0 + (pctD / 100.0) * 270.0, batArcCol, 11.0, DashLineCap.round)
    }
    canvas.drawText(text: "BATTERY", x: bx, y: by - 64.0, size: 15.5, weight: DashFontWeight.heavy, color: or2, align: DashTextAlign.center, kern: 2.4)
    let batStr = ctx.battery.hasData ? "\(batPct)%" : "--"
    canvas.drawText(text: batStr, x: bx, y: by - 6.0, size: 58.0, weight: DashFontWeight.heavy, color: low ? rgba(255.0, 64.0, 76.0) : rgba(255.0, 255.0, 255.0), align: DashTextAlign.center, monoDigits: true)
    canvas.fillRect(rect: DashRect(x: bx - 62.0, y: by + 28.0, width: 124.0, height: 1.5), color: rgba(255.0, 255.0, 255.0, 0.18))
    var rngStr = "-- km"
    if let rKm = s.vehicleRangeKm { rngStr = "\(roundInt(rKm)) km" }
    canvas.drawText(text: rngStr, x: bx, y: by + 62.0, size: 34.0, weight: DashFontWeight.heavy, color: amb, align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "EST. RANGE", x: bx, y: by + 98.0, size: 14.0, weight: DashFontWeight.bold, color: rgba(156.0, 163.0, 175.0), align: DashTextAlign.center, kern: 2.0)

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        rxCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawVeilsideRx7Nitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let orCol = rgba(255.0, 90.0, 20.0)
    let redCol = rgba(255.0, 42.0, 60.0)
    let amb = rgba(255.0, 190.0, 80.0)

    canvas.save()
    canvas.clipOutKeepouts()
    let nwW = sp.width - sp.leftInset - sp.rightInset
    let nwH = sp.height - sp.topInset - sp.bottomInset
    let nIsoU = dMin(sx, sy)
    let nIsoDx = (nwW - 1024.0 * nIsoU) * 0.5
    let nIsoDy = (nwH - 480.0 * nIsoU) * 0.5
    let nYTop = -nIsoDy / dMax(0.001, nIsoU)
    let nYBot = 480.0 + nIsoDy / dMax(0.001, nIsoU)
    canvas.clipRect(rect: DashRect(x: sp.leftInset, y: sp.topInset, width: nwW, height: nwH))
    canvas.translate(dx: sp.leftInset + nIsoDx, dy: sp.topInset + nIsoDy)
    canvas.scale(sx: nIsoU, sy: nIsoU)

    // Triple-pod shockwave pulse rings
    var k = 0
    while k < 2 {
        let ph = dRem(nt * 1.25 + toDouble(k) * 0.5, 1.0)
        let ra = nm * (1.0 - ph) * 0.85
        rxArc(canvas, 520.0, 266.0, 172.0 + ph * 42.0, -135.0, 135.0, withAlpha(k == 0 ? orCol : redCol, ra), 5.0, DashLineCap.round)
        rxArc(canvas, 186.0, 264.0, 156.0 + ph * 34.0, -135.0, 135.0, withAlpha(amb, ra * 0.85), 4.0, DashLineCap.round)
        rxArc(canvas, 842.0, 264.0, 150.0 + ph * 34.0, -135.0, 135.0, withAlpha(orCol, ra * 0.80), 4.0, DashLineCap.round)
        k = k + 1
    }
    // Widebody top & bottom heat-streak rails
    var i = 0
    while i < 8 {
        let ph = dRem(nt * 2.4 + hashUnit(i + 4, 11), 1.0)
        let y = i < 4 ? (nYTop + 10.0) : (nYBot - 8.0)
        let x = -180.0 + ph * 1380.0
        canvas.drawLine(x1: dMax(0.0, x), y1: y, x2: dMin(1024.0, x + 160.0), y2: y, color: withAlpha(amb, 0.88 * nm * dSin(rxPi * ph)), width: 4.0, cap: DashLineCap.round)
        i = i + 1
    }
    canvas.restore()
}
