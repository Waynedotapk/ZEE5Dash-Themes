// Copyright (c) 2026 ZEE5Dash Contributors (GPL-3.0-only)
// Jps Lotus 72d v1.0 — JOHN PLAYER SPECIAL · TEAM LOTUS 72D (1972 F1) for ZEEHO AE5i (1024x480)
// Big-legibility 6.2" TFT edition: Black & Gold pinstripe frame + 7 shift LEDs + 126px F1 digital speed

import Foundation

// @ninebot-theme
// id: jps_lotus72
// name: Jps Lotus 72d
// shortTag: LOTUS
// subtitle: JPS · LOTUS 72D · 黑金双腰线 + 7 颗换挡灯大表 + 金框 F1 数码速度窗 · 动态满刻度 · 七档映射
// author: Waynedotapk & MUSE
// appearance: dark
// brands: all
// screens: all
// tags: racing, mechanical, gear, music
// entry: drawJpsLotus72Theme
// nitroEntry: drawJpsLotus72Nitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let jpRad: Double = 0.017453292519943295
private let jpPi: Double = 3.141592653589793

private func jpModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func jpGearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func jpGearAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(217.0, 182.0, 74.0)
}

private func jpLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func jpPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos((deg - 90.0) * jpRad)
}

private func jpPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin((deg - 90.0) * jpRad)
}

private func jpArc(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0 - 90.0, endDeg: a1 - 90.0, color: col, lineWidth: w, cap: cap)
}

private func jpDrawTachAndLeds(
    canvas: DashCanvas,
    cx: Double,
    cy: Double,
    r: Double,
    kw: Double,
    isRegen: Bool,
    speedFrac: Double,
    alpha: Double,
    nm: Double,
    t: Double,
    gearCol: DashColor
) {
    let gold = rgba(217.0, 182.0, 74.0)
    let goldHi = rgba(240.0, 214.0, 132.0)
    let red = rgba(232.0, 52.0, 48.0)
    let regen = rgba(52.0, 232.0, 168.0)

    // 7 Chunky F1 Shift LEDs arcing above the dial
    let loadFrac = dMax(dClamp(kw / 5.5, 0.0, 1.0), speedFrac * 0.85)
    let litCount = nm > 0.3 ? 7 : roundInt(loadFrac * 7.0)
    var li = 0
    while li < 7 {
        let deg = -66.0 + toDouble(li) * 22.0
        let lx = jpPtX(cx, r + 20.0, deg)
        let ly = jpPtY(cy, r + 20.0, deg)
        let baseCol = isRegen ? regen : gearCol
        let isOn = isRegen ? (li < roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * 7.0)) : (li < litCount)
        if isOn {
            canvas.fillCircle(cx: lx, cy: ly, radius: 12.0, color: withAlpha(baseCol, 0.28 * alpha))
            canvas.fillCircle(cx: lx, cy: ly, radius: 7.5, color: withAlpha(baseCol, alpha))
        } else {
            canvas.fillCircle(cx: lx, cy: ly, radius: 6.5, color: withAlpha(baseCol, 0.20 * alpha))
        }
        li = li + 1
    }

    // Gold-rimmed dial
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 5.0, color: withAlpha(gold, alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(8.0, 8.0, 10.0, alpha))
    jpArc(canvas, cx, cy, r - 9.0, 95.0, 135.0, withAlpha(red, 0.85 * alpha), 6.0, DashLineCap.butt)
    jpArc(canvas, cx, cy, r - 9.0, -135.0, -105.0, withAlpha(regen, 0.72 * alpha), 6.0, DashLineCap.butt)

    var ti = 0
    while ti <= 24 {
        let dg = -105.0 + toDouble(ti) * 10.0
        let major = ti % 4 == 0
        canvas.drawLine(
            x1: jpPtX(cx, r * (major ? 0.80 : 0.88), dg), y1: jpPtY(cy, r * (major ? 0.80 : 0.88), dg),
            x2: jpPtX(cx, r * 0.95, dg), y2: jpPtY(cy, r * 0.95, dg),
            color: withAlpha(ti >= 20 ? red : gold, (major ? 0.95 : 0.48) * alpha),
            width: major ? 2.5 : 1.2, cap: DashLineCap.butt
        )
        ti = ti + 1
    }

    canvas.setFontDesign(design: DashFontDesign.serifOS)
    var n = 0
    while n <= 6 {
        let dg = -105.0 + toDouble(n) * 40.0
        canvas.drawText(
            text: "\(n)", x: jpPtX(cx, r * 0.65, dg), y: jpPtY(cy, r * 0.65, dg),
            size: 18.0, weight: DashFontWeight.bold, color: withAlpha(n >= 5 ? red : goldHi, alpha),
            align: DashTextAlign.center
        )
        n = n + 1
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)

    canvas.drawText(text: "POWER ×kW", x: cx, y: cy - r * 0.28, size: 12.0, weight: DashFontWeight.bold, color: withAlpha(rgba(164.0, 138.0, 66.0), alpha), align: DashTextAlign.center, kern: 2.0)

    let dgNeedle = isRegen
        ? -105.0 - dClamp(-kw / 1.5, 0.0, 1.0) * 30.0
        : -105.0 + dClamp(kw / 6.0, 0.0, 1.0) * 240.0
    let ang = dgNeedle + nm * 2.2 * dSin(t * 50.0)
    canvas.drawLine(
        x1: jpPtX(cx, -r * 0.16, ang), y1: jpPtY(cy, -r * 0.16, ang),
        x2: jpPtX(cx, r * 0.78, ang), y2: jpPtY(cy, r * 0.78, ang),
        color: withAlpha(isRegen ? regen : gearCol, alpha), width: 4.2, cap: DashLineCap.round
    )
    canvas.fillCircle(cx: cx, cy: cy, radius: 10.0, color: withAlpha(gold, alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: 4.2, color: rgba(12.0, 10.0, 6.0, alpha))

    let kwStr = isRegen ? "-\(fmt1(dAbs(kw)))" : fmt1(dMax(0.0, kw))
    canvas.drawText(text: kwStr, x: cx, y: cy + r * 0.44, size: 30.0, weight: DashFontWeight.heavy, color: withAlpha(isRegen ? regen : gearCol, alpha), align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: isRegen ? "REGEN" : "LOTUS 72D", x: cx, y: cy + r * 0.67, size: 11.5, weight: DashFontWeight.bold, color: withAlpha(gold, alpha), align: DashTextAlign.center, kern: 2.0)
}

