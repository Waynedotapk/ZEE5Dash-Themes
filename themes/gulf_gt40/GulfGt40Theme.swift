// Copyright (c) 2026 ZEE5Dash Contributors (GPL-3.0-only)
// Gulf Ford Gt40 v1.0 — GULF OIL · FORD GT40 (1968/69 Le Mans) for ZEEHO AE5i (1024x480)
// Big-legibility 6.2" TFT edition: dual 148-158px chrome dials + center orange strip 4-pod stack

import Foundation

// @ninebot-theme
// id: gulf_gt40
// name: Gulf Ford Gt40
// shortTag: GT40
// subtitle: GULF OIL · FORD GT40 · 粉蓝竖橙双大表 + 四联大字数据舱 · 动态满刻度 · 七档映射
// author: Waynedotapk & MUSE
// appearance: light
// brands: all
// screens: all
// tags: racing, mechanical, gear, music
// entry: drawGulfGt40Theme
// nitroEntry: drawGulfGt40Nitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let guRad: Double = 0.017453292519943295
private let guPi: Double = 3.141592653589793

private func guModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func guGearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func guGearAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 176.0, 48.0)
}

private func guLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func guPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos((deg - 90.0) * guRad)
}

private func guPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin((deg - 90.0) * guRad)
}

private func guArc(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0 - 90.0, endDeg: a1 - 90.0, color: col, lineWidth: w, cap: cap)
}

private func guFmtMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let m = sec / 60
    let r = sec - m * 60
    return "\(m):\(fmtInt2(r))"
}

