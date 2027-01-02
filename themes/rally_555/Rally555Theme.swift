// Copyright (c) 2026 ZEE5Dash Contributors (GPL-3.0-only)
// Rally Subaru 555 v1.0 — Rally Blue & Yellow 10-LED Shift Bar + Gold-Rim Center Dial (1024x480)
// Pure visual rally layout (no car/livery/driver names), dynamic maxScaleKmh, full 7-gear + music + nitro

import Foundation

// @ninebot-theme
// id: rally_555
// name: Rally Subaru 555
// shortTag: RALLY
// subtitle: 拉力蓝黄 10 颗顶置换挡灯 + 金边居中大表 + 左右超大遥测卡 · 动态满刻度 · 七档映射
// author: Waynedotapk & MUSE
// appearance: dark
// brands: all
// screens: all
// tags: racing, mechanical, gear, music
// entry: drawRally555Theme
// nitroEntry: drawRally555Nitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let r5Rad: Double = 0.017453292519943295
private let r5Pi: Double = 3.141592653589793

private func r5ModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func r5GearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func r5GearColor(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 225.0, 25.0)
}

private func r5LockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func r5PtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos((deg - 90.0) * r5Rad)
}

private func r5PtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin((deg - 90.0) * r5Rad)
}

private func r5Arc(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0 - 90.0, endDeg: a1 - 90.0, color: col, lineWidth: w, cap: cap)
}

private func r5DrawSpeedDial(canvas: DashCanvas, s: TelemetrySnapshot, cx: Double, cy: Double, r: Double, mode: Int, nm: Double, t: Double) {
    let yl = rgba(255.0, 225.0, 25.0)
    let gd = rgba(245.0, 184.0, 46.0)
    let rd = rgba(226.0, 35.0, 26.0)
    let ink = rgba(248.0, 250.0, 252.0)
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 65 ? 15 : 20)

    canvas.fillCircle(cx: cx + 3.0, cy: cy + 6.0, radius: r + 8.0, color: rgba(0.0, 0.0, 0.0, 0.45))
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 7.0, color: gd)
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(8.0, 14.0, 31.0))
    r5Arc(canvas, cx, cy, r - 10.0, 81.0, 135.0, rgba(226.0, 35.0, 26.0, 0.92), 7.0, DashLineCap.butt)

    var ti = 0
    while ti <= 20 {
        let dg = -135.0 + toDouble(ti) * 13.5
        let major = ti % 2 == 0
        canvas.drawLine(
            x1: r5PtX(cx, r * (major ? 0.79 : 0.87), dg), y1: r5PtY(cy, r * (major ? 0.79 : 0.87), dg),
            x2: r5PtX(cx, r * 0.955, dg), y2: r5PtY(cy, r * 0.955, dg),
            color: withAlpha(ti >= 16 ? rd : ink, major ? 0.96 : 0.50), width: major ? 3.0 : 1.4, cap: DashLineCap.butt
        )
        ti = ti + 1
    }

    var nv = 0
    while nv <= maxInt {
        let pct = toDouble(nv) / scaleMax
        let dg = -135.0 + pct * 270.0
        canvas.drawText(
            text: "\(nv)", x: r5PtX(cx, r * 0.64, dg), y: r5PtY(cy, r * 0.64, dg),
            size: maxInt >= 120 ? 18.5 : 22.0, weight: DashFontWeight.heavy,
            color: pct >= 0.80 ? rd : ink, align: DashTextAlign.center, monoDigits: true
        )
        nv = nv + nStep
    }

    let frac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let ang = -135.0 + frac * 270.0 + nm * 2.2 * dSin(t * 50.0)
    canvas.drawLine(
        x1: r5PtX(cx, -r * 0.16, ang), y1: r5PtY(cy, -r * 0.16, ang),
        x2: r5PtX(cx, r * 0.77, ang), y2: r5PtY(cy, r * 0.77, ang),
        color: r5GearColor(mode), width: 5.5, cap: DashLineCap.round
    )
    canvas.fillCircle(cx: cx, cy: cy, radius: 12.5, color: gd)
    canvas.fillCircle(cx: cx, cy: cy, radius: 5.0, color: rgba(8.0, 14.0, 31.0))

    let lock = r5LockGlyph(mode)
    let mainText = lock != "" ? lock : "\(roundInt(dClamp(s.speedKmh, 0.0, 999.0)))"
    canvas.drawPill(rect: DashRect(x: cx - 80.0, y: cy + 26.0, width: 160.0, height: 84.0), fill: rgba(6.0, 10.0, 22.0, 0.94), stroke: withAlpha(r5GearColor(mode), 0.90), radius: 14.0)
    canvas.drawText(
        text: mainText, x: cx, y: cy + 68.0, size: 78.0, weight: DashFontWeight.heavy,
        color: lock != "" ? r5GearColor(mode) : rgba(255.0, 255.0, 255.0), align: DashTextAlign.center, monoDigits: true,
        glowColor: withAlpha(r5GearColor(mode), 0.50)
    )
    canvas.drawText(
        text: lock != "" ? r5GearName(mode) : "KM/H", x: cx, y: cy + 128.0, size: 15.5,
        weight: DashFontWeight.heavy, color: r5GearColor(mode), align: DashTextAlign.center, kern: 2.6
    )
}