private func jpDrawMusicStage(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, alpha: Double) {
    let x0 = 42.0
    let y0 = 84.0
    let w = 382.0
    let h = 274.0
    let gold = rgba(217.0, 182.0, 74.0, alpha)
    let goldHi = rgba(244.0, 222.0, 146.0, alpha)
    let muted = rgba(164.0, 138.0, 74.0, alpha)

    canvas.drawPill(rect: DashRect(x: x0, y: y0, width: w, height: h), fill: rgba(12.0, 11.0, 8.0, 0.96 * alpha), stroke: withAlpha(gold, 0.75 * alpha), radius: 14.0)
    let asz = 82.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: x0 + 18.0 + asz * 0.5, cy: y0 + 18.0 + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 18.0, width: asz, height: asz), fill: rgba(24.0, 20.0, 12.0, alpha), stroke: gold, radius: 8.0)
        canvas.drawText(text: "JPS", x: x0 + 18.0 + asz * 0.5, y: y0 + 18.0 + asz * 0.52, size: 22.0, weight: DashFontWeight.heavy, color: goldHi, align: DashTextAlign.center)
    }
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : s.mediaTitle
    canvas.drawText(text: strWrapLine(titleRaw, 12, 0), x: x0 + 114.0, y: y0 + 42.0, size: 19.0, weight: DashFontWeight.bold, color: goldHi, align: DashTextAlign.left)
    canvas.drawText(text: strWrapLine(s.mediaArtist, 16, 0), x: x0 + 114.0, y: y0 + 70.0, size: 13.5, weight: DashFontWeight.medium, color: muted, align: DashTextAlign.left)

    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.drawPill(rect: DashRect(x: x0 + 114.0, y: y0 + 90.0, width: w - 134.0, height: 4.5), fill: rgba(217.0, 182.0, 74.0, 0.22 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.0)
    if prog > 0.01 {
        canvas.drawPill(rect: DashRect(x: x0 + 114.0, y: y0 + 90.0, width: dMax(6.0, (w - 134.0) * prog), height: 4.5), fill: goldHi, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.0)
    }

    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 116.0, width: w - 36.0, height: 1.0), color: withAlpha(gold, 0.35 * alpha))

    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.36, 0.0, 1.0))
    let l0 = strWrapLine(lyric, 13, 0)
    let l1 = strWrapLine(lyric, 13, 1)
    if strLen(l0) > 0 {
        canvas.drawText(text: l0, x: x0 + 18.0, y: y0 + 170.0, size: 26.0, weight: DashFontWeight.heavy, color: withAlpha(goldHi, alpha * (0.3 + 0.7 * lFade)), align: DashTextAlign.left, glowColor: withAlpha(gold, 0.36 * alpha))
    }
    if strLen(l1) > 0 {
        canvas.drawText(text: l1, x: x0 + 18.0, y: y0 + 214.0, size: 26.0, weight: DashFontWeight.heavy, color: withAlpha(goldHi, 0.94 * alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

private func jpCinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.34, 0.0, 1.0))
    let gold = rgba(217.0, 182.0, 74.0)
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(6.0, 6.0, 7.0, 0.95 * a))
    canvas.fillRect(rect: DashRect(x: 512.0 - 470.0 * p, y: 148.0, width: 940.0 * p, height: 3.0), color: withAlpha(gold, a))
    canvas.fillRect(rect: DashRect(x: 512.0 - 470.0 * p, y: 336.0, width: 940.0 * p, height: 3.0), color: withAlpha(gold, a))
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 234.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(244.0, 222.0, 146.0, a), align: DashTextAlign.center, kern: 8.0, glowColor: withAlpha(gold, 0.45 * a))
    canvas.drawText(text: "JOHN PLAYER SPECIAL · LOTUS 72D", x: 512.0, y: 304.0, size: 19.0, weight: DashFontWeight.bold, color: withAlpha(gold, a), align: DashTextAlign.center, kern: 4.5)
}

