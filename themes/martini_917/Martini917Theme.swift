// Copyright (c) 2026 ZEE5Dash Contributors (GPL-3.0-only)
// Martini Porsche 917 v1.0 — MARTINI RACING · PORSCHE 917 (1971 Le Mans) for ZEEHO AE5i (1024x480)
// Big-legibility 6.2" TFT edition: Martini tri-stripe ivory frame + dark Porsche triple-dial binnacle

import Foundation

// @ninebot-theme
// id: martini_917
// name: Martini Porsche 917
// shortTag: 917
// subtitle: MARTINI RACING · PORSCHE 917 · 象牙白三色赛车带 + 黑色三联大表舱 · 动态满刻度 · 七档映射
// author: Waynedotapk & MUSE
// appearance: light
// brands: all
// screens: all
// tags: racing, mechanical, gear, music
// entry: drawMartini917Theme
// nitroEntry: drawMartini917Nitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let maRad: Double = 0.017453292519943295
private let maPi: Double = 3.141592653589793

private func maModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func maGearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func maGearColor(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(226.0, 35.0, 26.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func maLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func maPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos((deg - 90.0) * maRad)
}

private func maPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin((deg - 90.0) * maRad)
}

private func maArc(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0 - 90.0, endDeg: a1 - 90.0, color: col, lineWidth: w, cap: cap)
}