private func r5DrawMusicCard(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, alpha: Double) {
    let x0 = 22.0
    let y0 = 74.0
    let w = 290.0
    let h = 364.0
    let yl = rgba(255.0, 225.0, 25.0, alpha)
    let white = rgba(248.0, 250.0, 255.0, alpha)
    let sub = rgba(147.0, 197.0, 253.0, alpha)

    canvas.drawPill(rect: DashRect(x: x0, y: y0, width: w, height: h), fill: rgba(9.0, 20.0, 48.0, 0.95 * alpha), stroke: yl, radius: 18.0)
    let asz = 74.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: x0 + 16.0 + asz * 0.5, cy: y0 + 16.0 + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawPill(rect: DashRect(x: x0 + 16.0, y: y0 + 16.0, width: asz, height: asz), fill: rgba(20.0, 44.0, 112.0, alpha), stroke: yl, radius: 10.0)
        canvas.drawText(text: "♪", x: x0 + 16.0 + asz * 0.5, y: y0 + 16.0 + asz * 0.54, size: 32.0, weight: DashFontWeight.heavy, color: yl, align: DashTextAlign.center)
    }
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : s.mediaTitle
    canvas.drawText(text: strWrapLine(titleRaw, 10, 0), x: x0 + 102.0, y: y0 + 38.0, size: 18.5, weight: DashFontWeight.bold, color: white, align: DashTextAlign.left)
    canvas.drawText(text: strWrapLine(s.mediaArtist, 14, 0), x: x0 + 102.0, y: y0 + 66.0, size: 13.5, weight: DashFontWeight.medium, color: sub, align: DashTextAlign.left)

    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.drawPill(rect: DashRect(x: x0 + 102.0, y: y0 + 82.0, width: w - 118.0, height: 5.0), fill: rgba(255.0, 255.0, 255.0, 0.18 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    if prog > 0.01 {
        canvas.drawPill(rect: DashRect(x: x0 + 102.0, y: y0 + 82.0, width: dMax(6.0, (w - 118.0) * prog), height: 5.0), fill: yl, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    }
    canvas.fillRect(rect: DashRect(x: x0 + 16.0, y: y0 + 110.0, width: w - 32.0, height: 1.2), color: rgba(255.0, 255.0, 255.0, 0.18 * alpha))

    let prev = ctx.fx.previousMediaTitle
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.36, 0.0, 1.0))
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 18, 0), x: x0 + 16.0, y: y0 + 144.0, size: 14.0, weight: DashFontWeight.medium, color: withAlpha(sub, 0.70 * alpha), align: DashTextAlign.left)
    }
    let l0 = strWrapLine(lyric, 10, 0)
    let l1 = strWrapLine(lyric, 10, 1)
    if strLen(l0) > 0 {
        canvas.drawText(text: l0, x: x0 + 16.0, y: y0 + 206.0, size: 26.0, weight: DashFontWeight.heavy, color: withAlpha(white, alpha * (0.3 + 0.7 * lFade)), align: DashTextAlign.left, glowColor: withAlpha(yl, 0.36 * alpha))
    }
    if strLen(l1) > 0 {
        canvas.drawText(text: l1, x: x0 + 16.0, y: y0 + 250.0, size: 26.0, weight: DashFontWeight.heavy, color: withAlpha(white, 0.94 * alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

private func r5Cinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.32, 0.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(11.0, 56.0, 168.0, 0.96 * a))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 136.0, width: 1024.0 * p, height: 12.0), color: rgba(255.0, 225.0, 25.0, 0.96 * a))
    canvas.fillRect(rect: DashRect(x: 1024.0 * (1.0 - p), y: 336.0, width: 1024.0 * p, height: 12.0), color: rgba(245.0, 184.0, 46.0, 0.96 * a))
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 238.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, a), align: DashTextAlign.center, kern: 8.0)
    canvas.drawText(text: "STAGE MODE · FULL THROTTLE", x: 512.0, y: 306.0, size: 19.0, weight: DashFontWeight.bold, color: rgba(255.0, 225.0, 25.0, a), align: DashTextAlign.center, kern: 4.5)
}

