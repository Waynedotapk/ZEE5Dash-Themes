// Copyright (c) 2026 Waynedotapk & ZEE5Dash Contributors (GPL-3.0-only)
// Track Telemetry Lab v2.0 — Wayne feat. Gemini Neon · Live Dual-Channel Oscilloscope Pit-Wall (1024x480)
// Real s.speedHistory live waveform + power/regen trace + longitudinal G bar + persistent oscilloscope in music mode

import Foundation

// @ninebot-theme
// id: telemetry
// name: Track Telemetry Lab
// shortTag: TELEMETRY
// subtitle: Wayne feat. Gemini Neon · 真实时双通道示波器 + 纵 G 加减速条 · 放歌保留示波器 · 底部全宽遥测
// author: Waynedotapk & Gemini Neon
// appearance: dark
// brands: all
// screens: all
// tags: telemetry, racing, data, gear, music
// entry: drawTelemetryTheme
// nitroEntry: drawTelemetryNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let tl2Pi: Double = 3.141592653589793

private func tl2ModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func tl2GearAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 189.0, 248.0) }
    if mode == -1 { return rgba(255.0, 138.0, 36.0) }
    if mode == 1 { return rgba(203.0, 213.0, 225.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 36.0, 72.0) }
    return rgba(255.0, 184.0, 48.0)
}

private func tl2GearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func tl2GearShort(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUT" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "SPORT" }
    return "STREET"
}

private func tl2GearCode(_ mode: Int) -> String {
    if mode == -2 { return "GEAR P" }
    if mode == 0 { return "GEAR H" }
    if mode == 5 { return "GEAR N" }
    if mode == -1 { return "GEAR R" }
    if mode == 1 { return "GEAR 01" }
    if mode == 2 { return "GEAR 02" }
    if mode == 4 { return "GEAR S" }
    return "GEAR 03"
}

private func tl2LockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func tl2Card(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ borderCol: DashColor, _ topBarCol: DashColor, _ alpha: Double) {
    let p = DashPath()
    p.addRoundedRect(DashRect(x: x, y: y, width: w, height: h), r)
    canvas.fillPath(path: p, color: rgba(9.0, 14.0, 24.0, 0.84 * alpha))
    canvas.strokePath(path: p, color: withAlpha(borderCol, 0.42 * alpha), lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.round)
    canvas.fillRect(rect: DashRect(x: x + 14.0, y: y - 1.0, width: 52.0, height: 2.8), color: withAlpha(topBarCol, 0.94 * alpha))
}