private func guDrawPowerDial(
    canvas: DashCanvas,
    cx: Double,
    cy: Double,
    r: Double,
    kw: Double,
    isRegen: Bool,
    mode: Int,
    alpha: Double,
    nm: Double,
    t: Double
) {
    let orange = rgba(245.0, 130.0, 31.0)
    let regenCol = rgba(46.0, 232.0, 168.0)
    let red = rgba(235.0, 56.0, 48.0)
    let chrome = rgba(212.0, 218.0, 226.0)
    let ink = rgba(242.0, 246.0, 250.0)
    let gearCol = guGearAccent(mode)
    let needleCol = isRegen ? regenCol : gearCol

    // Bezel & dial well
    canvas.fillCircle(cx: cx + 3.0, cy: cy + 7.0, radius: r + 8.0, color: rgba(6.0, 24.0, 38.0, 0.34 * alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 7.0, color: withAlpha(chrome, alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 2.0, color: rgba(34.0, 38.0, 44.0, alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(11.0, 14.0, 18.0, alpha))

    // Regen zone (-1.5..0 kW mapped to -135..-105 deg) & Power zone (0..6 kW mapped to -105..+135 deg)
    guArc(canvas, cx, cy, r - 10.0, -135.0, -105.0, withAlpha(regenCol, 0.72 * alpha), 6.0, DashLineCap.butt)
    guArc(canvas, cx, cy, r - 10.0, 95.0, 135.0, withAlpha(red, 0.85 * alpha), 6.0, DashLineCap.butt)

    // Ticks & numerals 0..6 kW
    var ti = 0
    while ti <= 24 {
        let dg = -105.0 + toDouble(ti) * 10.0
        let major = ti % 4 == 0
        let rIn = r * (major ? 0.80 : 0.87)
        let rOut = r * 0.95
        let col = ti >= 20 ? red : ink
        canvas.drawLine(
            x1: guPtX(cx, rIn, dg), y1: guPtY(cy, rIn, dg),
            x2: guPtX(cx, rOut, dg), y2: guPtY(cy, rOut, dg),
            color: withAlpha(col, (major ? 0.94 : 0.50) * alpha),
            width: major ? 2.6 : 1.3, cap: DashLineCap.butt
        )
        ti = ti + 1
    }
    var n = 0
    while n <= 6 {
        let dg = -105.0 + toDouble(n) * 40.0
        let col = n >= 5 ? red : ink
        canvas.drawText(
            text: "\(n)", x: guPtX(cx, r * 0.65, dg), y: guPtY(cy, r * 0.65, dg),
            size: 18.0, weight: DashFontWeight.bold, color: withAlpha(col, alpha),
            align: DashTextAlign.center, monoDigits: true
        )
        n = n + 1
    }

    canvas.drawText(text: "POWER", x: cx, y: cy - r * 0.30, size: 13.0, weight: DashFontWeight.bold, color: withAlpha(rgba(176.0, 192.0, 208.0), alpha), align: DashTextAlign.center, kern: 2.5)
    canvas.drawText(text: "kW", x: cx, y: cy - r * 0.16, size: 11.5, weight: DashFontWeight.semibold, color: withAlpha(isRegen ? regenCol : gearCol, alpha), align: DashTextAlign.center, kern: 1.5)

    // Needle
    let dgNeedle: Double
    if isRegen {
        dgNeedle = -105.0 - dClamp(-kw / 1.5, 0.0, 1.0) * 30.0
    } else {
        dgNeedle = -105.0 + dClamp(kw / 6.0, 0.0, 1.0) * 240.0
    }
    let jitter = nm * 2.0 * dSin(t * 43.0)
    let ang = dgNeedle + jitter
    canvas.drawLine(
        x1: guPtX(cx, -r * 0.18, ang), y1: guPtY(cy, -r * 0.18, ang),
        x2: guPtX(cx, r * 0.78, ang), y2: guPtY(cy, r * 0.78, ang),
        color: withAlpha(needleCol, alpha), width: 4.5, cap: DashLineCap.round
    )
    canvas.fillCircle(cx: cx, cy: cy, radius: 11.0, color: withAlpha(chrome, alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: 4.5, color: rgba(14.0, 16.0, 20.0, alpha))

    // Large crisp digital kW readout inside lower half
    let kwText = isRegen ? "-\(fmt1(dAbs(kw)))" : fmt1(dMax(0.0, kw))
    canvas.drawText(
        text: kwText, x: cx, y: cy + r * 0.44, size: 32.0, weight: DashFontWeight.heavy,
        color: withAlpha(isRegen ? regenCol : ink, alpha), align: DashTextAlign.center, monoDigits: true
    )
    canvas.drawText(
        text: isRegen ? "REGEN kW" : "OUTPUT kW", x: cx, y: cy + r * 0.66, size: 11.5,
        weight: DashFontWeight.bold, color: withAlpha(isRegen ? regenCol : gearCol, alpha),
        align: DashTextAlign.center, kern: 1.5
    )
}

private func guDrawSpeedDial(
    canvas: DashCanvas,
    s: TelemetrySnapshot,
    cx: Double,
    cy: Double,
    r: Double,
    mode: Int,
    nm: Double,
    t: Double
) {
    let orange = rgba(245.0, 130.0, 31.0)
    let red = rgba(235.0, 56.0, 48.0)
    let chrome = rgba(216.0, 222.0, 230.0)
    let ink = rgba(248.0, 250.0, 255.0)
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 65 ? 15 : 20)
    let needleCol = guGearAccent(mode)

    canvas.fillCircle(cx: cx + 3.0, cy: cy + 7.0, radius: r + 8.0, color: rgba(6.0, 24.0, 38.0, 0.36))
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 7.5, color: chrome)
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 2.0, color: rgba(34.0, 38.0, 44.0))
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(11.0, 14.0, 18.0))

    // Redline band (80%..100%)
    guArc(canvas, cx, cy, r - 10.0, 81.0, 135.0, withAlpha(red, 0.85), 6.0, DashLineCap.butt)

    // 20 ticks across -135..+135
    var ti = 0
    while ti <= 20 {
        let dg = -135.0 + toDouble(ti) * 13.5
        let major = ti % 2 == 0
        let rIn = r * (major ? 0.81 : 0.88)
        let rOut = r * 0.955
        let col = ti >= 16 ? red : ink
        canvas.drawLine(
            x1: guPtX(cx, rIn, dg), y1: guPtY(cy, rIn, dg),
            x2: guPtX(cx, rOut, dg), y2: guPtY(cy, rOut, dg),
            color: withAlpha(col, major ? 0.95 : 0.52), width: major ? 2.6 : 1.3, cap: DashLineCap.butt
        )
        ti = ti + 1
    }

    // Dynamic scale numerals (25/60/80/100/120)
    var nv = 0
    while nv <= maxInt {
        let pct = toDouble(nv) / scaleMax
        let dg = -135.0 + pct * 270.0
        let col = pct >= 0.80 ? red : ink
        canvas.drawText(
            text: "\(nv)", x: guPtX(cx, r * 0.66, dg), y: guPtY(cy, r * 0.66, dg),
            size: maxInt >= 120 ? 15.5 : 18.0, weight: DashFontWeight.bold, color: col,
            align: DashTextAlign.center, monoDigits: true
        )
        nv = nv + nStep
    }

    canvas.drawText(text: "FORD GT40", x: cx, y: cy - r * 0.30, size: 12.5, weight: DashFontWeight.bold, color: rgba(168.0, 186.0, 204.0), align: DashTextAlign.center, kern: 2.4)

    // Needle
    let frac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let ang = -135.0 + frac * 270.0 + nm * 2.0 * dSin(t * 47.0)
    canvas.drawLine(
        x1: guPtX(cx, -r * 0.16, ang), y1: guPtY(cy, -r * 0.16, ang),
        x2: guPtX(cx, r * 0.78, ang), y2: guPtY(cy, r * 0.78, ang),
        color: needleCol, width: 4.8, cap: DashLineCap.round
    )
    canvas.fillCircle(cx: cx, cy: cy, radius: 11.5, color: chrome)
    canvas.fillCircle(cx: cx, cy: cy, radius: 4.8, color: rgba(14.0, 16.0, 20.0))

    // Large crisp digital speed in lower dial window
    let lock = guLockGlyph(mode)
    let mainText = lock != "" ? lock : "\(roundInt(dClamp(s.speedKmh, 0.0, 999.0)))"
    canvas.drawPill(
        rect: DashRect(x: cx - 72.0, y: cy + 28.0, width: 144.0, height: 82.0),
        fill: rgba(7.0, 9.0, 13.0, 0.92), stroke: withAlpha(needleCol, 0.90), radius: 12.0
    )
    canvas.drawText(
        text: mainText, x: cx, y: cy + 68.0, size: 68.0, weight: DashFontWeight.heavy,
        color: lock != "" ? needleCol : ink, align: DashTextAlign.center, monoDigits: true,
        glowColor: withAlpha(needleCol, 0.50)
    )
    canvas.drawText(
        text: lock != "" ? guGearName(mode) : "KM/H", x: cx, y: cy + 124.0, size: 14.0,
        weight: DashFontWeight.bold, color: needleCol, align: DashTextAlign.center, kern: 2.6
    )
}

