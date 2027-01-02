// Copyright (c) 2026 ZEE5Dash Contributors (GPL-3.0-only)
// Bayside Gtr R34 v1.0 — Bayside Blue White-Face Red-Needle Dial + Carbon MFD Telemetry Console (1024x480)
// Pure visual motorsport layout (no car/livery names), dynamic maxScaleKmh, full 7-gear + music + nitro

import Foundation

// @ninebot-theme
// id: bayside_r34
// name: Bayside Gtr R34
// shortTag: MFD
// subtitle: 湾岸蓝白底红针大表 + 碳纤 MFD 多通道遥测屏 · 动态满刻度 · 七档映射 · 歌词态
// author: Waynedotapk & MUSE
// appearance: dark
// brands: all
// screens: all
// tags: racing, digital, gear, music
// entry: drawBaysideR34Theme
// nitroEntry: drawBaysideR34Nitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let r34Rad: Double = 0.017453292519943295
private let r34Pi: Double = 3.141592653589793

private func r34ModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func r34GearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func r34GearColor(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(15.0, 79.0, 194.0)
}

private func r34LockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func r34PtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos((deg - 90.0) * r34Rad)
}

private func r34PtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin((deg - 90.0) * r34Rad)
}

private func r34Arc(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0 - 90.0, endDeg: a1 - 90.0, color: col, lineWidth: w, cap: cap)
}

private func r34Poly4(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ col: DashColor) {
    let p = DashPath()
    p.moveTo(x1, y1)
    p.lineTo(x2, y2)
    p.lineTo(x3, y3)
    p.lineTo(x4, y4)
    p.close()
    canvas.fillPath(path: p, color: col)
}

private func r34DrawWhiteDial(canvas: DashCanvas, s: TelemetrySnapshot, cx: Double, cy: Double, r: Double, mode: Int, nm: Double, t: Double) {
    let rd = rgba(239.0, 35.0, 60.0)
    let ringCol = rgba(212.0, 218.0, 226.0)
    let faceCol = rgba(243.0, 244.0, 246.0)
    let tickCol = rgba(17.0, 24.0, 39.0)
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 65 ? 15 : 20)

    canvas.fillCircle(cx: cx + 3.0, cy: cy + 6.0, radius: r + 8.0, color: rgba(0.0, 0.0, 0.0, 0.45))
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 7.0, color: ringCol)
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: faceCol)
    r34Arc(canvas, cx, cy, r - 10.0, 81.0, 135.0, rgba(226.0, 35.0, 26.0, 0.92), 7.5, DashLineCap.butt)

    var ti = 0
    while ti <= 20 {
        let dg = -135.0 + toDouble(ti) * 13.5
        let major = ti % 2 == 0
        canvas.drawLine(
            x1: r34PtX(cx, r * (major ? 0.79 : 0.87), dg), y1: r34PtY(cy, r * (major ? 0.79 : 0.87), dg),
            x2: r34PtX(cx, r * 0.955, dg), y2: r34PtY(cy, r * 0.955, dg),
            color: withAlpha(ti >= 16 ? rd : tickCol, major ? 0.96 : 0.50), width: major ? 3.2 : 1.5, cap: DashLineCap.butt
        )
        ti = ti + 1
    }

    var nv = 0
    while nv <= maxInt {
        let pct = toDouble(nv) / scaleMax
        let dg = -135.0 + pct * 270.0
        canvas.drawText(
            text: "\(nv)", x: r34PtX(cx, r * 0.64, dg), y: r34PtY(cy, r * 0.64, dg),
            size: maxInt >= 120 ? 19.5 : 23.0, weight: DashFontWeight.heavy,
            color: pct >= 0.80 ? rd : tickCol, align: DashTextAlign.center, monoDigits: true
        )
        nv = nv + nStep
    }

    let frac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let ang = -135.0 + frac * 270.0 + nm * 2.2 * dSin(t * 50.0)
    canvas.drawLine(
        x1: r34PtX(cx, -r * 0.16, ang), y1: r34PtY(cy, -r * 0.16, ang),
        x2: r34PtX(cx, r * 0.77, ang), y2: r34PtY(cy, r * 0.77, ang),
        color: r34GearColor(mode), width: 6.0, cap: DashLineCap.round
    )
    canvas.fillCircle(cx: cx, cy: cy, radius: 13.0, color: ringCol)
    canvas.fillCircle(cx: cx, cy: cy, radius: 5.5, color: rgba(16.0, 18.0, 22.0))

    let lock = r34LockGlyph(mode)
    let mainText = lock != "" ? lock : "\(roundInt(dClamp(s.speedKmh, 0.0, 999.0)))"
    canvas.drawPill(rect: DashRect(x: cx - 86.0, y: cy + 28.0, width: 172.0, height: 88.0), fill: rgba(7.0, 9.0, 13.0, 0.94), stroke: withAlpha(r34GearColor(mode), 0.90), radius: 14.0)
    canvas.drawText(
        text: mainText, x: cx, y: cy + 74.0, size: 82.0, weight: DashFontWeight.heavy,
        color: lock != "" ? r34GearColor(mode) : rgba(255.0, 255.0, 255.0), align: DashTextAlign.center, monoDigits: true,
        glowColor: withAlpha(r34GearColor(mode), 0.50)
    )
    canvas.drawText(
        text: lock != "" ? r34GearName(mode) : "KM/H", x: cx, y: cy + 136.0, size: 16.0,
        weight: DashFontWeight.heavy, color: r34GearColor(mode), align: DashTextAlign.center, kern: 2.6
    )
}