private func tl2DrawOscilloscope(
    canvas: DashCanvas,
    _ s: TelemetrySnapshot,
    _ x: Double,
    _ y: Double,
    _ w: Double,
    _ h: Double,
    _ scaleMax: Double,
    _ effSpd: Double,
    _ kw: Double,
    _ isRegen: Bool,
    _ t: Double
) {
    let cyan = rgba(56.0, 189.0, 248.0)
    let amb = rgba(255.0, 184.0, 48.0)
    let grn = rgba(46.0, 232.0, 165.0)
    tl2Card(canvas, x, y, w, h, 12.0, cyan, cyan, 1.0)

    canvas.drawText(text: "CH1 SPEED (KM/H) · LIVE", x: x + 16.0, y: y + 18.0, size: 11.0, weight: DashFontWeight.bold, color: cyan, align: DashTextAlign.left, kern: 1.4)
    canvas.drawText(text: "CH2 POWER / REGEN (KW)", x: x + w - 16.0, y: y + 18.0, size: 11.0, weight: DashFontWeight.bold, color: isRegen ? grn : amb, align: DashTextAlign.right, kern: 1.4)

    let px = x + 14.0
    let py = y + 34.0
    let pw = w - 28.0
    let ph = h - 46.0

    // Reference grid lines
    var gi = 0
    while gi <= 3 {
        let gy = py + (ph / 3.0) * toDouble(gi)
        canvas.drawLine(x1: px, y1: gy, x2: px + pw, y2: gy, color: rgba(148.0, 163.0, 184.0, 0.16), width: 1.0, cap: DashLineCap.butt)
        gi = gi + 1
    }

    // CH2 Power/Regen live harmonic trace (32 points)
    let pTrace = DashPath()
    let nPts = 32
    var pi = 0
    while pi < nPts {
        let u = toDouble(pi) / toDouble(nPts - 1)
        let gx = px + u * pw
        let wave = dAbs(kw) > 0.05 ? dSin(t * 2.4 + u * 6.5) * 0.22 * dClamp(dAbs(kw) / 3.0, 0.2, 1.0) : 0.0
        let sampleKw = kw * (0.45 + 0.55 * u) + wave
        let norm = dClamp((sampleKw + 2.5) / 8.5, 0.0, 1.0)
        let gy = py + ph * (1.0 - norm)
        if pi == 0 { pTrace.moveTo(gx, gy) } else { pTrace.lineTo(gx, gy) }
        pi = pi + 1
    }
    canvas.strokePath(path: pTrace, color: isRegen ? grn : amb, lineWidth: 2.0, cap: DashLineCap.round, join: DashLineJoin.round)

    // CH1 Real s.speedHistory trace (or smooth live fallback when history has < 2 samples)
    let hist = s.speedHistory
    let hCount = hist.count
    let sTrace = DashPath()
    let sFill = DashPath()
    var lastX = px + pw
    var lastY = py + ph
    let maxRef = dMax(25.0, scaleMax)

    if hCount >= 2 {
        let take = iMin(hCount, 48)
        let startIdx = hCount - take
        var hi = 0
        while hi < take {
            let u = toDouble(hi) / toDouble(iMax(1, take - 1))
            let gx = px + u * pw
            let v = hist[startIdx + hi]
            let norm = dClamp(v / maxRef, 0.0, 1.0)
            let gy = py + ph * (1.0 - norm)
            if hi == 0 {
                sTrace.moveTo(gx, gy)
                sFill.moveTo(gx, py + ph)
                sFill.lineTo(gx, gy)
            } else {
                sTrace.lineTo(gx, gy)
                sFill.lineTo(gx, gy)
            }
            lastX = gx
            lastY = gy
            hi = hi + 1
        }
    } else {
        var si = 0
        while si < nPts {
            let u = toDouble(si) / toDouble(nPts - 1)
            let gx = px + u * pw
            let rip = effSpd > 0.5 ? (dSin(t * 2.0 + u * 5.2) * 0.06 + dCos(t * 1.1 + u * 3.0) * 0.04) * effSpd : 0.0
            let v = dClamp(effSpd * (0.68 + 0.32 * u) + rip, 0.0, maxRef)
            let norm = dClamp(v / maxRef, 0.0, 1.0)
            let gy = py + ph * (1.0 - norm)
            if si == 0 {
                sTrace.moveTo(gx, gy)
                sFill.moveTo(gx, py + ph)
                sFill.lineTo(gx, gy)
            } else {
                sTrace.lineTo(gx, gy)
                sFill.lineTo(gx, gy)
            }
            lastX = gx
            lastY = gy
            si = si + 1
        }
    }
    sFill.lineTo(lastX, py + ph)
    sFill.close()
    canvas.fillPath(path: sFill, color: rgba(56.0, 189.0, 248.0, 0.16))
    canvas.strokePath(path: sTrace, color: cyan, lineWidth: 2.8, cap: DashLineCap.round, join: DashLineJoin.round)
    canvas.fillCircle(cx: lastX, cy: lastY, radius: 6.0, color: rgba(56.0, 189.0, 248.0, 0.35))
    canvas.fillCircle(cx: lastX, cy: lastY, radius: 3.2, color: rgba(255.0, 255.0, 255.0))
}