private func guDrawPod(canvas: DashCanvas, cx: Double, cy: Double, w: Double, h: Double, label: String, value: String, valCol: DashColor) {
    canvas.drawPill(
        rect: DashRect(x: cx - w * 0.5, y: cy - h * 0.5, width: w, height: h),
        fill: rgba(11.0, 15.0, 21.0, 0.96), stroke: rgba(255.0, 255.0, 255.0, 0.82), radius: 12.0
    )
    canvas.drawText(
        text: label, x: cx, y: cy - h * 0.22, size: 11.5, weight: DashFontWeight.bold,
        color: rgba(178.0, 194.0, 212.0), align: DashTextAlign.center, kern: 1.8
    )
    canvas.drawText(
        text: value, x: cx, y: cy + h * 0.20, size: 23.0, weight: DashFontWeight.heavy,
        color: valCol, align: DashTextAlign.center, monoDigits: true
    )
}

private func guDrawMusicPanel(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, alpha: Double, t: Double) {
    let x0 = 28.0
    let y0 = 104.0
    let w = 368.0
    let h = 344.0
    let navy = rgba(9.0, 24.0, 38.0, 0.94 * alpha)
    let orange = rgba(245.0, 130.0, 31.0, alpha)
    let white = rgba(250.0, 252.0, 255.0, alpha)
    let sub = rgba(168.0, 202.0, 224.0, alpha)

    canvas.drawPill(rect: DashRect(x: x0, y: y0, width: w, height: h), fill: navy, stroke: withAlpha(rgba(255.0, 255.0, 255.0), 0.72 * alpha), radius: 16.0)

    let artSz = 88.0
    let ax = x0 + 18.0
    let ay = y0 + 18.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: ax + artSz * 0.5, cy: ay + artSz * 0.5, width: artSz, height: artSz, alpha: alpha)
    } else {
        canvas.drawPill(rect: DashRect(x: ax, y: ay, width: artSz, height: artSz), fill: rgba(24.0, 52.0, 76.0, alpha), stroke: orange, radius: 10.0)
        canvas.drawText(text: "GT40", x: ax + artSz * 0.5, y: ay + artSz * 0.52, size: 20.0, weight: DashFontWeight.heavy, color: orange, align: DashTextAlign.center)
    }

    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : "NOW PLAYING")
    canvas.drawText(text: strWrapLine(titleRaw, 12, 0), x: ax + artSz + 14.0, y: ay + 28.0, size: 19.0, weight: DashFontWeight.bold, color: white, align: DashTextAlign.left)
    canvas.drawText(text: strWrapLine(s.mediaArtist, 16, 0), x: ax + artSz + 14.0, y: ay + 56.0, size: 13.5, weight: DashFontWeight.medium, color: sub, align: DashTextAlign.left)

    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    let px0 = ax + artSz + 14.0
    let pw = w - artSz - 50.0
    canvas.drawPill(rect: DashRect(x: px0, y: ay + 74.0, width: pw, height: 5.0), fill: rgba(255.0, 255.0, 255.0, 0.22 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    if prog > 0.01 {
        canvas.drawPill(rect: DashRect(x: px0, y: ay + 74.0, width: dMax(6.0, pw * prog), height: 5.0), fill: orange, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    }

    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 124.0, width: w - 36.0, height: 1.5), color: rgba(255.0, 255.0, 255.0, 0.20 * alpha))

    let prev = ctx.fx.previousMediaTitle
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.36, 0.0, 1.0))
    let lyOff = (1.0 - lFade) * 8.0
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 20, 0), x: x0 + 18.0, y: y0 + 154.0, size: 14.5, weight: DashFontWeight.medium, color: withAlpha(sub, 0.68 * alpha), align: DashTextAlign.left)
    }
    let l0 = strWrapLine(lyric, 13, 0)
    let l1 = strWrapLine(lyric, 13, 1)
    if strLen(l0) > 0 {
        canvas.drawText(text: l0, x: x0 + 18.0, y: y0 + 214.0 + lyOff, size: 26.0, weight: DashFontWeight.heavy, color: withAlpha(white, alpha * (0.3 + 0.7 * lFade)), align: DashTextAlign.left, glowColor: withAlpha(orange, 0.32 * alpha))
    }
    if strLen(l1) > 0 {
        canvas.drawText(text: l1, x: x0 + 18.0, y: y0 + 256.0 + lyOff, size: 26.0, weight: DashFontWeight.heavy, color: withAlpha(white, 0.94 * alpha), align: DashTextAlign.left)
    }

    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "\(guFmtMMSS(s.mediaDurationSec * prog)) / \(guFmtMMSS(s.mediaDurationSec))", x: x0 + 18.0, y: y0 + 318.0, size: 13.0, weight: DashFontWeight.bold, color: orange, align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: snapshotClockText(s), x: x0 + w - 18.0, y: y0 + 318.0, size: 16.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.right, monoDigits: true)
    let unused = t
    if unused < -999.0 { return }
}