public func drawJpsLotus72Theme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "jps_lotus72", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let mode = jpModeFromGear(ctx.effectiveGear)
    let gearName = jpGearName(mode)
    let gearAcc = jpGearAccent(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isRegen = hasPower && kw < -0.03
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let speedFrac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)

    let gold = rgba(217.0, 182.0, 74.0)
    let goldDim = rgba(154.0, 128.0, 56.0)
    let goldHi = rgba(244.0, 224.0, 148.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(6.0, 6.0, 7.0))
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

    // Jet black radial backdrop + double JPS gold pinstripes
    canvas.drawRadialGradient(
        cx: 300.0, cy: 230.0, radius: 680.0,
        colors: [rgba(26.0, 22.0, 12.0), rgba(7.0, 7.0, 9.0)],
        locations: [0.0, 1.0]
    )
    canvas.drawPill(rect: DashRect(x: 14.0, y: yTop + 14.0, width: 996.0, height: fullH - 28.0), fill: rgba(0.0, 0.0, 0.0, 0.0), stroke: withAlpha(gold, 0.65), radius: 10.0)
    canvas.drawPill(rect: DashRect(x: 20.0, y: yTop + 20.0, width: 984.0, height: fullH - 40.0), fill: rgba(0.0, 0.0, 0.0, 0.0), stroke: withAlpha(gold, 0.28), radius: 8.0)

    // Bold Top Livery + Car Branding
    canvas.drawText(text: "JPS · TEAM LOTUS 72D", x: 42.0, y: 52.0, size: 19.0, weight: DashFontWeight.heavy, color: gold, align: DashTextAlign.left, kern: 3.2)
    canvas.drawText(text: "F1 WORLD CHAMPION 1972", x: 520.0, y: 52.0, size: 12.5, weight: DashFontWeight.bold, color: goldDim, align: DashTextAlign.center, kern: 2.6)
    canvas.drawText(text: snapshotClockText(s), x: 982.0, y: 52.0, size: 21.0, weight: DashFontWeight.heavy, color: goldHi, align: DashTextAlign.right, monoDigits: true)

    // Left Zone: Power Tachometer + 7 Shift LEDs <-> Bold Gold Music Stage
    let aDial = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aDial > 0.02 {
        jpDrawTachAndLeds(canvas, cx: 234.0, cy: 234.0, r: 128.0, kw: kw, isRegen: isRegen, speedFrac: speedFrac, alpha: aDial, nm: nm, t: t, gearCol: gearAcc)
    }
    let aMus = smoothstep(dClamp((musicMix - 0.25) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        jpDrawMusicStage(canvas, ctx, s, alpha: aMus)
    }

    // Right Zone: Gold-Framed F1 Digital Speed Window (Always Prominent!)
    canvas.setFontDesign(design: DashFontDesign.serifOS)
    canvas.drawText(text: gearName, x: 452.0, y: 112.0, size: strLen(gearName) > 8 ? 32.0 : 38.0, weight: DashFontWeight.bold, color: gearAcc, align: DashTextAlign.left, skew: 0.12, kern: 2.0)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "MAX \(roundInt(scaleMax)) KM/H", x: 976.0, y: 114.0, size: 13.0, weight: DashFontWeight.bold, color: goldDim, align: DashTextAlign.right, monoDigits: true, kern: 1.6)

    canvas.drawPill(rect: DashRect(x: 448.0, y: 138.0, width: 530.0, height: 178.0), fill: rgba(10.0, 10.0, 12.0), stroke: gearAcc, radius: 12.0)
    canvas.drawPill(rect: DashRect(x: 455.0, y: 145.0, width: 516.0, height: 164.0), fill: rgba(0.0, 0.0, 0.0, 0.0), stroke: withAlpha(gold, 0.30), radius: 8.0)

    let lock = jpLockGlyph(mode)
    let mainText = lock != "" ? lock : "\(roundInt(dClamp(s.speedKmh, 0.0, 999.0)))"
    canvas.drawText(
        text: mainText, x: 486.0, y: 226.0, size: 124.0, weight: DashFontWeight.heavy,
        color: lock != "" ? gearAcc : goldHi, align: DashTextAlign.left, monoDigits: true,
        glowColor: withAlpha(gearAcc, 0.55)
    )
    canvas.drawText(text: lock != "" ? gearName : "KM/H", x: 954.0, y: 204.0, size: 22.0, weight: DashFontWeight.heavy, color: gearAcc, align: DashTextAlign.right, kern: 2.4)
    canvas.drawText(text: "LOTUS 72D", x: 954.0, y: 238.0, size: 13.0, weight: DashFontWeight.bold, color: goldDim, align: DashTextAlign.right, kern: 2.2)

    // Dynamic maxScaleKmh gold speed bar inside F1 window
    let bx = 474.0
    let bw = 478.0
    canvas.drawPill(rect: DashRect(x: bx, y: 286.0, width: bw, height: 10.0), fill: rgba(217.0, 182.0, 74.0, 0.16), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 5.0)
    if speedFrac > 0.005 {
        canvas.drawPill(rect: DashRect(x: bx, y: 286.0, width: dMax(10.0, bw * speedFrac), height: 10.0), fill: gearAcc, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 5.0)
    }

    // Bottom 5-Column Gold Telemetry Dock (24px bold values!)
    canvas.fillRect(rect: DashRect(x: 34.0, y: 374.0, width: 956.0, height: 1.5), color: withAlpha(gold, 0.72))
    let batPct = ctx.battery.percent ?? 0
    let batStr = ctx.battery.hasData ? "\(batPct)%" : "--"
    var rngStr = "--"
    if let rKm = s.vehicleRangeKm { rngStr = "\(roundInt(rKm)) km" }
    let kwStr = "\(fmt1(dAbs(kw))) kW"
    var voltStr = "--"
    if let v = ctx.battery.voltageVolts { voltStr = "\(fmt1(v)) V" }
    let tripStr = "\(fmt1(s.displayedTripDistanceKm)) km"

    var ci = 0
    while ci < 5 {
        let cx = 46.0 + toDouble(ci) * 190.0
        if ci > 0 {
            canvas.drawLine(x1: cx - 16.0, y1: 388.0, x2: cx - 16.0, y2: 444.0, color: withAlpha(gold, 0.32), width: 1.0, cap: DashLineCap.butt)
        }
        let lbl = ci == 0 ? "BATTERY" : (ci == 1 ? "RANGE" : (ci == 2 ? "POWER" : (ci == 3 ? "VOLTAGE" : "TRIP")))
        let vStr = ci == 0 ? batStr : (ci == 1 ? rngStr : (ci == 2 ? kwStr : (ci == 3 ? voltStr : tripStr)))
        let vCol = (ci == 0 && ctx.battery.hasData && batPct <= 20) ? rgba(255.0, 72.0, 72.0) : goldHi
        canvas.drawText(text: lbl, x: cx, y: 400.0, size: 11.5, weight: DashFontWeight.bold, color: goldDim, align: DashTextAlign.left, kern: 2.0)
        canvas.drawText(text: vStr, x: cx, y: 432.0, size: 24.0, weight: DashFontWeight.heavy, color: vCol, align: DashTextAlign.left, monoDigits: true)
        ci = ci + 1
    }

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        jpCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawJpsLotus72Nitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let goldHi = rgba(244.0, 224.0, 148.0)
    let red = rgba(255.0, 62.0, 62.0)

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

    // Crimson strobe over shift LED arc + gold pinstripe streaks
    let pulse = 0.55 + 0.45 * dSin(nt * 22.0)
    canvas.drawPill(rect: DashRect(x: 448.0, y: 138.0, width: 530.0, height: 178.0), fill: rgba(0.0, 0.0, 0.0, 0.0), stroke: withAlpha(red, 0.85 * nm * pulse), radius: 12.0)
    var i = 0
    while i < 12 {
        let ph = dRem(nt * (1.7 + hashUnit(i + 3, 9)) + hashUnit(i + 7, 13), 1.0)
        let y = i < 6 ? 24.0 + toDouble(i) * 5.0 : 368.0 + toDouble(i - 6) * 3.0
        let x = -200.0 + ph * 1420.0
        canvas.drawLine(x1: dMax(14.0, x), y1: y, x2: dMin(1010.0, x + 180.0), y2: y, color: withAlpha(i % 2 == 0 ? goldHi : red, 0.82 * nm * dSin(jpPi * ph)), width: 2.8, cap: DashLineCap.round)
        i = i + 1
    }
    canvas.restore()
}