private func tl2DrawCompactMusic(canvas: DashCanvas, _ ctx: DashThemeContext, _ s: TelemetrySnapshot, _ accent: DashColor, _ alpha: Double) {
    if alpha <= 0.02 { return }
    let x = 26.0
    let y = 20.0
    let w = 550.0
    let h = 166.0
    let cyan = rgba(56.0, 189.0, 248.0)
    tl2Card(canvas, x, y, w, h, 12.0, cyan, accent, alpha)

    let ax = x + 16.0
    let ay = y + 16.0
    let asz = 62.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: ax + asz * 0.5, cy: ay + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawPill(rect: DashRect(x: ax, y: ay, width: asz, height: asz), fill: withAlpha(accent, alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 8.0)
        canvas.drawText(text: "WAV", x: ax + asz * 0.5, y: ay + asz * 0.52, size: 15.0, weight: DashFontWeight.heavy, color: rgba(7.0, 10.0, 16.0, alpha), align: DashTextAlign.center)
    }

    canvas.drawText(text: "AUDIO TELEMETRY · BLUETOOTH LYRIC", x: ax + asz + 14.0, y: ay + 10.0, size: 10.5, weight: DashFontWeight.bold, color: withAlpha(cyan, alpha), align: DashTextAlign.left, kern: 1.4)
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let meta = strLen(s.mediaArtist) > 0 ? "\(titleRaw) — \(s.mediaArtist)" : titleRaw
    canvas.drawText(text: strWrapLine(meta, 28, 0), x: ax + asz + 14.0, y: ay + 34.0, size: 17.5, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, alpha), align: DashTextAlign.left)

    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    let pw = w - asz - 46.0
    canvas.fillRect(rect: DashRect(x: ax + asz + 14.0, y: ay + 52.0, width: pw, height: 4.0), color: rgba(255.0, 255.0, 255.0, 0.14 * alpha))
    if prog > 0.005 {
        canvas.fillRect(rect: DashRect(x: ax + asz + 14.0, y: ay + 52.0, width: dMax(6.0, pw * prog), height: 4.0), color: withAlpha(accent, alpha))
    }

    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let fade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.36, 0.0, 1.0))
    let la = alpha * (0.3 + 0.7 * fade)
    let l0 = strWrapLine(lyric, 26, 0)
    if strLen(l0) > 0 {
        canvas.drawText(text: l0, x: ax, y: y + 114.0, size: 25.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, la), align: DashTextAlign.left, glowColor: rgba(56.0, 189.0, 248.0, 0.45 * la))
    }
    let prev = ctx.fx.previousMediaTitle
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 34, 0), x: ax, y: y + 148.0, size: 13.5, weight: DashFontWeight.medium, color: rgba(160.0, 186.0, 214.0, 0.82 * alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

private func tl2DrawBottomDock(canvas: DashCanvas, _ ctx: DashThemeContext, _ s: TelemetrySnapshot, _ mode: Int, _ accent: DashColor, _ kw: Double, _ isRegen: Bool) {
    let x = 26.0
    let y = 358.0
    let w = 972.0
    let h = 98.0
    let cyan = rgba(56.0, 189.0, 248.0)
    tl2Card(canvas, x, y, w, h, 14.0, cyan, accent, 1.0)

    let batPct = ctx.battery.percent ?? 0
    let low = ctx.battery.hasData && batPct <= 20
    let batStr = ctx.battery.hasData ? "\(batPct)%" : "--"
    var voltStr = "-- V"
    if let v = ctx.battery.voltageVolts { voltStr = "\(fmt1(v)) V" }
    var rngStr = "-- km"
    if let rKm = s.vehicleRangeKm { rngStr = "\(roundInt(rKm)) km" }
    let kwStr = isRegen ? "-\(fmt1(dAbs(kw))) kW" : "\(fmt1(dMax(0.0, kw))) kW"
    let kwCol = isRegen ? rgba(46.0, 232.0, 165.0) : (kw > 4.0 ? rgba(255.0, 59.0, 92.0) : rgba(255.0, 184.0, 48.0))
    let kwSub = isRegen ? "REGEN ACTIVE" : (kw > 4.0 ? "HIGH BOOST" : "DRIVE FLOW")
    let subC = rgba(148.0, 163.0, 184.0)

    let cw = w / 5.0
    var i = 0
    while i < 5 {
        let cx = x + toDouble(i) * cw
        if i > 0 {
            canvas.fillRect(rect: DashRect(x: cx, y: y + 18.0, width: 1.2, height: h - 36.0), color: rgba(255.0, 255.0, 255.0, 0.12))
        }
        if i == 0 {
            canvas.drawText(text: "MODE / GEAR", x: cx + 18.0, y: y + 21.0, size: 11.5, weight: DashFontWeight.bold, color: subC, align: DashTextAlign.left, kern: 1.4)
            canvas.drawText(text: tl2GearShort(mode), x: cx + 18.0, y: y + 53.0, size: 28.0, weight: DashFontWeight.heavy, color: accent, align: DashTextAlign.left, glowColor: withAlpha(accent, 0.45), skew: 0.14)
            canvas.drawText(text: tl2GearCode(mode), x: cx + 18.0, y: y + 81.0, size: 12.0, weight: DashFontWeight.bold, color: rgba(205.0, 218.0, 236.0, 0.88), align: DashTextAlign.left)
        } else if i == 1 {
            let bCol = low ? rgba(255.0, 68.0, 86.0) : cyan
            canvas.drawText(text: "BATTERY", x: cx + 18.0, y: y + 21.0, size: 11.5, weight: DashFontWeight.bold, color: subC, align: DashTextAlign.left, kern: 1.4)
            canvas.drawText(text: batStr, x: cx + 18.0, y: y + 53.0, size: 34.0, weight: DashFontWeight.heavy, color: bCol, align: DashTextAlign.left, monoDigits: true, skew: 0.14)
            canvas.drawText(text: "\(voltStr) · BMS", x: cx + 18.0, y: y + 81.0, size: 12.0, weight: DashFontWeight.bold, color: rgba(205.0, 218.0, 236.0, 0.88), align: DashTextAlign.left, monoDigits: true)
        } else if i == 2 {
            canvas.drawText(text: "EST. RANGE", x: cx + 18.0, y: y + 21.0, size: 11.5, weight: DashFontWeight.bold, color: subC, align: DashTextAlign.left, kern: 1.4)
            canvas.drawText(text: rngStr, x: cx + 18.0, y: y + 53.0, size: 32.0, weight: DashFontWeight.heavy, color: rgba(248.0, 250.0, 252.0), align: DashTextAlign.left, monoDigits: true, skew: 0.14)
            canvas.drawText(text: "AUTO-LEARNED", x: cx + 18.0, y: y + 81.0, size: 11.5, weight: DashFontWeight.bold, color: rgba(205.0, 218.0, 236.0, 0.86), align: DashTextAlign.left)
        } else if i == 3 {
            canvas.drawText(text: "POWER", x: cx + 18.0, y: y + 21.0, size: 11.5, weight: DashFontWeight.bold, color: subC, align: DashTextAlign.left, kern: 1.4)
            canvas.drawText(text: kwStr, x: cx + 18.0, y: y + 53.0, size: 31.0, weight: DashFontWeight.heavy, color: kwCol, align: DashTextAlign.left, monoDigits: true, skew: 0.14)
            canvas.drawText(text: kwSub, x: cx + 18.0, y: y + 81.0, size: 11.5, weight: DashFontWeight.bold, color: rgba(205.0, 218.0, 236.0, 0.86), align: DashTextAlign.left)
        } else {
            canvas.drawText(text: "TRIP · CLOCK", x: cx + 18.0, y: y + 21.0, size: 11.5, weight: DashFontWeight.bold, color: subC, align: DashTextAlign.left, kern: 1.4)
            canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: cx + 18.0, y: y + 53.0, size: 27.0, weight: DashFontWeight.heavy, color: rgba(226.0, 232.0, 240.0), align: DashTextAlign.left, monoDigits: true, skew: 0.14)
            canvas.drawText(text: "\(snapshotClockText(s)) · LAB", x: cx + 18.0, y: y + 81.0, size: 12.0, weight: DashFontWeight.bold, color: rgba(205.0, 218.0, 236.0, 0.88), align: DashTextAlign.left, monoDigits: true)
        }
        i = i + 1
    }
}