private func maDrawPowerGauge(canvas: DashCanvas, cx: Double, cy: Double, r: Double, kw: Double, isRegen: Bool, alpha: Double, nm: Double, t: Double, mode: Int) {
    let red = rgba(226.0, 35.0, 26.0)
    let regen = rgba(46.0, 228.0, 162.0)
    let chrome = rgba(202.0, 208.0, 216.0)
    let ink = rgba(240.0, 244.0, 248.0)

    canvas.fillCircle(cx: cx, cy: cy, radius: r + 5.0, color: withAlpha(chrome, alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(11.0, 12.0, 15.0, alpha))
    maArc(canvas, cx, cy, r - 8.0, -135.0, -105.0, withAlpha(regen, 0.78 * alpha), 5.0, DashLineCap.butt)
    maArc(canvas, cx, cy, r - 8.0, 95.0, 135.0, withAlpha(red, 0.88 * alpha), 5.0, DashLineCap.butt)

    var ti = 0
    while ti <= 12 {
        let dg = -105.0 + toDouble(ti) * 20.0
        let major = ti % 2 == 0
        canvas.drawLine(
            x1: maPtX(cx, r * (major ? 0.80 : 0.88), dg), y1: maPtY(cy, r * (major ? 0.80 : 0.88), dg),
            x2: maPtX(cx, r * 0.95, dg), y2: maPtY(cy, r * 0.95, dg),
            color: withAlpha(ti >= 10 ? red : ink, (major ? 0.94 : 0.55) * alpha), width: major ? 2.4 : 1.2, cap: DashLineCap.butt
        )
        if major {
            canvas.drawText(
                text: "\(ti / 2)", x: maPtX(cx, r * 0.64, dg), y: maPtY(cy, r * 0.64, dg),
                size: 16.0, weight: DashFontWeight.bold, color: withAlpha(ti >= 10 ? red : ink, alpha),
                align: DashTextAlign.center, monoDigits: true
            )
        }
        ti = ti + 1
    }

    canvas.drawText(text: "POWER", x: cx, y: cy - r * 0.28, size: 12.0, weight: DashFontWeight.bold, color: withAlpha(rgba(160.0, 170.0, 184.0), alpha), align: DashTextAlign.center, kern: 2.0)

    let dgNeedle = isRegen
        ? -105.0 - dClamp(-kw / 1.5, 0.0, 1.0) * 30.0
        : -105.0 + dClamp(kw / 6.0, 0.0, 1.0) * 240.0
    let ang = dgNeedle + nm * 2.0 * dSin(t * 45.0)
    canvas.drawLine(
        x1: maPtX(cx, -r * 0.16, ang), y1: maPtY(cy, -r * 0.16, ang),
        x2: maPtX(cx, r * 0.78, ang), y2: maPtY(cy, r * 0.78, ang),
        color: withAlpha(isRegen ? regen : maGearColor(mode), alpha), width: 4.0, cap: DashLineCap.round
    )
    canvas.fillCircle(cx: cx, cy: cy, radius: 9.0, color: withAlpha(chrome, alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: 4.0, color: rgba(12.0, 13.0, 16.0, alpha))

    let kwText = isRegen ? "-\(fmt1(dAbs(kw)))" : fmt1(dMax(0.0, kw))
    canvas.drawText(text: kwText, x: cx, y: cy + r * 0.44, size: 28.0, weight: DashFontWeight.heavy, color: withAlpha(isRegen ? regen : ink, alpha), align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "kW", x: cx, y: cy + r * 0.68, size: 12.0, weight: DashFontWeight.bold, color: withAlpha(isRegen ? regen : maGearColor(mode), alpha), align: DashTextAlign.center, kern: 1.5)
}

private func maDrawBatteryGauge(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, cx: Double, cy: Double, r: Double) {
    let pctInt = ctx.battery.percent ?? 0
    let pct = ctx.battery.hasData ? dClamp(toDouble(pctInt), 0.0, 100.0) : 0.0
    let low = ctx.battery.hasData && pctInt <= 20
    let blue = rgba(79.0, 168.0, 222.0)
    let red = rgba(226.0, 35.0, 26.0)
    let chrome = rgba(202.0, 208.0, 216.0)
    let ink = rgba(244.0, 246.0, 250.0)
    let acc = low ? red : blue

    canvas.fillCircle(cx: cx, cy: cy, radius: r + 5.0, color: chrome)
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(11.0, 12.0, 15.0))
    maArc(canvas, cx, cy, r - 9.0, -135.0, 135.0, rgba(255.0, 255.0, 255.0, 0.14), 7.0, DashLineCap.round)
    if pct > 0.5 {
        maArc(canvas, cx, cy, r - 9.0, -135.0, -135.0 + (pct / 100.0) * 270.0, acc, 7.0, DashLineCap.round)
    }

    canvas.drawText(text: "BATTERY", x: cx, y: cy - r * 0.42, size: 12.5, weight: DashFontWeight.bold, color: rgba(164.0, 174.0, 188.0), align: DashTextAlign.center, kern: 2.0)
    let batStr = ctx.battery.hasData ? "\(pctInt)%" : "--"
    canvas.drawText(text: batStr, x: cx, y: cy - 2.0, size: 42.0, weight: DashFontWeight.heavy, color: low ? red : ink, align: DashTextAlign.center, monoDigits: true)
    var rngStr = "-- km"
    if let rKm = s.vehicleRangeKm { rngStr = "\(roundInt(rKm)) km" }
    canvas.drawText(text: rngStr, x: cx, y: cy + r * 0.40, size: 20.0, weight: DashFontWeight.bold, color: blue, align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "RANGE", x: cx, y: cy + r * 0.64, size: 11.0, weight: DashFontWeight.bold, color: rgba(154.0, 164.0, 178.0), align: DashTextAlign.center, kern: 2.0)
}

private func maDrawCenterSpeed(canvas: DashCanvas, s: TelemetrySnapshot, cx: Double, cy: Double, r: Double, mode: Int, nm: Double, t: Double) {
    let red = rgba(226.0, 35.0, 26.0)
    let chrome = rgba(214.0, 220.0, 228.0)
    let ink = rgba(248.0, 250.0, 255.0)
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 65 ? 15 : 20)

    canvas.fillCircle(cx: cx, cy: cy, radius: r + 7.0, color: chrome)
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 2.0, color: rgba(34.0, 36.0, 42.0))
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(9.0, 10.0, 13.0))

    maArc(canvas, cx, cy, r - 9.0, 81.0, 135.0, withAlpha(red, 0.88), 6.0, DashLineCap.butt)

    var ti = 0
    while ti <= 20 {
        let dg = -135.0 + toDouble(ti) * 13.5
        let major = ti % 2 == 0
        canvas.drawLine(
            x1: maPtX(cx, r * (major ? 0.81 : 0.88), dg), y1: maPtY(cy, r * (major ? 0.81 : 0.88), dg),
            x2: maPtX(cx, r * 0.955, dg), y2: maPtY(cy, r * 0.955, dg),
            color: withAlpha(ti >= 16 ? red : ink, major ? 0.95 : 0.50), width: major ? 2.6 : 1.3, cap: DashLineCap.butt
        )
        ti = ti + 1
    }

    var nv = 0
    while nv <= maxInt {
        let pct = toDouble(nv) / scaleMax
        let dg = -135.0 + pct * 270.0
        canvas.drawText(
            text: "\(nv)", x: maPtX(cx, r * 0.66, dg), y: maPtY(cy, r * 0.66, dg),
            size: maxInt >= 120 ? 15.0 : 17.5, weight: DashFontWeight.bold,
            color: pct >= 0.80 ? red : ink, align: DashTextAlign.center, monoDigits: true
        )
        nv = nv + nStep
    }

    canvas.drawText(text: "PORSCHE 917", x: cx, y: cy - r * 0.30, size: 12.5, weight: DashFontWeight.bold, color: rgba(164.0, 174.0, 188.0), align: DashTextAlign.center, kern: 2.2)

    let frac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let ang = -135.0 + frac * 270.0 + nm * 2.0 * dSin(t * 49.0)
    canvas.drawLine(
        x1: maPtX(cx, -r * 0.16, ang), y1: maPtY(cy, -r * 0.16, ang),
        x2: maPtX(cx, r * 0.78, ang), y2: maPtY(cy, r * 0.78, ang),
        color: maGearColor(mode), width: 4.8, cap: DashLineCap.round
    )
    canvas.fillCircle(cx: cx, cy: cy, radius: 11.0, color: chrome)
    canvas.fillCircle(cx: cx, cy: cy, radius: 4.5, color: rgba(12.0, 13.0, 16.0))

    let lock = maLockGlyph(mode)
    let mainText = lock != "" ? lock : "\(roundInt(dClamp(s.speedKmh, 0.0, 999.0)))"
    canvas.drawPill(
        rect: DashRect(x: cx - 72.0, y: cy + 26.0, width: 144.0, height: 80.0),
        fill: rgba(7.0, 8.0, 11.0, 0.92), stroke: withAlpha(maGearColor(mode), 0.90), radius: 12.0
    )
    canvas.drawText(
        text: mainText, x: cx, y: cy + 66.0, size: 68.0, weight: DashFontWeight.heavy,
        color: lock != "" ? maGearColor(mode) : ink, align: DashTextAlign.center, monoDigits: true,
        glowColor: withAlpha(maGearColor(mode), 0.50)
    )
    canvas.drawText(
        text: lock != "" ? maGearName(mode) : "KM/H", x: cx, y: cy + 120.0, size: 13.5,
        weight: DashFontWeight.bold, color: maGearColor(mode), align: DashTextAlign.center, kern: 2.4
    )
}