public func drawRally555Theme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "rally_555", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let mode = r5ModeFromGear(ctx.effectiveGear)
    let gearName = r5GearName(mode)
    let gearCol = r5GearColor(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isRegen = hasPower && kw < -0.05
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let frac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)

    let yl = rgba(255.0, 225.0, 25.0)
    let ice = rgba(147.0, 197.0, 253.0)
    let white = rgba(255.0, 255.0, 255.0)
    let kwCol = isRegen ? rgba(56.0, 189.0, 248.0) : gearCol

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(7.0, 34.0, 110.0))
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

    // Iconic WR Rally Blue + Translucent Yellow Swoosh + Solid Rally Yellow Bottom Stripe (ZERO text branding)
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0),
        x1: 0.0, y1: 0.0, x2: 1024.0, y2: 480.0,
        colors: [rgba(17.0, 70.0, 201.0), rgba(7.0, 34.0, 110.0)],
        locations: [0.0, 1.0]
    )
    let swoosh = DashPath()
    swoosh.moveTo(0.0, yBot - 98.0)
    swoosh.lineTo(1024.0, yBot - 144.0)
    swoosh.lineTo(1024.0, yBot)
    swoosh.lineTo(0.0, yBot)
    swoosh.close()
    canvas.fillPath(path: swoosh, color: withAlpha(yl, 0.16))
    canvas.fillRect(rect: DashRect(x: 0.0, y: yBot - 20.0, width: 1024.0, height: 20.0), color: yl)

    // Top 10-LED Rally Shift Bar
    canvas.drawPill(rect: DashRect(x: 232.0, y: 20.0, width: 560.0, height: 32.0), fill: rgba(9.0, 17.0, 36.0), stroke: withAlpha(yl, 0.55), radius: 16.0)
    let loadFrac = dMax(dClamp(dMax(0.0, kw) / 5.5, 0.0, 1.0), frac * 0.90)
    let lit = nm > 0.3 ? 10 : (isRegen ? roundInt(dClamp(-kw / 2.5, 0.0, 1.0) * 10.0) : roundInt(loadFrac * 10.0))
    var li = 0
    while li < 10 {
        let lx = 266.0 + toDouble(li) * 54.5
        let baseCol = isRegen ? rgba(56.0, 189.0, 248.0) : gearCol
        if li < lit {
            canvas.fillCircle(cx: lx, cy: 36.0, radius: 12.0, color: withAlpha(baseCol, 0.25))
            canvas.fillCircle(cx: lx, cy: 36.0, radius: 8.5, color: baseCol)
        } else {
            canvas.fillCircle(cx: lx, cy: 36.0, radius: 8.0, color: withAlpha(baseCol, 0.20))
        }
        li = li + 1
    }

    // Center Enlarged Gold-Rim Rally Speedometer (r=172)
    r5DrawSpeedDial(canvas, s, cx: 512.0, cy: 260.0, r: 172.0, mode: mode, nm: nm, t: t)

    // Left Card: Gear + Power + Voltage + Trip <-> Music Stage
    let aRide = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aRide > 0.02 {
        canvas.drawPill(rect: DashRect(x: 22.0, y: 74.0, width: 290.0, height: 364.0), fill: rgba(7.0, 15.0, 36.0, 0.90 * aRide), stroke: withAlpha(yl, 0.48 * aRide), radius: 18.0)
        canvas.drawText(
            text: gearName, x: 44.0, y: 112.0,
            size: strLen(gearName) > 8 ? 25.0 : 34.0,
            weight: DashFontWeight.heavy, color: withAlpha(r5GearColor(mode), aRide),
            align: DashTextAlign.left, skew: 0.14
        )
        canvas.fillRect(rect: DashRect(x: 44.0, y: 142.0, width: 246.0, height: 1.5), color: withAlpha(gearCol, 0.80 * aRide))
        canvas.drawText(text: isRegen ? "REGEN POWER" : "POWER OUTPUT", x: 44.0, y: 178.0, size: 14.0, weight: DashFontWeight.bold, color: withAlpha(ice, aRide), align: DashTextAlign.left, kern: 1.8)
        let kwStr = isRegen ? "-\(fmt1(dAbs(kw))) kW" : "\(fmt1(dMax(0.0, kw))) kW"
        canvas.drawText(text: kwStr, x: 44.0, y: 224.0, size: 46.0, weight: DashFontWeight.heavy, color: withAlpha(kwCol, aRide), align: DashTextAlign.left, monoDigits: true)
        canvas.drawText(text: "PACK VOLTAGE", x: 44.0, y: 288.0, size: 14.0, weight: DashFontWeight.bold, color: withAlpha(ice, aRide), align: DashTextAlign.left, kern: 1.8)
        var voltStr = "-- V"
        if let v = ctx.battery.voltageVolts { voltStr = "\(fmt1(v)) V" }
        canvas.drawText(text: voltStr, x: 44.0, y: 326.0, size: 34.0, weight: DashFontWeight.heavy, color: withAlpha(white, aRide), align: DashTextAlign.left, monoDigits: true)
        canvas.drawText(text: "TRIP \(fmt1(s.displayedTripDistanceKm)) km", x: 44.0, y: 398.0, size: 20.0, weight: DashFontWeight.bold, color: rgba(203.0, 213.0, 225.0, aRide), align: DashTextAlign.left, monoDigits: true)
    }
    let aMus = smoothstep(dClamp((musicMix - 0.25) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        r5DrawMusicCard(canvas, ctx, s, alpha: aMus)
    }

    // Right Card: Giant Battery + Range + Clock + Max Scale
    canvas.drawPill(rect: DashRect(x: 712.0, y: 74.0, width: 290.0, height: 364.0), fill: rgba(7.0, 15.0, 36.0, 0.90), stroke: withAlpha(yl, 0.48), radius: 18.0)
    let batPct = ctx.battery.percent ?? 0
    let low = ctx.battery.hasData && batPct <= 20
    let batStr = ctx.battery.hasData ? "\(batPct)%" : "--"
    canvas.drawText(text: "BATTERY", x: 734.0, y: 108.0, size: 14.0, weight: DashFontWeight.bold, color: ice, align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: batStr, x: 734.0, y: 158.0, size: 62.0, weight: DashFontWeight.heavy, color: low ? rgba(255.0, 72.0, 82.0) : white, align: DashTextAlign.left, monoDigits: true)
    canvas.drawPill(rect: DashRect(x: 734.0, y: 200.0, width: 246.0, height: 16.0), fill: rgba(23.0, 37.0, 84.0), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 8.0)
    if ctx.battery.hasData && batPct > 0 {
        let bw = dMax(12.0, 246.0 * dClamp(toDouble(batPct) / 100.0, 0.0, 1.0))
        canvas.drawPill(rect: DashRect(x: 734.0, y: 200.0, width: bw, height: 16.0), fill: low ? rgba(255.0, 72.0, 82.0) : yl, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 8.0)
    }

    canvas.drawText(text: "EST. RANGE", x: 734.0, y: 268.0, size: 14.0, weight: DashFontWeight.bold, color: ice, align: DashTextAlign.left, kern: 2.0)
    var rngStr = "-- km"
    if let rKm = s.vehicleRangeKm { rngStr = "\(roundInt(rKm)) km" }
    canvas.drawText(text: rngStr, x: 734.0, y: 316.0, size: 46.0, weight: DashFontWeight.heavy, color: yl, align: DashTextAlign.left, monoDigits: true)

    canvas.drawText(text: snapshotClockText(s), x: 734.0, y: 398.0, size: 22.0, weight: DashFontWeight.heavy, color: rgba(226.0, 232.0, 240.0), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: "MAX \(roundInt(scaleMax))", x: 980.0, y: 398.0, size: 15.0, weight: DashFontWeight.bold, color: ice, align: DashTextAlign.right, monoDigits: true)

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        r5Cinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawRally555Nitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let yl = rgba(255.0, 225.0, 25.0)
    let gd = rgba(245.0, 184.0, 46.0)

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
        let ph = dRem(nt * 1.2 + toDouble(k) * 0.5, 1.0)
        let ra = nm * (1.0 - ph) * 0.88
        r5Arc(canvas, 512.0, 260.0, 180.0 + ph * 42.0, -135.0, 135.0, withAlpha(k == 0 ? yl : gd, ra), 5.0, DashLineCap.round)
        k = k + 1
    }
    var i = 0
    while i < 8 {
        let ph = dRem(nt * 2.3 + hashUnit(i + 2, 13), 1.0)
        let y = 76.0 + toDouble(i) * 48.0
        let x = -180.0 + ph * 1380.0
        canvas.drawLine(x1: dMax(0.0, x), y1: y, x2: dMin(1024.0, x + 160.0), y2: y, color: withAlpha(yl, 0.72 * nm * dSin(r5Pi * ph)), width: 3.0, cap: DashLineCap.round)
        i = i + 1
    }
    canvas.restore()
}