private func guCinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.34, 0.0, 1.0))
    let sw = 180.0 + 860.0 * p
    canvas.fillRect(rect: DashRect(x: 512.0 - sw * 0.5, y: 0.0, width: sw, height: 480.0), color: rgba(245.0, 130.0, 31.0, 0.94 * a))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 158.0, width: 1024.0 * p, height: 5.0), color: rgba(255.0, 255.0, 255.0, 0.95 * a))
    canvas.fillRect(rect: DashRect(x: 1024.0 * (1.0 - p), y: 334.0, width: 1024.0 * p, height: 5.0), color: rgba(11.0, 47.0, 70.0, 0.95 * a))
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 238.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, a), align: DashTextAlign.center, kern: 8.0, glowColor: rgba(11.0, 47.0, 70.0, 0.55 * a))
    canvas.drawText(text: "GULF OIL · FORD GT40 · LE MANS", x: 512.0, y: 306.0, size: 19.0, weight: DashFontWeight.bold, color: rgba(11.0, 47.0, 70.0, a), align: DashTextAlign.center, kern: 4.5)
}

private func guDigit(_ ch: String) -> Int {
    if ch == "1" { return 1 }
    if ch == "2" { return 2 }
    if ch == "3" { return 3 }
    if ch == "4" { return 4 }
    if ch == "5" { return 5 }
    if ch == "6" { return 6 }
    if ch == "7" { return 7 }
    if ch == "8" { return 8 }
    if ch == "9" { return 9 }
    return 0
}