private func maDrawMusicCard(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, alpha: Double) {
    let x0 = 42.0
    let y0 = 98.0
    let w = 312.0
    let h = 248.0
    let white = rgba(248.0, 250.0, 255.0, alpha)
    let sub = rgba(164.0, 182.0, 206.0, alpha)
    let blue = rgba(79.0, 168.0, 222.0, alpha)
    let red = rgba(226.0, 35.0, 26.0, alpha)

    canvas.drawPill(rect: DashRect(x: x0, y: y0, width: w, height: h), fill: rgba(18.0, 22.0, 30.0, 0.96 * alpha), stroke: withAlpha(blue, 0.55 * alpha), radius: 14.0)

    let asz = 74.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: x0 + 16.0 + asz * 0.5, cy: y0 + 16.0 + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawPill(rect: DashRect(x: x0 + 16.0, y: y0 + 16.0, width: asz, height: asz), fill: rgba(22.0, 38.0, 92.0, alpha), stroke: red, radius: 8.0)
        canvas.drawText(text: "917", x: x0 + 16.0 + asz * 0.5, y: y0 + 16.0 + asz * 0.52, size: 22.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.center)
    }
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : s.mediaTitle
    canvas.drawText(text: strWrapLine(titleRaw, 10, 0), x: x0 + 102.0, y: y0 + 38.0, size: 18.0, weight: DashFontWeight.bold, color: white, align: DashTextAlign.left)
    canvas.drawText(text: strWrapLine(s.mediaArtist, 14, 0), x: x0 + 102.0, y: y0 + 64.0, size: 13.0, weight: DashFontWeight.medium, color: sub, align: DashTextAlign.left)

    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.drawPill(rect: DashRect(x: x0 + 102.0, y: y0 + 82.0, width: w - 118.0, height: 4.5), fill: rgba(255.0, 255.0, 255.0, 0.2 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.0)
    if prog > 0.01 {
        canvas.drawPill(rect: DashRect(x: x0 + 102.0, y: y0 + 82.0, width: dMax(6.0, (w - 118.0) * prog), height: 4.5), fill: red, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.0)
    }

    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.36, 0.0, 1.0))
    let l0 = strWrapLine(lyric, 12, 0)
    let l1 = strWrapLine(lyric, 12, 1)
    if strLen(l0) > 0 {
        canvas.drawText(text: l0, x: x0 + 16.0, y: y0 + 150.0, size: 24.0, weight: DashFontWeight.heavy, color: withAlpha(white, alpha * (0.3 + 0.7 * lFade)), align: DashTextAlign.left, glowColor: withAlpha(blue, 0.32 * alpha))
    }
    if strLen(l1) > 0 {
        canvas.drawText(text: l1, x: x0 + 16.0, y: y0 + 188.0, size: 24.0, weight: DashFontWeight.heavy, color: withAlpha(white, 0.94 * alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

private func maCinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.32, 0.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(22.0, 38.0, 92.0, 0.94 * a))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 120.0, width: 1024.0 * p, height: 22.0), color: rgba(79.0, 168.0, 222.0, 0.95 * a))
    canvas.fillRect(rect: DashRect(x: 1024.0 * (1.0 - p), y: 344.0, width: 1024.0 * p, height: 22.0), color: rgba(226.0, 35.0, 26.0, 0.95 * a))
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 236.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, a), align: DashTextAlign.center, kern: 8.0)
    canvas.drawText(text: "MARTINI RACING · PORSCHE 917 · 1971", x: 512.0, y: 304.0, size: 19.0, weight: DashFontWeight.bold, color: rgba(244.0, 242.0, 236.0, a), align: DashTextAlign.center, kern: 4.0)
}

