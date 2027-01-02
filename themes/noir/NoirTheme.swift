// Copyright (c) 2026 Waynedotapk & ZEE5Dash Contributors (GPL-3.0-only)
// Cinema Noir Rain v2.0 — Wayne feat. Gemini Neon · 35mm Rain-Night Commuter Cluster (1024x480)
// Real speed-linked wind-shear rain + wet-asphalt bokeh + smoked-glass wide lyric stage + 972x98 bottom dock

import Foundation

// @ninebot-theme
// id: noir
// name: Cinema Noir Rain
// shortTag: NOIR
// subtitle: Wayne feat. Gemini Neon · 雨夜电影风压斜雨 · 烟熏玻璃大字歌词 · 底部全宽五格遥测 · 七档换色
// author: Waynedotapk & Gemini Neon
// appearance: dark
// brands: all
// screens: all
// tags: noir, cinematic, dark, gear, music
// entry: drawNoirTheme
// nitroEntry: drawNoirNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let nr2Pi: Double = 3.141592653589793

private func nr2ModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func nr2GearAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 189.0, 248.0) }
    if mode == -1 { return rgba(255.0, 138.0, 36.0) }
    if mode == 1 { return rgba(203.0, 213.0, 225.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 36.0, 72.0) }
    return rgba(255.0, 184.0, 48.0)
}

private func nr2GearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func nr2GearShort(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUT" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "SPORT" }
    return "STREET"
}

private func nr2GearCode(_ mode: Int) -> String {
    if mode == -2 { return "GEAR P" }
    if mode == 0 { return "GEAR H" }
    if mode == 5 { return "GEAR N" }
    if mode == -1 { return "GEAR R" }
    if mode == 1 { return "GEAR 01" }
    if mode == 2 { return "GEAR 02" }
    if mode == 4 { return "GEAR S" }
    return "GEAR 03"
}

private func nr2LockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func nr2Hash(_ i: Int) -> Double {
    let v = dSin(toDouble(i) * 19.31 + 3.17) * 43758.5453
    return v - toDouble(floorInt(v))
}

private func nr2Frac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

private func nr2FmtMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let m = sec / 60
    let r = sec - m * 60
    return "\(fmtInt2(m)):\(fmtInt2(r))"
}

private func nr2GlassCard(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fillA: Double, _ strokeCol: DashColor, _ accent: DashColor, _ alpha: Double) {
    let p = DashPath()
    p.addRoundedRect(DashRect(x: x, y: y, width: w, height: h), r)
    canvas.fillPath(path: p, color: rgba(9.0, 11.0, 17.0, fillA * alpha))
    canvas.strokePath(path: p, color: withAlpha(strokeCol, 0.34 * alpha), lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.round)
    canvas.fillRect(rect: DashRect(x: x + 14.0, y: y - 1.0, width: 52.0, height: 2.8), color: withAlpha(accent, 0.92 * alpha))
}

private func nr2CrispText(canvas: DashCanvas, _ text: String, _ x: Double, _ y: Double, _ size: Double, _ weight: DashFontWeight, _ color: DashColor, _ align: DashTextAlign, _ skew: Double, _ kern: Double, _ glow: DashColor) {
    canvas.drawText(text: text, x: x, y: y + 1.4, size: size, weight: weight, color: rgba(2.0, 3.0, 8.0, 0.80), align: align, skew: skew, kern: kern)
    canvas.drawText(text: text, x: x, y: y, size: size, weight: weight, color: color, align: align, glowColor: glow, skew: skew, kern: kern)
}