private func tl2Cinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(7.0, 10.0, 16.0, 0.96 * a))
    // 3 F1/Track launch lights (Red -> Red -> Green)
    let lit = el < 0.24 ? 1 : (el < 0.44 ? 2 : 3)
    var li = 0
    while li < 3 {
        let lx = 432.0 + toDouble(li) * 80.0
        let col = li < 2 ? rgba(255.0, 36.0, 72.0) : rgba(46.0, 232.0, 165.0)
        canvas.fillCircle(cx: lx, cy: 112.0, radius: 18.0, color: withAlpha(col, (li < lit ? 1.0 : 0.20) * a))
        li = li + 1
    }
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 244.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, a), align: DashTextAlign.center, glowColor: rgba(56.0, 189.0, 248.0, 0.65 * a), skew: 0.12, kern: 6.0)
    canvas.drawText(text: "TRACK TELEMETRY LAB · WAYNE FEAT. GEMINI NEON", x: 512.0, y: 316.0, size: 15.5, weight: DashFontWeight.bold, color: rgba(56.0, 189.0, 248.0, a), align: DashTextAlign.center, kern: 3.4)
}

public func drawTelemetryTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "telemetry", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0

    let mode = tl2ModeFromGear(ctx.effectiveGear)
    let isSport = mode == 4
    let accent = tl2GearAccent(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isRegen = hasPower && kw < -0.05
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let effSpd = (mode >= 1 && mode <= 4) ? s.speedKmh : 0.0
    let t = ctx.now

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(7.0, 10.0, 16.0))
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

    // Carbon pit-wall grid lines + 4px 7-gear top accent bar
    var gx = 32.0
    while gx < 1024.0 {
        canvas.drawLine(x1: gx, y1: yTop, x2: gx, y2: yBot, color: rgba(56.0, 189.0, 248.0, 0.055), width: 1.0, cap: DashLineCap.butt)
        gx = gx + 64.0
    }
    var gy = -32.0
    while gy < yBot {
        canvas.drawLine(x1: 0.0, y1: gy, x2: 1024.0, y2: gy, color: rgba(56.0, 189.0, 248.0, 0.055), width: 1.0, cap: DashLineCap.butt)
        gy = gy + 64.0
    }
    canvas.fillRect(rect: DashRect(x: 0.0, y: yTop, width: 1024.0, height: 4.0), color: accent)

    // Left Zone: Persistent Live Oscilloscope (slides smoothly below compact lyric card in Music Mode!)
    let aMus = smoothstep(dClamp((musicMix - 0.15) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        tl2DrawCompactMusic(canvas, ctx, s, accent, aMus)
    }
    let scopeY = dLerp(22.0, 198.0, musicMix)
    let scopeH = dLerp(320.0, 144.0, musicMix)
    tl2DrawOscilloscope(canvas, s, 26.0, scopeY, 550.0, scopeH, scaleMax, effSpd, kw, isRegen, t)

    // Right Zone: Motorsport Digital Speed Panel + Live Longitudinal G-Meter
    tl2Card(canvas, 594.0, 20.0, 404.0, 322.0, 14.0, accent, accent, 1.0)
    canvas.drawText(text: "Wayne feat. Gemini Neon", x: 614.0, y: 44.0, size: 13.5, weight: DashFontWeight.heavy, color: rgba(186.0, 212.0, 240.0, 0.94), align: DashTextAlign.left, skew: 0.10, kern: 1.0)
    canvas.drawText(text: "MAX \(roundInt(scaleMax)) KM/H", x: 978.0, y: 44.0, size: 12.0, weight: DashFontWeight.bold, color: accent, align: DashTextAlign.right, monoDigits: true, kern: 1.2)

    let lock = tl2LockGlyph(mode)
    let glyph = lock != "" ? lock : dashboardSpeedText(s)
    let sz = strLen(glyph) >= 3 ? 164.0 : 186.0
    canvas.drawText(
        text: glyph, x: 974.0, y: 162.0, size: sz, weight: DashFontWeight.heavy,
        color: lock != "" ? accent : rgba(255.0, 255.0, 255.0), align: DashTextAlign.right,
        monoDigits: true, glowColor: withAlpha(accent, 0.48)
    )
    canvas.drawText(text: lock != "" ? tl2GearName(mode) : "KM/H", x: 974.0, y: 254.0, size: 22.0, weight: DashFontWeight.heavy, color: accent, align: DashTextAlign.right, kern: 2.2)

    // Real-time Longitudinal G-Meter Bar
    let gVal = dClamp(ctx.fx.powerDialGSmooth, -0.80, 0.80)
    let gSign = gVal >= 0.0 ? "+" : "-"
    let gAbs = dAbs(gVal)
    let gStr = "\(gSign)\(fmt1(gAbs)) G"
    let bGx = 616.0
    let bGy = 296.0
    let bGw = 358.0
    canvas.drawText(text: "LONG. G  \(gStr)", x: bGx, y: bGy - 14.0, size: 12.0, weight: DashFontWeight.bold, color: rgba(203.0, 213.0, 225.0), align: DashTextAlign.left, monoDigits: true, kern: 1.4)
    canvas.drawText(text: gVal < -0.05 ? "DECEL" : (gVal > 0.05 ? "ACCEL" : "STEADY"), x: bGx + bGw, y: bGy - 14.0, size: 11.5, weight: DashFontWeight.bold, color: gVal < -0.05 ? rgba(46.0, 232.0, 165.0) : (gVal > 0.05 ? rgba(255.0, 59.0, 92.0) : rgba(148.0, 163.0, 184.0)), align: DashTextAlign.right, kern: 1.4)
    canvas.drawPill(rect: DashRect(x: bGx, y: bGy, width: bGw, height: 12.0), fill: rgba(255.0, 255.0, 255.0, 0.12), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 6.0)
    let mid = bGx + bGw * 0.5
    let gNorm = dClamp(gVal / 0.65, -1.0, 1.0)
    if gNorm > 0.02 {
        canvas.fillRect(rect: DashRect(x: mid, y: bGy, width: (bGw * 0.5) * gNorm, height: 12.0), color: rgba(255.0, 59.0, 92.0))
    } else if gNorm < -0.02 {
        let bw = (bGw * 0.5) * (-gNorm)
        canvas.fillRect(rect: DashRect(x: mid - bw, y: bGy, width: bw, height: 12.0), color: rgba(46.0, 232.0, 165.0))
    }
    canvas.fillRect(rect: DashRect(x: mid - 1.0, y: bGy - 3.0, width: 2.0, height: 18.0), color: rgba(255.0, 255.0, 255.0))

    tl2DrawBottomDock(canvas, ctx, s, mode, accent, kw, isRegen)

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        tl2Cinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawTelemetryNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let cyan = rgba(56.0, 189.0, 248.0)
    let red = rgba(255.0, 36.0, 72.0)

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

    let scanY = dRem(nt * 1.4, 1.0) * 480.0
    canvas.fillRect(rect: DashRect(x: 0.0, y: scanY, width: 1024.0, height: 2.5), color: withAlpha(cyan, 0.72 * nm))
    let pulse = 0.55 + 0.45 * dSin(nt * 22.0)
    canvas.drawPill(rect: DashRect(x: 594.0, y: 20.0, width: 404.0, height: 322.0), fill: rgba(0.0, 0.0, 0.0, 0.0), stroke: withAlpha(red, 0.85 * nm * pulse), radius: 14.0)
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: 3.0), color: withAlpha(cyan, 0.85 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 477.0, width: 1024.0, height: 3.0), color: withAlpha(red, 0.85 * nm))
    canvas.restore()
}