private func maDigit(_ ch: String) -> Int {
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

private func maLeMansSkyMode(_ clockStr: String, _ shift: Double) -> Int {
    if strLen(clockStr) < 5 { return 1 }
    let h = maDigit(strCharAt(clockStr, 0)) * 10 + maDigit(strCharAt(clockStr, 1))
    let m = maDigit(strCharAt(clockStr, 3)) * 10 + maDigit(strCharAt(clockStr, 4))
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

public func drawMartini917Theme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "martini_917", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let mode = maModeFromGear(ctx.effectiveGear)
    let gearName = maGearName(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isRegen = hasPower && kw < -0.03
    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)

    let ivory = rgba(244.0, 242.0, 236.0)
    let navy = rgba(22.0, 38.0, 92.0)
    let lBlue = rgba(79.0, 168.0, 222.0)
    let red = rgba(226.0, 35.0, 26.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: ivory)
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

    // Iconic Ivory body + bottom Martini tri-stripe + Le Mans 24h diurnal lighting
    let lmMode = maLeMansSkyMode(snapshotClockText(s), ctx.fx.seasonSunShiftHours)
    let bodyCol = lmMode == 3 ? rgba(24.0, 29.0, 42.0) : (lmMode == 2 ? rgba(238.0, 224.0, 212.0) : (lmMode == 0 ? rgba(246.0, 236.0, 226.0) : ivory))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: bodyCol)
    if lmMode == 0 {
        canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: yTop, width: 1024.0, height: 96.0 - yTop), x1: 0.0, y1: yTop, x2: 0.0, y2: 96.0, colors: [rgba(255.0, 178.0, 122.0, 0.24), rgba(255.0, 178.0, 122.0, 0.0)])
    } else if lmMode == 2 {
        canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: yTop, width: 1024.0, height: 96.0 - yTop), x1: 0.0, y1: yTop, x2: 0.0, y2: 96.0, colors: [rgba(255.0, 108.0, 74.0, 0.26), rgba(255.0, 108.0, 74.0, 0.0)])
    } else if lmMode == 3 {
        canvas.drawRadialGlow(cx: 512.0, cy: yTop + 36.0, radius: 420.0, innerColor: rgba(79.0, 168.0, 222.0, 0.22), outerColor: rgba(0.0, 0.0, 0.0, 0.0))
    }
    canvas.fillRect(rect: DashRect(x: 0.0, y: yBot - 48.0, width: 1024.0, height: 14.0), color: navy)
    canvas.fillRect(rect: DashRect(x: 0.0, y: yBot - 30.0, width: 1024.0, height: 14.0), color: lBlue)
    canvas.fillRect(rect: DashRect(x: 0.0, y: yBot - 12.0, width: 1024.0, height: 12.0), color: red)

    // Bold Top Branding: MARTINI RACING · PORSCHE 917 (auto-contrasts in Le Mans night stint!)
    let titleCol = lmMode == 3 ? rgba(242.0, 246.0, 255.0) : navy
    let subCol = lmMode == 3 ? rgba(160.0, 178.0, 206.0) : rgba(92.0, 102.0, 118.0)
    canvas.drawText(text: "MARTINI RACING · PORSCHE 917", x: 32.0, y: 36.0, size: 22.0, weight: DashFontWeight.heavy, color: titleCol, align: DashTextAlign.left, skew: 0.12, kern: 2.2)
    canvas.drawText(text: "LE MANS 1971", x: 32.0, y: 60.0, size: 12.5, weight: DashFontWeight.bold, color: subCol, align: DashTextAlign.left, kern: 2.6)

    // Top-right Gear pill + iconic M roundel
    let gpCol = maGearColor(mode)
    canvas.drawPill(rect: DashRect(x: 696.0, y: 16.0, width: 230.0, height: 42.0), fill: gpCol, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 21.0)
    canvas.drawText(text: gearName, x: 811.0, y: 40.0, size: strLen(gearName) > 8 ? 17.5 : 21.0, weight: DashFontWeight.heavy, color: (mode == -1 || mode == 4) ? rgba(255.0, 255.0, 255.0) : navy, align: DashTextAlign.center, kern: 2.0)
    canvas.fillCircle(cx: 966.0, cy: 38.0, radius: 24.0, color: red)
    canvas.drawArc(cx: 966.0, cy: 38.0, radius: 24.0, startDeg: 0.0, endDeg: 360.0, color: navy, lineWidth: 2.5, cap: DashLineCap.butt)
    canvas.setFontDesign(design: DashFontDesign.serifOS)
    canvas.drawText(text: "M", x: 966.0, y: 42.0, size: 28.0, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0), align: DashTextAlign.center, skew: 0.14)
    canvas.setFontDesign(design: DashFontDesign.mecha)

    // Central Dark Porsche 917 Binnacle
    canvas.drawPill(rect: DashRect(x: 24.0, y: 76.0, width: 976.0, height: 344.0), fill: rgba(13.0, 15.0, 19.0), stroke: rgba(46.0, 52.0, 62.0), radius: 18.0)

    let centerCx = dLerp(512.0, 542.0, musicMix)
    let centerR = dLerp(144.0, 136.0, musicMix)
    let rightCx = dLerp(848.0, 862.0, musicMix)
    let rightR = dLerp(116.0, 110.0, musicMix)

    let aDial = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aDial > 0.02 {
        maDrawPowerGauge(canvas, cx: 176.0, cy: 222.0, r: 116.0, kw: kw, isRegen: isRegen, alpha: aDial, nm: nm, t: t, mode: mode)
    }
    let aMus = smoothstep(dClamp((musicMix - 0.25) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        maDrawMusicCard(canvas, ctx, s, alpha: aMus)
    }

    maDrawCenterSpeed(canvas, s, cx: centerCx, cy: 224.0, r: centerR, mode: mode, nm: nm, t: t)
    maDrawBatteryGauge(canvas, ctx, s, cx: rightCx, cy: 222.0, r: rightR)

    // Bottom Binnacle Big Telemetry Strip
    canvas.fillRect(rect: DashRect(x: 48.0, y: 364.0, width: 928.0, height: 1.2), color: rgba(255.0, 255.0, 255.0, 0.14))
    var voltStr = "-- V"
    if let v = ctx.battery.voltageVolts { voltStr = "\(fmt1(v)) V" }
    let kwStr = "\(fmt1(dAbs(kw))) kW"
    let tripStr = "\(fmt1(s.displayedTripDistanceKm)) km"
    canvas.drawText(text: "POWER \(kwStr)", x: 64.0, y: 394.0, size: 18.0, weight: DashFontWeight.bold, color: rgba(236.0, 240.0, 246.0), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: "VOLT \(voltStr)", x: 356.0, y: 394.0, size: 18.0, weight: DashFontWeight.bold, color: lBlue, align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: "TRIP \(tripStr)", x: 642.0, y: 394.0, size: 18.0, weight: DashFontWeight.bold, color: rgba(236.0, 240.0, 246.0), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: snapshotClockText(s), x: 960.0, y: 394.0, size: 19.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0), align: DashTextAlign.right, monoDigits: true)

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        maCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawMartini917Nitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let red = rgba(226.0, 35.0, 26.0)
    let blue = rgba(79.0, 168.0, 222.0)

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
    while k < 3 {
        let ph = dRem(nt * 1.1 + toDouble(k) * 0.33, 1.0)
        let ra = nm * (1.0 - ph) * 0.85
        maArc(canvas, 512.0, 224.0, 152.0 + ph * 40.0, -135.0, 135.0, withAlpha(k % 2 == 0 ? red : blue, ra), 4.5, DashLineCap.round)
        k = k + 1
    }
    var i = 0
    while i < 10 {
        let ph = dRem(nt * 2.1 + hashUnit(i + 5, 11), 1.0)
        let y = nYBot - 46.0 + toDouble(i % 3) * 18.0
        let x = -180.0 + ph * 1380.0
        canvas.drawLine(x1: dMax(0.0, x), y1: y, x2: dMin(1024.0, x + 160.0), y2: y, color: rgba(255.0, 255.0, 255.0, 0.88 * nm * dSin(maPi * ph)), width: 3.5, cap: DashLineCap.round)
        i = i + 1
    }
    canvas.restore()
}