private func nr2Digit(_ ch: String) -> Int {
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

private func nr2ClockHours(_ clockStr: String) -> Double {
    if strLen(clockStr) < 5 { return 22.0 }
    let h = nr2Digit(strCharAt(clockStr, 0)) * 10 + nr2Digit(strCharAt(clockStr, 1))
    let m = nr2Digit(strCharAt(clockStr, 3)) * 10 + nr2Digit(strCharAt(clockStr, 4))
    return dClamp(toDouble(h) + toDouble(m) / 60.0, 0.0, 23.99)
}

private func nr2SkyMode(_ hr: Double, _ shift: Double) -> Int {
    let dawnStart = 5.6 - shift * 0.75
    let dawnEnd = dawnStart + 3.1
    let sunsetStart = 16.2 + shift * 0.85
    let sunsetEnd = sunsetStart + 3.1
    if hr >= dawnStart && hr < dawnEnd { return 0 }
    if hr >= dawnEnd && hr < sunsetStart { return 1 }
    if hr >= sunsetStart && hr <= sunsetEnd { return 2 }
    return 3
}

private func nr2DrawRainScene(canvas: DashCanvas, _ t: Double, _ gPh: Double, _ spdFrac: Double, _ nm: Double, _ accent: DashColor, _ skyMode: Int) {
    // 24h silver-halide wet asphalt backdrop (dawn mist -> overcast silver -> dusk amber -> midnight noir)
    let bgTop: DashColor
    let bgMid: DashColor
    let bgBot: DashColor
    if skyMode == 0 {
        bgTop = rgba(18.0, 26.0, 40.0)
        bgMid = rgba(46.0, 52.0, 68.0)
        bgBot = rgba(9.0, 12.0, 18.0)
    } else if skyMode == 1 {
        bgTop = rgba(26.0, 34.0, 44.0)
        bgMid = rgba(52.0, 62.0, 74.0)
        bgBot = rgba(14.0, 18.0, 24.0)
    } else if skyMode == 2 {
        bgTop = rgba(24.0, 16.0, 22.0)
        bgMid = rgba(76.0, 42.0, 32.0)
        bgBot = rgba(12.0, 9.0, 10.0)
    } else {
        bgTop = rgba(7.0, 9.0, 14.0)
        bgMid = rgba(17.0, 21.0, 32.0)
        bgBot = rgba(5.0, 6.0, 10.0)
    }
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: 480.0,
        colors: [bgTop, bgMid, bgBot],
        locations: [0.0, 0.55, 1.0]
    )

    // Cinematic out-of-focus streetlamp & taillight bokehs (intensified at dusk & midnight)
    let bScale = skyMode == 1 ? 0.55 : (skyMode == 0 ? 0.78 : 1.15)
    canvas.drawRadialGradient(cx: 220.0, cy: 235.0, radius: 74.0, colors: [rgba(255.0, 184.0, 48.0, 0.16 * bScale), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
    canvas.drawRadialGradient(cx: 470.0, cy: 210.0, radius: 92.0, colors: [withAlpha(accent, (0.20 + 0.14 * nm) * bScale), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
    canvas.drawRadialGradient(cx: 660.0, cy: 248.0, radius: 64.0, colors: [rgba(56.0, 189.0, 248.0, 0.16 * bScale), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
    canvas.drawRadialGradient(cx: 830.0, cy: 222.0, radius: 82.0, colors: [rgba(255.0, 45.0, 85.0, (0.16 + 0.14 * nm) * bScale), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])

    // Subtle wet horizon line + 35mm cinema film sprockets at top
    canvas.fillRect(rect: DashRect(x: 0.0, y: 256.0, width: 1024.0, height: 1.5), color: rgba(255.0, 255.0, 255.0, 0.06))
    var sp = 0
    while sp < 24 {
        canvas.fillRect(rect: DashRect(x: 16.0 + toDouble(sp) * 42.0, y: 5.0, width: 16.0, height: 4.5), color: rgba(255.0, 255.0, 255.0, 0.07))
        sp = sp + 1
    }

    // Speed-linked wind-shear rain (monotonic t + integer-period gPh -> 100% seamless wrap!)
    let shear = 0.06 + spdFrac * 1.15 + nm * 0.35
    var i = 0
    while i < 42 {
        let speedVar = 0.72 + nr2Hash(i + 11) * 0.56
        let gLayer = (i % 2 == 0) ? 1.0 : 2.0
        let py = nr2Frac(nr2Hash(i + 3) + t * 0.55 * speedVar + gPh * gLayer)
        let y = py * 510.0 - 15.0
        let xBase = nr2Hash(i + 29) * 1240.0
        let x = nr2Frac((xBase - py * 260.0 * shear) / 1120.0 + 2.0) * 1120.0 - 48.0
        let len = 14.0 + nr2Hash(i + 47) * 20.0
        let dx = -len * shear * 0.72
        let dy = len * (1.0 - spdFrac * 0.25)
        let dockDim = y > 345.0 ? 0.28 : 1.0
        let a = (0.18 + nr2Hash(i + 61) * 0.32) * dockDim
        canvas.drawLine(x1: x, y1: y, x2: x + dx, y2: y + dy, color: rgba(210.0, 228.0, 250.0, a), width: 1.2, cap: DashLineCap.round)
        i = i + 1
    }
}

private func nr2DrawMusicCard(canvas: DashCanvas, _ ctx: DashThemeContext, _ s: TelemetrySnapshot, _ accent: DashColor, _ t: Double, _ alpha: Double) {
    if alpha <= 0.02 { return }
    let x = 26.0
    let y = 22.0
    let w = 552.0
    let h = 304.0
    let amb = rgba(251.0, 191.0, 36.0)
    nr2GlassCard(canvas, x, y, w, h, 14.0, 0.34, rgba(220.0, 230.0, 245.0), accent, alpha)

    let ax = x + 18.0
    let ay = y + 18.0
    let asz = 74.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: ax + asz * 0.5, cy: ay + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.fillLinearGradient(
            rect: DashRect(x: ax, y: ay, width: asz, height: asz),
            x1: ax, y1: ay, x2: ax + asz, y2: ay + asz,
            colors: [withAlpha(accent, 0.85 * alpha), withAlpha(amb, 0.85 * alpha)],
            locations: [0.0, 1.0]
        )
        canvas.drawText(text: "NOIR", x: ax + asz * 0.5, y: ay + asz * 0.52, size: 17.0, weight: DashFontWeight.heavy, color: rgba(9.0, 11.0, 16.0, alpha), align: DashTextAlign.center)
    }

    canvas.setFontDesign(design: DashFontDesign.mecha)
    nr2CrispText(canvas, "NOW PLAYING · BLUETOOTH LYRIC", ax + asz + 16.0, ay + 12.0, 11.0, DashFontWeight.bold, withAlpha(amb, alpha), DashTextAlign.left, 0.0, 1.6, rgba(0.0, 0.0, 0.0, 0.0))

    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let tLine = strWrapLine(titleRaw, 22, 0)
    let aLine = strWrapLine(s.mediaArtist, 28, 0)
    if strLen(tLine) > 0 {
        nr2CrispText(canvas, tLine, ax + asz + 16.0, ay + 38.0, 21.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }
    if strLen(aLine) > 0 {
        nr2CrispText(canvas, aLine, ax + asz + 16.0, ay + 63.0, 14.0, DashFontWeight.medium, rgba(218.0, 224.0, 238.0, 0.90 * alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }

    var ei = 0
    while ei < 6 {
        let eh = 7.0 + 20.0 * dAbs(dSin(t * 2.8 + toDouble(ei) * 0.9))
        canvas.fillRect(rect: DashRect(x: x + w - 80.0 + toDouble(ei) * 11.0, y: ay + 58.0 - eh, width: 6.0, height: eh), color: ei % 2 == 0 ? withAlpha(amb, 0.88 * alpha) : withAlpha(accent, 0.88 * alpha))
        ei = ei + 1
    }
    canvas.fillRect(rect: DashRect(x: x + 18.0, y: y + 108.0, width: w - 36.0, height: 1.2), color: rgba(255.0, 255.0, 255.0, 0.14 * alpha))

    let prev = ctx.fx.previousMediaTitle
    if strLen(prev) > 0 {
        nr2CrispText(canvas, strWrapLine(prev, 34, 0), x + 20.0, y + 140.0, 14.5, DashFontWeight.medium, rgba(196.0, 208.0, 226.0, 0.78 * alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let fade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.38, 0.0, 1.0))
    let dy = (1.0 - fade) * 10.0
    let la = alpha * (0.25 + 0.75 * fade)
    let l0 = strWrapLine(lyric, 24, 0)
    let l1 = strWrapLine(lyric, 24, 1)
    if strLen(l0) > 0 {
        nr2CrispText(canvas, l0, x + 20.0, y + 190.0 + dy, 31.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, la), DashTextAlign.left, 0.0, 0.4, withAlpha(amb, 0.50 * la))
    }
    if strLen(l1) > 0 {
        nr2CrispText(canvas, l1, x + 20.0, y + 234.0 + dy, 31.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, la), DashTextAlign.left, 0.0, 0.4, withAlpha(accent, 0.55 * la))
    }

    canvas.setFontDesign(design: DashFontDesign.mecha)
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    let py = y + 272.0
    let pw = w - 36.0
    canvas.drawPill(rect: DashRect(x: x + 18.0, y: py, width: pw, height: 5.0), fill: rgba(255.0, 255.0, 255.0, 0.15 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    if prog > 0.005 {
        canvas.drawPill(rect: DashRect(x: x + 18.0, y: py, width: dMax(6.0, pw * prog), height: 5.0), fill: withAlpha(accent, alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    }
    nr2CrispText(canvas, nr2FmtMMSS(s.mediaDurationSec * prog), x + 18.0, py + 17.0, 12.0, DashFontWeight.bold, rgba(206.0, 220.0, 238.0, 0.88 * alpha), DashTextAlign.left, 0.0, 0.6, rgba(0.0, 0.0, 0.0, 0.0))
    nr2CrispText(canvas, nr2FmtMMSS(s.mediaDurationSec), x + w - 18.0, py + 17.0, 12.0, DashFontWeight.bold, rgba(206.0, 220.0, 238.0, 0.88 * alpha), DashTextAlign.right, 0.0, 0.6, rgba(0.0, 0.0, 0.0, 0.0))
}

private func nr2DrawBottomDock(canvas: DashCanvas, _ ctx: DashThemeContext, _ s: TelemetrySnapshot, _ mode: Int, _ accent: DashColor, _ kw: Double, _ isRegen: Bool) {
    let x = 26.0
    let y = 358.0
    let w = 972.0
    let h = 98.0
    nr2GlassCard(canvas, x, y, w, h, 14.0, 0.38, rgba(220.0, 232.0, 248.0), accent, 1.0)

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
    let subC = rgba(186.0, 200.0, 220.0, 0.90)

    let cw = w / 5.0
    var i = 0
    while i < 5 {
        let cx = x + toDouble(i) * cw
        if i > 0 {
            canvas.fillRect(rect: DashRect(x: cx, y: y + 18.0, width: 1.2, height: h - 36.0), color: rgba(255.0, 255.0, 255.0, 0.12))
        }
        if i == 0 {
            nr2CrispText(canvas, "MODE / GEAR", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            nr2CrispText(canvas, nr2GearShort(mode), cx + 18.0, y + 53.0, 28.0, DashFontWeight.heavy, accent, DashTextAlign.left, 0.14, 0.8, withAlpha(accent, 0.50))
            nr2CrispText(canvas, nr2GearCode(mode), cx + 18.0, y + 81.0, 12.0, DashFontWeight.bold, rgba(205.0, 218.0, 236.0, 0.88), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 1 {
            let bCol = low ? rgba(255.0, 68.0, 86.0) : rgba(248.0, 250.0, 252.0)
            nr2CrispText(canvas, "BATTERY", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            nr2CrispText(canvas, batStr, cx + 18.0, y + 53.0, 34.0, DashFontWeight.heavy, bCol, DashTextAlign.left, 0.14, 0.4, rgba(255.0, 255.0, 255.0, 0.30))
            nr2CrispText(canvas, "\(voltStr) · BMS", cx + 18.0, y + 81.0, 12.0, DashFontWeight.bold, rgba(205.0, 218.0, 236.0, 0.88), DashTextAlign.left, 0.0, 0.8, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 2 {
            nr2CrispText(canvas, "EST. RANGE", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            nr2CrispText(canvas, rngStr, cx + 18.0, y + 53.0, 32.0, DashFontWeight.heavy, rgba(248.0, 250.0, 252.0), DashTextAlign.left, 0.14, 0.4, rgba(255.0, 255.0, 255.0, 0.25))
            nr2CrispText(canvas, "AUTO-LEARNED", cx + 18.0, y + 81.0, 11.5, DashFontWeight.bold, rgba(205.0, 218.0, 236.0, 0.86), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 3 {
            nr2CrispText(canvas, "POWER", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            nr2CrispText(canvas, kwStr, cx + 18.0, y + 53.0, 31.0, DashFontWeight.heavy, kwCol, DashTextAlign.left, 0.14, 0.4, withAlpha(kwCol, 0.45))
            nr2CrispText(canvas, kwSub, cx + 18.0, y + 81.0, 11.5, DashFontWeight.bold, rgba(205.0, 218.0, 236.0, 0.86), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else {
            nr2CrispText(canvas, "TRIP · CLOCK", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            nr2CrispText(canvas, "\(fmt1(s.displayedTripDistanceKm)) km", cx + 18.0, y + 53.0, 27.0, DashFontWeight.heavy, rgba(226.0, 232.0, 240.0), DashTextAlign.left, 0.14, 0.4, rgba(255.0, 255.0, 255.0, 0.25))
            nr2CrispText(canvas, "\(snapshotClockText(s)) · 35MM", cx + 18.0, y + 81.0, 12.0, DashFontWeight.bold, rgba(205.0, 218.0, 236.0, 0.88), DashTextAlign.left, 0.0, 0.8, rgba(0.0, 0.0, 0.0, 0.0))
        }
        i = i + 1
    }
}

private func nr2Cinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.32, 0.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(6.0, 7.0, 10.0, 0.95 * a))
    canvas.fillRect(rect: DashRect(x: 512.0 - 480.0 * p, y: 146.0, width: 960.0 * p, height: 4.0), color: rgba(255.0, 36.0, 72.0, a))
    canvas.fillRect(rect: DashRect(x: 512.0 - 480.0 * p, y: 336.0, width: 960.0 * p, height: 4.0), color: rgba(248.0, 250.0, 252.0, 0.85 * a))
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 234.0, size: 98.0, weight: DashFontWeight.heavy, color: rgba(248.0, 250.0, 252.0, a), align: DashTextAlign.center, glowColor: rgba(255.0, 36.0, 72.0, 0.65 * a), skew: 0.14, kern: 6.0)
    canvas.drawText(text: "CINEMA NOIR RAIN · WAYNE FEAT. GEMINI NEON", x: 512.0, y: 304.0, size: 16.0, weight: DashFontWeight.bold, color: rgba(255.0, 36.0, 72.0, a), align: DashTextAlign.center, kern: 3.6)
}

public func drawNoirTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "noir", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0

    let mode = nr2ModeFromGear(ctx.effectiveGear)
    let isSport = mode == 4
    let accent = nr2GearAccent(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isRegen = hasPower && kw < -0.05

    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let refTop = dMin(dMax(25.0, s.maxScaleKmh), 72.0)
    let effSpd = (mode >= 1 && mode <= 4) ? s.speedKmh : 0.0
    let spdFrac = dClamp(effSpd / refTop, 0.0, 1.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(5.0, 6.0, 10.0))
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

    let skyMode = nr2SkyMode(nr2ClockHours(snapshotClockText(s)), ctx.fx.seasonSunShiftHours)
    nr2DrawRainScene(canvas, t, ctx.fx.neonGridPhase, spdFrac, nm, accent, skyMode)

    // Top-right collab header: Wayne feat. Gemini Neon
    nr2CrispText(canvas, "Wayne feat. Gemini Neon", 986.0, 34.0, 15.0, DashFontWeight.heavy, rgba(226.0, 234.0, 248.0, 0.92), DashTextAlign.right, 0.12, 1.4, withAlpha(accent, 0.55))

    let aRide = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aRide > 0.02 {
        nr2CrispText(canvas, "35MM NOIR · RAIN ARCHIVE", 36.0, 50.0, 14.0, DashFontWeight.bold, rgba(203.0, 213.0, 225.0, aRide), DashTextAlign.left, 0.0, 2.2, rgba(0.0, 0.0, 0.0, 0.0))
        canvas.setFontDesign(design: DashFontDesign.serifOS)
        let gn = nr2GearName(mode)
        nr2CrispText(canvas, gn, 34.0, 128.0, strLen(gn) > 7 ? 58.0 : 72.0, DashFontWeight.heavy, withAlpha(accent, aRide), DashTextAlign.left, 0.16, 1.0, withAlpha(accent, 0.65 * aRide))
        canvas.setFontDesign(design: DashFontDesign.mecha)
        let shearDeg = roundInt(spdFrac * 52.0)
        let windTxt = effSpd < 1.0 ? "STANDSTILL · VERTICAL RAINFALL" : "WIND SHEAR \(shearDeg)° · WET ASPHALT"
        nr2CrispText(canvas, windTxt, 36.0, 194.0, 13.5, DashFontWeight.bold, rgba(200.0, 214.0, 232.0, 0.86 * aRide), DashTextAlign.left, 0.0, 1.6, rgba(0.0, 0.0, 0.0, 0.0))
    }

    let aMus = smoothstep(dClamp((musicMix - 0.20) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        nr2DrawMusicCard(canvas, ctx, s, accent, t, aMus)
    }

    // Right Speed Hero
    let lock = nr2LockGlyph(mode)
    let glyph = lock != "" ? lock : dashboardSpeedText(s)
    let hot = lock == "" && effSpd >= 58.0
    var sz = dLerp(286.0, 254.0, musicMix)
    if strLen(glyph) >= 3 { sz = dLerp(222.0, 204.0, musicMix) }
    let cy = dLerp(202.0, 196.0, musicMix)
    let sc = lock != "" ? accent : (hot ? rgba(255.0, 59.0, 92.0) : rgba(248.0, 250.0, 252.0))
    let sg = hot ? rgba(255.0, 36.0, 72.0, 0.72) : withAlpha(accent, 0.55)
    if hot || nm > 0.05 {
        let off = 5.5 * dMax(nm, hot ? 0.8 : 0.0)
        canvas.drawText(text: glyph, x: 986.0 + off, y: cy, size: sz, weight: DashFontWeight.heavy, color: rgba(255.0, 36.0, 72.0, 0.44), align: DashTextAlign.right, skew: 0.14, kern: -0.015 * sz)
    }
    nr2CrispText(canvas, glyph, 986.0, cy, sz, DashFontWeight.heavy, sc, DashTextAlign.right, 0.14, -0.015 * sz, sg)
    nr2CrispText(canvas, lock != "" ? nr2GearName(mode) : "KM/H", 986.0, 314.0, 20.0, DashFontWeight.heavy, accent, DashTextAlign.right, 0.14, 3.0, withAlpha(accent, 0.55))

    canvas.fillRect(rect: DashRect(x: 736.0, y: 332.0, width: 250.0, height: 5.5), color: rgba(255.0, 255.0, 255.0, 0.14))
    if lock == "" && spdFrac > 0.01 {
        canvas.fillRect(rect: DashRect(x: 736.0, y: 332.0, width: dMax(8.0, 250.0 * spdFrac), height: 5.5), color: hot ? rgba(255.0, 36.0, 72.0) : accent)
    }

    nr2DrawBottomDock(canvas, ctx, s, mode, accent, kw, isRegen)

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        nr2Cinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawNoirNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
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

    canvas.drawRadialGradient(cx: 820.0, cy: 210.0, radius: 280.0, colors: [withAlpha(red, 0.36 * nm), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
    var i = 0
    while i < 16 {
        let ph = nr2Frac(nt * (2.2 + nr2Hash(i + 5)) + nr2Hash(i + 17))
        let x = 1040.0 - ph * 1160.0
        let y = 30.0 + nr2Hash(i + 31) * 310.0
        let a = nm * 0.72 * dSin(nr2Pi * ph)
        canvas.drawLine(x1: x, y1: y, x2: x - 90.0, y2: y + 48.0, color: i % 3 == 0 ? withAlpha(red, a) : rgba(240.0, 246.0, 255.0, a), width: 2.2, cap: DashLineCap.round)
        i = i + 1
    }
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: 3.0), color: withAlpha(red, 0.85 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 477.0, width: 1024.0, height: 3.0), color: withAlpha(red, 0.85 * nm))
    canvas.restore()
}