private func r34DrawMfdBar(canvas: DashCanvas, y: Double, label: String, valText: String, frac: Double, barCol: DashColor, alpha: Double) {
    canvas.drawText(text: label, x: 504.0, y: y, size: 14.5, weight: DashFontWeight.bold, color: rgba(148.0, 163.0, 184.0, alpha), align: DashTextAlign.left, kern: 1.6)
    canvas.drawText(text: valText, x: 962.0, y: y, size: 28.0, weight: DashFontWeight.heavy, color: withAlpha(barCol, alpha), align: DashTextAlign.right, monoDigits: true)
    canvas.drawPill(rect: DashRect(x: 504.0, y: y + 18.0, width: 458.0, height: 16.0), fill: rgba(22.0, 31.0, 51.0, alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 5.0)
    if frac > 0.01 {
        canvas.drawPill(rect: DashRect(x: 504.0, y: y + 18.0, width: dMax(12.0, 458.0 * dClamp(frac, 0.0, 1.0)), height: 16.0), fill: withAlpha(barCol, alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 5.0)
    }
}

private func r34DrawMusicMfd(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, alpha: Double) {
    let x0 = 496.0
    let y0 = 56.0
    let w = 474.0
    let h = 280.0
    let cy = rgba(56.0, 189.0, 248.0, alpha)
    let white = rgba(248.0, 250.0, 255.0, alpha)
    let sub = rgba(158.0, 180.0, 202.0, alpha)

    canvas.drawPill(rect: DashRect(x: x0, y: y0, width: w, height: h), fill: rgba(11.0, 16.0, 29.0, 0.96 * alpha), stroke: cy, radius: 14.0)
    let asz = 82.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: x0 + 18.0 + asz * 0.5, cy: y0 + 18.0 + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 18.0, width: asz, height: asz), fill: rgba(16.0, 38.0, 74.0, alpha), stroke: cy, radius: 10.0)
        canvas.drawText(text: "♪", x: x0 + 18.0 + asz * 0.5, y: y0 + 18.0 + asz * 0.54, size: 32.0, weight: DashFontWeight.heavy, color: cy, align: DashTextAlign.center)
    }
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : s.mediaTitle
    canvas.drawText(text: strWrapLine(titleRaw, 16, 0), x: x0 + 116.0, y: y0 + 42.0, size: 20.0, weight: DashFontWeight.bold, color: white, align: DashTextAlign.left)
    canvas.drawText(text: strWrapLine(s.mediaArtist, 22, 0), x: x0 + 116.0, y: y0 + 70.0, size: 14.0, weight: DashFontWeight.medium, color: sub, align: DashTextAlign.left)

    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.drawPill(rect: DashRect(x: x0 + 116.0, y: y0 + 88.0, width: w - 134.0, height: 5.0), fill: rgba(255.0, 255.0, 255.0, 0.18 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    if prog > 0.01 {
        canvas.drawPill(rect: DashRect(x: x0 + 116.0, y: y0 + 88.0, width: dMax(6.0, (w - 134.0) * prog), height: 5.0), fill: cy, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    }
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 118.0, width: w - 36.0, height: 1.2), color: rgba(255.0, 255.0, 255.0, 0.16 * alpha))

    let prev = ctx.fx.previousMediaTitle
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.36, 0.0, 1.0))
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 26, 0), x: x0 + 18.0, y: y0 + 148.0, size: 14.5, weight: DashFontWeight.medium, color: withAlpha(sub, 0.70 * alpha), align: DashTextAlign.left)
    }
    let l0 = strWrapLine(lyric, 17, 0)
    let l1 = strWrapLine(lyric, 17, 1)
    if strLen(l0) > 0 {
        canvas.drawText(text: l0, x: x0 + 18.0, y: y0 + 196.0, size: 26.0, weight: DashFontWeight.heavy, color: withAlpha(white, alpha * (0.3 + 0.7 * lFade)), align: DashTextAlign.left, glowColor: withAlpha(cy, 0.34 * alpha))
    }
    if strLen(l1) > 0 {
        canvas.drawText(text: l1, x: x0 + 18.0, y: y0 + 238.0, size: 26.0, weight: DashFontWeight.heavy, color: withAlpha(white, 0.94 * alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

private func r34Cinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.32, 0.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(7.0, 34.0, 94.0, 0.96 * a))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 138.0, width: 1024.0 * p, height: 8.0), color: rgba(239.0, 35.0, 60.0, 0.96 * a))
    canvas.fillRect(rect: DashRect(x: 1024.0 * (1.0 - p), y: 338.0, width: 1024.0 * p, height: 8.0), color: rgba(56.0, 189.0, 248.0, 0.96 * a))
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 238.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, a), align: DashTextAlign.center, kern: 8.0)
    canvas.drawText(text: "MFD TELEMETRY · FULL BOOST", x: 512.0, y: 306.0, size: 19.0, weight: DashFontWeight.bold, color: rgba(56.0, 189.0, 248.0, a), align: DashTextAlign.center, kern: 4.5)
}