private func guLeMansSkyMode(_ clockStr: String, _ shift: Double) -> Int {
    if strLen(clockStr) < 5 { return 1 }
    let h = guDigit(strCharAt(clockStr, 0)) * 10 + guDigit(strCharAt(clockStr, 1))
    let m = guDigit(strCharAt(clockStr, 3)) * 10 + guDigit(strCharAt(clockStr, 4))
    let hr = dClamp(toDouble(h) + toDouble(m) / 60.0, 0.0, 23.99)
    let dawnStart = 5.6 - shift * 0.75
    let dawnEnd = dawnStart + 3.1
    let sunsetStart = 16.2 + shift * 0.85
    let sunsetEnd = sunsetStart + 3.1
    if hr >= dawnStart && hr < dawnEnd { return 0 }
    if hr >= dawnEnd && hr < sunsetStart { return 1 }
    if hr >= sunsetStart && hr <= sunsetEnd { return 2 }
    return 3
}

public func drawGulfGt40Theme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "gulf_gt40", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let mode = guModeFromGear(ctx.effectiveGear)
    let gearName = guGearName(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isRegen = hasPower && kw < -0.03
    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)

    let navy = rgba(11.0, 47.0, 70.0)
    let orange = rgba(245.0, 130.0, 31.0)
    let white = rgba(255.0, 255.0, 255.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(88.0, 158.0, 198.0))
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

    // Iconic Gulf powder blue body + center marigold vertical racing stripe + Le Mans 24h diurnal lighting
    let lmMode = guLeMansSkyMode(snapshotClockText(s), ctx.fx.seasonSunShiftHours)
    let blueTop = lmMode == 3 ? rgba(36.0, 74.0, 108.0) : (lmMode == 2 ? rgba(114.0, 146.0, 184.0) : (lmMode == 0 ? rgba(144.0, 186.0, 218.0) : rgba(138.0, 196.0, 228.0)))
    let blueBot = lmMode == 3 ? rgba(18.0, 44.0, 72.0) : (lmMode == 2 ? rgba(66.0, 104.0, 144.0) : rgba(86.0, 158.0, 198.0))
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0),
        x1: 0.0, y1: 0.0, x2: 1024.0, y2: 480.0,
        colors: [blueTop, blueBot],
        locations: [0.0, 1.0]
    )
    canvas.fillRect(rect: DashRect(x: 416.0, y: yTop, width: 6.0, height: fullH), color: white)
    canvas.fillRect(rect: DashRect(x: 422.0, y: yTop, width: 180.0, height: fullH), color: orange)
    canvas.fillRect(rect: DashRect(x: 602.0, y: yTop, width: 6.0, height: fullH), color: white)
    // Subtle Le Mans 24h atmospheric horizon sheen (dawn rose / sunset amber / night endurance headlight glow)
    if lmMode == 0 {
        canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: yTop, width: 1024.0, height: 140.0 - yTop), x1: 0.0, y1: yTop, x2: 0.0, y2: 140.0, colors: [rgba(255.0, 186.0, 132.0, 0.24), rgba(255.0, 186.0, 132.0, 0.0)])
    } else if lmMode == 2 {
        canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: yTop, width: 1024.0, height: 165.0 - yTop), x1: 0.0, y1: yTop, x2: 0.0, y2: 165.0, colors: [rgba(255.0, 110.0, 68.0, 0.26), rgba(255.0, 110.0, 68.0, 0.0)])
    } else if lmMode == 3 {
        canvas.drawRadialGlow(cx: 210.0, cy: 130.0, radius: 190.0, innerColor: rgba(255.0, 244.0, 196.0, 0.16), outerColor: rgba(0.0, 0.0, 0.0, 0.0))
        canvas.drawRadialGlow(cx: 814.0, cy: 130.0, radius: 190.0, innerColor: rgba(255.0, 244.0, 196.0, 0.16), outerColor: rgba(0.0, 0.0, 0.0, 0.0))
    }

    // Prominent Top Livery + Car Branding (large & unmistakable)
    canvas.fillCircle(cx: 56.0, cy: 52.0, radius: 32.0, color: white)
    canvas.drawArc(cx: 56.0, cy: 52.0, radius: 32.0, startDeg: 0.0, endDeg: 360.0, color: orange, lineWidth: 4.5, cap: DashLineCap.butt)
    canvas.drawText(text: "68", x: 56.0, y: 55.0, size: 26.0, weight: DashFontWeight.heavy, color: navy, align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "GULF OIL · FORD GT40", x: 100.0, y: 42.0, size: 19.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.left, kern: 2.2)
    canvas.drawText(text: "LE MANS 1968 / 1969", x: 100.0, y: 66.0, size: 12.5, weight: DashFontWeight.bold, color: rgba(11.0, 47.0, 70.0, 0.88), align: DashTextAlign.left, kern: 2.0)

    canvas.drawText(text: "GULF RACING", x: 996.0, y: 42.0, size: 19.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.right, kern: 2.8)
    canvas.drawText(text: "CLOCK \(snapshotClockText(s))", x: 996.0, y: 66.0, size: 13.5, weight: DashFontWeight.bold, color: navy, align: DashTextAlign.right, monoDigits: true, kern: 1.4)

    // Center Orange Strip: Gear header + 4 bold telemetry pods
    let gearPillCol = guGearAccent(mode)
    canvas.drawPill(rect: DashRect(x: 432.0, y: 18.0, width: 160.0, height: 46.0), fill: gearPillCol, stroke: white, radius: 12.0)
    canvas.drawText(
        text: gearName, x: 512.0, y: 44.0, size: strLen(gearName) > 8 ? 16.5 : 21.0,
        weight: DashFontWeight.heavy, color: (mode == -1 || mode == 4) ? white : navy, align: DashTextAlign.center, kern: 1.4
    )

    let batPct = ctx.battery.percent ?? 0
    let batStr = ctx.battery.hasData ? "\(batPct)%" : "--"
    var rngStr = "--"
    if let rKm = s.vehicleRangeKm { rngStr = "\(roundInt(rKm)) km" }
    var voltStr = "--"
    if let v = ctx.battery.voltageVolts { voltStr = "\(fmt1(v)) V" }
    let tripOrKwLabel = musicMix > 0.4 ? "POWER" : "TRIP"
    let tripOrKwVal = musicMix > 0.4 ? "\(fmt1(dAbs(kw))) kW" : "\(fmt1(s.displayedTripDistanceKm)) km"
    let batCol = (ctx.battery.hasData && batPct <= 20) ? rgba(255.0, 72.0, 82.0) : rgba(72.0, 238.0, 168.0)

    guDrawPod(canvas, cx: 512.0, cy: 120.0, w: 158.0, h: 72.0, label: "BATTERY", value: batStr, valCol: batCol)
    guDrawPod(canvas, cx: 512.0, cy: 206.0, w: 158.0, h: 72.0, label: "RANGE", value: rngStr, valCol: white)
    guDrawPod(canvas, cx: 512.0, cy: 292.0, w: 158.0, h: 72.0, label: "VOLTAGE", value: voltStr, valCol: rgba(132.0, 224.0, 255.0))
    guDrawPod(canvas, cx: 512.0, cy: 378.0, w: 158.0, h: 72.0, label: tripOrKwLabel, value: tripOrKwVal, valCol: rgba(255.0, 210.0, 112.0))

    canvas.drawText(text: "FORD GT40", x: 512.0, y: 454.0, size: 15.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.center, kern: 3.4)

    // Left Zone: Power Dial (riding) <-> Bold Music & Lyric Card (music)
    let aDial = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aDial > 0.02 {
        guDrawPowerDial(canvas, cx: 208.0, cy: 274.0, r: 152.0, kw: kw, isRegen: isRegen, mode: mode, alpha: aDial, nm: nm, t: t)
    }
    let aMus = smoothstep(dClamp((musicMix - 0.25) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        guDrawMusicPanel(canvas, ctx, s, alpha: aMus, t: t)
    }

    // Right Zone: Always-Full Hero Speed Dial
    guDrawSpeedDial(canvas, s, cx: 816.0, cy: 274.0, r: 158.0, mode: mode, nm: nm, t: t)

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        guCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawGulfGt40Nitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let orange = rgba(245.0, 130.0, 31.0)
    let white = rgba(255.0, 255.0, 255.0)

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

    // Marigold pulse rings around both dials
    var k = 0
    while k < 2 {
        let ph = dRem(nt * 0.95 + toDouble(k) * 0.5, 1.0)
        let ra = nm * (1.0 - ph) * 0.85
        guArc(canvas, 816.0, 274.0, 166.0 + ph * 38.0, -135.0, 135.0, withAlpha(orange, ra), 4.5, DashLineCap.round)
        guArc(canvas, 208.0, 274.0, 160.0 + ph * 34.0, -135.0, 135.0, withAlpha(white, ra * 0.8), 3.5, DashLineCap.round)
        k = k + 1
    }
    // Upward racing streaks along center orange stripe
    var i = 0
    while i < 8 {
        let ph = dRem(nt * (1.8 + hashUnit(i + 2, 7) * 1.1) + hashUnit(i + 9, 13), 1.0)
        let x = 428.0 + toDouble(i) * 23.0
        let y = 480.0 - ph * 560.0
        canvas.drawLine(x1: x, y1: y, x2: x, y2: y + 70.0, color: withAlpha(white, 0.72 * nm * dSin(guPi * ph)), width: 2.5, cap: DashLineCap.round)
        i = i + 1
    }
    canvas.restore()
}