public func drawBaysideR34Theme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "bayside_r34", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let mode = r34ModeFromGear(ctx.effectiveGear)
    let gearName = r34GearName(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isRegen = hasPower && kw < -0.05
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)

    let rd = rgba(239.0, 35.0, 60.0)
    let cy = rgba(56.0, 189.0, 248.0)
    let gr = rgba(74.0, 222.0, 128.0)
    let amb = rgba(251.0, 191.0, 36.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(7.0, 34.0, 94.0))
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

    // Iconic Bayside Blue metallic gradient + black/crimson motorsport diagonal accent (ZERO car/livery names)
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0),
        x1: 0.0, y1: 0.0, x2: 1024.0, y2: 480.0,
        colors: [rgba(20.0, 88.0, 214.0), rgba(7.0, 34.0, 94.0)],
        locations: [0.0, 1.0]
    )
    let sl = (50.0 - 104.0) / 480.0
    let dt = sl * yTop
    let db = sl * (yBot - 480.0)
    r34Poly4(canvas, 0.0, yTop, 104.0 + dt, yTop, 50.0 + db, yBot, 0.0, yBot, rgba(11.0, 13.0, 18.0))
    r34Poly4(canvas, 104.0 + dt, yTop, 118.0 + dt, yTop, 64.0 + db, yBot, 50.0 + db, yBot, rd)

    // Left: Enlarged White-Face Red-Needle Speedometer (r=182)
    r34DrawWhiteDial(canvas, s, cx: 254.0, cy: 244.0, r: 182.0, mode: mode, nm: nm, t: t)

    // Right: Expanded Carbon MFD Telemetry Console
    canvas.drawPill(rect: DashRect(x: 468.0, y: 26.0, width: 530.0, height: 428.0), fill: rgba(10.0, 13.0, 20.0), stroke: rgba(51.0, 65.0, 85.0), radius: 20.0)
    canvas.drawPill(rect: DashRect(x: 482.0, y: 40.0, width: 502.0, height: 400.0), fill: rgba(6.0, 9.0, 17.0), stroke: withAlpha(r34GearColor(mode), 0.55), radius: 14.0)

    let batPct = ctx.battery.percent ?? 0
    let batStr = ctx.battery.hasData ? "\(batPct) %" : "-- %"
    let batFrac = ctx.battery.hasData ? dClamp(toDouble(batPct) / 100.0, 0.0, 1.0) : 0.0
    var rngStr = "-- km"
    var rngFrac = 0.0
    if let rKm = s.vehicleRangeKm {
        rngStr = "\(roundInt(rKm)) km"
        rngFrac = dClamp(rKm / 220.0, 0.0, 1.0)
    }
    var voltStr = "-- V"
    var voltFrac = 0.0
    if let v = ctx.battery.voltageVolts {
        voltStr = "\(fmt1(v)) V"
        let nom = toDouble(s.batteryNominalVoltage ?? 72)
        voltFrac = dClamp((v - nom * 0.82) / (nom * 0.36), 0.0, 1.0)
    }
    let kwStr = isRegen ? "-\(fmt1(dAbs(kw))) kW" : "\(fmt1(dMax(0.0, kw))) kW"
    let kwFrac = dClamp(dAbs(kw) / 6.0, 0.0, 1.0)

    let aMfd = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aMfd > 0.02 {
        canvas.drawText(text: "MFD TELEMETRY", x: 504.0, y: 74.0, size: 18.0, weight: DashFontWeight.heavy, color: withAlpha(cy, aMfd), align: DashTextAlign.left, kern: 2.2)
        canvas.drawPill(rect: DashRect(x: 780.0, y: 54.0, width: 184.0, height: 38.0), fill: withAlpha(r34GearColor(mode), aMfd), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 10.0)
        canvas.drawText(text: gearName, x: 872.0, y: 74.0, size: strLen(gearName) > 8 ? 16.0 : 19.0, weight: DashFontWeight.heavy, color: (mode == -1 || mode == 3 || mode == 4) ? rgba(255.0, 255.0, 255.0, aMfd) : rgba(10.0, 16.0, 28.0, aMfd), align: DashTextAlign.center, kern: 1.4)

        r34DrawMfdBar(canvas, y: 126.0, label: isRegen ? "REGEN POWER" : "POWER OUTPUT", valText: kwStr, frac: kwFrac, barCol: isRegen ? cy : r34GearColor(mode), alpha: aMfd)
        r34DrawMfdBar(canvas, y: 194.0, label: "BATTERY SOC", valText: batStr, frac: batFrac, barCol: (ctx.battery.hasData && batPct <= 20) ? rd : gr, alpha: aMfd)
        r34DrawMfdBar(canvas, y: 262.0, label: "EST. RANGE", valText: rngStr, frac: rngFrac, barCol: cy, alpha: aMfd)
        r34DrawMfdBar(canvas, y: 330.0, label: "PACK VOLTAGE", valText: voltStr, frac: voltFrac, barCol: amb, alpha: aMfd)

        canvas.drawText(text: "TRIP \(fmt1(s.displayedTripDistanceKm)) km · MAX \(roundInt(scaleMax)) KM/H", x: 504.0, y: 416.0, size: 16.5, weight: DashFontWeight.bold, color: rgba(148.0, 163.0, 184.0, aMfd), align: DashTextAlign.left, monoDigits: true)
        canvas.drawText(text: snapshotClockText(s), x: 962.0, y: 416.0, size: 21.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, aMfd), align: DashTextAlign.right, monoDigits: true)
    }

    let aMus = smoothstep(dClamp((musicMix - 0.25) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        r34DrawMusicMfd(canvas, ctx, s, alpha: aMus)
        canvas.drawText(text: "BAT \(batStr) · \(rngStr)", x: 508.0, y: 378.0, size: 24.0, weight: DashFontWeight.heavy, color: withAlpha(gr, aMus), align: DashTextAlign.left, monoDigits: true)
        canvas.drawText(text: "\(kwStr) · \(voltStr)", x: 958.0, y: 378.0, size: 24.0, weight: DashFontWeight.heavy, color: withAlpha(cy, aMus), align: DashTextAlign.right, monoDigits: true)
        canvas.drawText(text: "\(gearName) · TRIP \(fmt1(s.displayedTripDistanceKm)) km", x: 508.0, y: 416.0, size: 16.0, weight: DashFontWeight.bold, color: rgba(148.0, 163.0, 184.0, aMus), align: DashTextAlign.left)
        canvas.drawText(text: snapshotClockText(s), x: 958.0, y: 416.0, size: 19.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, aMus), align: DashTextAlign.right, monoDigits: true)
    }

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        r34Cinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawBaysideR34Nitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let rd = rgba(239.0, 35.0, 60.0)
    let cy = rgba(56.0, 189.0, 248.0)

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

    var k = 0
    while k < 2 {
        let ph = dRem(nt * 1.15 + toDouble(k) * 0.5, 1.0)
        let ra = nm * (1.0 - ph) * 0.85
        r34Arc(canvas, 254.0, 244.0, 190.0 + ph * 40.0, -135.0, 135.0, withAlpha(k == 0 ? rd : cy, ra), 5.0, DashLineCap.round)
        k = k + 1
    }
    let pulse = 0.55 + 0.45 * dSin(nt * 22.0)
    canvas.drawPill(rect: DashRect(x: 468.0, y: 26.0, width: 530.0, height: 428.0), fill: rgba(0.0, 0.0, 0.0, 0.0), stroke: withAlpha(cy, 0.85 * nm * pulse), radius: 20.0)
    var i = 0
    while i < 8 {
        let ph = dRem(nt * 2.2 + hashUnit(i + 5, 13), 1.0)
        let y = 52.0 + toDouble(i) * 50.0
        let x = 482.0 + ph * 560.0 - 110.0
        canvas.drawLine(x1: dMax(488.0, x), y1: y, x2: dMin(978.0, x + 110.0), y2: y, color: withAlpha(i % 2 == 0 ? cy : rd, 0.65 * nm * dSin(r34Pi * ph)), width: 2.5, cap: DashLineCap.round)
        i = i + 1
    }
    canvas.restore()
}
