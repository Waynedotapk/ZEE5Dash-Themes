// Copyright (c) 2026 Waynedotapk & ZEE5Dash Contributors (GPL-3.0-only)
// Nocturne Light Trail v2.0 — Wayne feat. Gemini Neon · Midnight Expressway Light-Trails Cluster (1024x480)
// Urban skyline + speed-linked anti-dazzle long-exposure light ribbons + translucent lyric stage + 972x98 bottom dock

import Foundation

// @ninebot-theme
// id: nocturne
// name: Nocturne Light Trail
// shortTag: NOCTURNE
// subtitle: Wayne feat. Gemini Neon · 午夜高架长曝光车流光轨 · 通透宽幅歌词 · 底部全宽遥测 · 七档换色
// author: Waynedotapk & Gemini Neon
// appearance: dark
// brands: all
// screens: all
// tags: photo, night, warm, gear, music
// entry: drawNocturneTheme
// nitroEntry: drawNocturneNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let nc2Pi: Double = 3.141592653589793
private let nc2Hz: Double = 252.0

private func nc2ModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func nc2GearAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 189.0, 248.0) }
    if mode == -1 { return rgba(255.0, 138.0, 36.0) }
    if mode == 1 { return rgba(203.0, 213.0, 225.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 36.0, 72.0) }
    return rgba(255.0, 184.0, 48.0)
}

private func nc2GearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func nc2GearShort(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUT" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "SPORT" }
    return "STREET"
}

private func nc2GearCode(_ mode: Int) -> String {
    if mode == -2 { return "GEAR P" }
    if mode == 0 { return "GEAR H" }
    if mode == 5 { return "GEAR N" }
    if mode == -1 { return "GEAR R" }
    if mode == 1 { return "GEAR 01" }
    if mode == 2 { return "GEAR 02" }
    if mode == 4 { return "GEAR S" }
    return "GEAR 03"
}

private func nc2LockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func nc2Hash(_ i: Int) -> Double {
    let v = dSin(toDouble(i) * 14.71 + 2.33) * 43758.5453
    return v - toDouble(floorInt(v))
}

private func nc2Frac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

private func nc2FmtMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let m = sec / 60
    let r = sec - m * 60
    return "\(fmtInt2(m)):\(fmtInt2(r))"
}

private func nc2GlassCard(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fillA: Double, _ accent: DashColor, _ alpha: Double) {
    let p = DashPath()
    p.addRoundedRect(DashRect(x: x, y: y, width: w, height: h), r)
    canvas.fillPath(path: p, color: rgba(7.0, 9.0, 18.0, fillA * alpha))
    canvas.strokePath(path: p, color: rgba(255.0, 140.0, 80.0, 0.36 * alpha), lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.round)
    canvas.fillRect(rect: DashRect(x: x + 14.0, y: y - 1.0, width: 52.0, height: 2.8), color: withAlpha(accent, 0.92 * alpha))
}

private func nc2CrispText(canvas: DashCanvas, _ text: String, _ x: Double, _ y: Double, _ size: Double, _ weight: DashFontWeight, _ color: DashColor, _ align: DashTextAlign, _ skew: Double, _ kern: Double, _ glow: DashColor) {
    canvas.drawText(text: text, x: x, y: y + 1.4, size: size, weight: weight, color: rgba(2.0, 3.0, 8.0, 0.80), align: align, skew: skew, kern: kern)
    canvas.drawText(text: text, x: x, y: y, size: size, weight: weight, color: color, align: align, glowColor: glow, skew: skew, kern: kern)
}

private func nc2Digit(_ ch: String) -> Int {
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

private func nc2ClockHours(_ clockStr: String) -> Double {
    if strLen(clockStr) < 5 { return 22.0 }
    let h = nc2Digit(strCharAt(clockStr, 0)) * 10 + nc2Digit(strCharAt(clockStr, 1))
    let m = nc2Digit(strCharAt(clockStr, 3)) * 10 + nc2Digit(strCharAt(clockStr, 4))
    return dClamp(toDouble(h) + toDouble(m) / 60.0, 0.0, 23.99)
}

private func nc2SkyMode(_ hr: Double, _ shift: Double) -> Int {
    let dawnStart = 5.6 - shift * 0.75
    let dawnEnd = dawnStart + 3.1
    let sunsetStart = 16.2 + shift * 0.85
    let sunsetEnd = sunsetStart + 3.1
    if hr >= dawnStart && hr < dawnEnd { return 0 }
    if hr >= dawnEnd && hr < sunsetStart { return 1 }
    if hr >= sunsetStart && hr <= sunsetEnd { return 2 }
    return 3
}

private func nc2DrawSkylineAndTrails(canvas: DashCanvas, _ gridPhase: Double, _ spdFrac: Double, _ nm: Double, _ lean: Double, _ accent: DashColor, _ skyMode: Int, _ hr: Double, _ shift: Double) {
    let skyTop: DashColor
    let skyMid: DashColor
    let skyBot: DashColor
    if skyMode == 0 {
        skyTop = rgba(20.0, 32.0, 62.0)
        skyMid = rgba(124.0, 72.0, 98.0)
        skyBot = rgba(14.0, 12.0, 22.0)
    } else if skyMode == 1 {
        skyTop = rgba(18.0, 52.0, 88.0)
        skyMid = rgba(46.0, 94.0, 134.0)
        skyBot = rgba(10.0, 16.0, 26.0)
    } else if skyMode == 2 {
        skyTop = rgba(26.0, 14.0, 54.0)
        skyMid = rgba(148.0, 46.0, 92.0)
        skyBot = rgba(16.0, 10.0, 20.0)
    } else {
        skyTop = rgba(4.0, 6.0, 17.0)
        skyMid = rgba(12.0, 18.0, 40.0)
        skyBot = rgba(5.0, 6.0, 11.0)
    }
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: 480.0,
        colors: [skyTop, skyMid, skyBot],
        locations: [0.0, 0.52, 1.0]
    )

    // 24h Celestial bodies behind urban skyline (stars + moon at night, sun glow at dawn/midday/sunset)
    if skyMode == 3 {
        var si = 0
        while si < 28 {
            let sxP = nc2Hash(si + 31) * 1000.0 + 12.0
            let syP = nc2Hash(si + 59) * 165.0 + 14.0
            canvas.fillCircle(cx: sxP, cy: syP, radius: (si % 3 == 0) ? 1.6 : 1.0, color: rgba(226.0, 240.0, 255.0, 0.58))
            si = si + 1
        }
        canvas.drawRadialGradient(cx: 560.0, cy: 106.0, radius: 52.0, colors: [rgba(186.0, 230.0, 253.0, 0.30), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
        canvas.fillCircle(cx: 560.0, cy: 106.0, radius: 18.0, color: rgba(230.0, 244.0, 255.0, 0.90))
        canvas.fillCircle(cx: 568.0, cy: 102.0, radius: 15.5, color: skyTop)
    } else {
        let sunX = skyMode == 0 ? 310.0 : (skyMode == 1 ? 520.0 : 660.0)
        let sunY = skyMode == 1 ? 94.0 : 178.0
        let sunC = skyMode == 0 ? rgba(255.0, 188.0, 120.0) : (skyMode == 1 ? rgba(255.0, 246.0, 214.0) : rgba(255.0, 118.0, 72.0))
        canvas.drawRadialGradient(cx: sunX, cy: sunY, radius: 138.0, colors: [withAlpha(sunC, 0.44), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
        canvas.fillCircle(cx: sunX, cy: sunY, radius: skyMode == 2 ? 32.0 : 22.0, color: withAlpha(sunC, 0.92))
    }

    // Urban skyline buildings
    let bCol = skyMode == 1 ? rgba(16.0, 28.0, 44.0) : rgba(7.0, 10.0, 22.0)
    canvas.fillRect(rect: DashRect(x: 20.0, y: nc2Hz - 72.0, width: 58.0, height: 72.0), color: bCol)
    canvas.fillRect(rect: DashRect(x: 92.0, y: nc2Hz - 98.0, width: 64.0, height: 98.0), color: bCol)
    canvas.fillRect(rect: DashRect(x: 170.0, y: nc2Hz - 64.0, width: 50.0, height: 64.0), color: bCol)
    canvas.fillRect(rect: DashRect(x: 242.0, y: nc2Hz - 118.0, width: 60.0, height: 118.0), color: bCol)
    canvas.fillRect(rect: DashRect(x: 330.0, y: nc2Hz - 82.0, width: 72.0, height: 82.0), color: bCol)
    canvas.fillRect(rect: DashRect(x: 430.0, y: nc2Hz - 104.0, width: 56.0, height: 104.0), color: bCol)
    canvas.fillRect(rect: DashRect(x: 540.0, y: nc2Hz - 92.0, width: 68.0, height: 92.0), color: bCol)
    canvas.fillRect(rect: DashRect(x: 640.0, y: nc2Hz - 126.0, width: 64.0, height: 126.0), color: bCol)
    canvas.fillRect(rect: DashRect(x: 728.0, y: nc2Hz - 84.0, width: 56.0, height: 84.0), color: bCol)
    canvas.fillRect(rect: DashRect(x: 810.0, y: nc2Hz - 112.0, width: 68.0, height: 112.0), color: bCol)
    canvas.fillRect(rect: DashRect(x: 906.0, y: nc2Hz - 76.0, width: 88.0, height: 76.0), color: bCol)

    // Skyline window glow dots (bright at dusk/night, subtle at dawn, off at midday)
    let winA = skyMode == 3 ? 0.36 : (skyMode == 2 ? 0.28 : (skyMode == 0 ? 0.14 : 0.04))
    var wi = 0
    while wi < 18 {
        let wx = 34.0 + nc2Hash(wi + 7) * 940.0
        let wy = nc2Hz - 14.0 - nc2Hash(wi + 19) * 68.0
        canvas.fillRect(rect: DashRect(x: wx, y: wy, width: 4.5, height: 4.5), color: rgba(255.0, 200.0, 120.0, winA))
        wi = wi + 1
    }

    // Horizon viaduct glow tinted by 7-gear accent
    canvas.drawRadialGradient(
        cx: 512.0, cy: nc2Hz, radius: 440.0,
        colors: [withAlpha(accent, 0.28 + 0.16 * nm), rgba(255.0, 92.0, 48.0, 0.10), rgba(0.0, 0.0, 0.0, 0.0)],
        locations: [0.0, 0.55, 1.0]
    )
    canvas.fillRect(rect: DashRect(x: 0.0, y: nc2Hz, width: 1024.0, height: 1.5), color: withAlpha(accent, 0.55))

    // Speed-linked long-exposure highway light ribbons (driven by calm ctx.fx.neonGridPhase, dims softly under dock!)
    let vpx = 512.0 + lean * 1.1
    let redCol = rgba(255.0, 36.0, 72.0)
    let ambCol = rgba(255.0, 184.0, 48.0)
    let cyCol = rgba(95.0, 246.0, 255.0)
    let streakLen = 0.04 + spdFrac * 0.18 + nm * 0.10
    var i = 0
    while i < 20 {
        let side = i % 2 == 0 ? -1.0 : 1.0
        let lane = side * (0.20 + toDouble(i % 5) * 0.15)
        let speedMul = 0.85 + toDouble(i % 4) * 0.18
        let z0 = nc2Frac(toDouble(i) / 20.0 + gridPhase * speedMul)
        let z1 = dMin(1.0, z0 + streakLen)
        let y0 = nc2Hz + z0 * z0 * (480.0 - nc2Hz)
        let y1 = nc2Hz + z1 * z1 * (480.0 - nc2Hz)
        let x0 = vpx + lane * (z0 * 0.35 + z0 * z0 * 0.65) * 900.0
        let x1 = vpx + lane * (z1 * 0.35 + z1 * z1 * 0.65) * 900.0

        let dockFade = y1 <= 344.0 ? 1.0 : dLerp(1.0, 0.22, dClamp((y1 - 344.0) / 90.0, 0.0, 1.0))
        let a = (0.22 + 0.72 * z0) * dockFade
        let col = i % 3 == 0 ? redCol : (i % 3 == 1 ? ambCol : cyCol)
        canvas.drawLine(x1: x0, y1: y0, x2: x1, y2: y1, color: withAlpha(col, a), width: 1.6 + z0 * 3.8, cap: DashLineCap.round)
        i = i + 1
    }
}

private func nc2DrawMusicCard(canvas: DashCanvas, _ ctx: DashThemeContext, _ s: TelemetrySnapshot, _ accent: DashColor, _ t: Double, _ alpha: Double) {
    if alpha <= 0.02 { return }
    let x = 26.0
    let y = 22.0
    let w = 552.0
    let h = 304.0
    let amb = rgba(255.0, 184.0, 48.0)
    nc2GlassCard(canvas, x, y, w, h, 14.0, 0.32, accent, alpha)

    let ax = x + 18.0
    let ay = y + 18.0
    let asz = 74.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: ax + asz * 0.5, cy: ay + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.fillLinearGradient(
            rect: DashRect(x: ax, y: ay, width: asz, height: asz),
            x1: ax, y1: ay, x2: ax + asz, y2: ay + asz,
            colors: [withAlpha(accent, 0.88 * alpha), withAlpha(amb, 0.88 * alpha)],
            locations: [0.0, 1.0]
        )
        canvas.drawText(text: "NIGHT", x: ax + asz * 0.5, y: ay + asz * 0.52, size: 15.0, weight: DashFontWeight.heavy, color: rgba(7.0, 9.0, 18.0, alpha), align: DashTextAlign.center)
    }

    canvas.setFontDesign(design: DashFontDesign.mecha)
    nc2CrispText(canvas, "NOW PLAYING · BLUETOOTH LYRIC", ax + asz + 16.0, ay + 12.0, 11.0, DashFontWeight.bold, withAlpha(amb, alpha), DashTextAlign.left, 0.0, 1.6, rgba(0.0, 0.0, 0.0, 0.0))

    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let tLine = strWrapLine(titleRaw, 22, 0)
    let aLine = strWrapLine(s.mediaArtist, 28, 0)
    if strLen(tLine) > 0 {
        nc2CrispText(canvas, tLine, ax + asz + 16.0, ay + 38.0, 21.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }
    if strLen(aLine) > 0 {
        nc2CrispText(canvas, aLine, ax + asz + 16.0, ay + 63.0, 14.0, DashFontWeight.medium, rgba(228.0, 216.0, 206.0, 0.90 * alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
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
        nc2CrispText(canvas, strWrapLine(prev, 34, 0), x + 20.0, y + 140.0, 14.5, DashFontWeight.medium, rgba(212.0, 198.0, 188.0, 0.78 * alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let fade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.38, 0.0, 1.0))
    let dy = (1.0 - fade) * 10.0
    let la = alpha * (0.25 + 0.75 * fade)
    let l0 = strWrapLine(lyric, 24, 0)
    let l1 = strWrapLine(lyric, 24, 1)
    if strLen(l0) > 0 {
        nc2CrispText(canvas, l0, x + 20.0, y + 190.0 + dy, 31.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, la), DashTextAlign.left, 0.0, 0.4, withAlpha(amb, 0.55 * la))
    }
    if strLen(l1) > 0 {
        nc2CrispText(canvas, l1, x + 20.0, y + 234.0 + dy, 31.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, la), DashTextAlign.left, 0.0, 0.4, withAlpha(accent, 0.55 * la))
    }

    canvas.setFontDesign(design: DashFontDesign.mecha)
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    let py = y + 272.0
    let pw = w - 36.0
    canvas.drawPill(rect: DashRect(x: x + 18.0, y: py, width: pw, height: 5.0), fill: rgba(255.0, 255.0, 255.0, 0.15 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    if prog > 0.005 {
        canvas.drawPill(rect: DashRect(x: x + 18.0, y: py, width: dMax(6.0, pw * prog), height: 5.0), fill: withAlpha(accent, alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    }
    nc2CrispText(canvas, nc2FmtMMSS(s.mediaDurationSec * prog), x + 18.0, py + 17.0, 12.0, DashFontWeight.bold, rgba(220.0, 206.0, 194.0, 0.88 * alpha), DashTextAlign.left, 0.0, 0.6, rgba(0.0, 0.0, 0.0, 0.0))
    nc2CrispText(canvas, nc2FmtMMSS(s.mediaDurationSec), x + w - 18.0, py + 17.0, 12.0, DashFontWeight.bold, rgba(220.0, 206.0, 194.0, 0.88 * alpha), DashTextAlign.right, 0.0, 0.6, rgba(0.0, 0.0, 0.0, 0.0))
}

private func nc2DrawBottomDock(canvas: DashCanvas, _ ctx: DashThemeContext, _ s: TelemetrySnapshot, _ mode: Int, _ accent: DashColor, _ kw: Double, _ isRegen: Bool) {
    let x = 26.0
    let y = 358.0
    let w = 972.0
    let h = 98.0
    nc2GlassCard(canvas, x, y, w, h, 14.0, 0.36, accent, 1.0)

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
    let subC = rgba(220.0, 196.0, 178.0, 0.90)

    let cw = w / 5.0
    var i = 0
    while i < 5 {
        let cx = x + toDouble(i) * cw
        if i > 0 {
            canvas.fillRect(rect: DashRect(x: cx, y: y + 18.0, width: 1.2, height: h - 36.0), color: rgba(255.0, 255.0, 255.0, 0.12))
        }
        if i == 0 {
            nc2CrispText(canvas, "MODE / GEAR", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            nc2CrispText(canvas, nc2GearShort(mode), cx + 18.0, y + 53.0, 28.0, DashFontWeight.heavy, accent, DashTextAlign.left, 0.14, 0.8, withAlpha(accent, 0.50))
            nc2CrispText(canvas, nc2GearCode(mode), cx + 18.0, y + 81.0, 12.0, DashFontWeight.bold, rgba(224.0, 212.0, 200.0, 0.88), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 1 {
            let bCol = low ? rgba(255.0, 68.0, 86.0) : rgba(255.0, 184.0, 48.0)
            nc2CrispText(canvas, "BATTERY", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            nc2CrispText(canvas, batStr, cx + 18.0, y + 53.0, 34.0, DashFontWeight.heavy, bCol, DashTextAlign.left, 0.14, 0.4, withAlpha(bCol, 0.40))
            nc2CrispText(canvas, "\(voltStr) · BMS", cx + 18.0, y + 81.0, 12.0, DashFontWeight.bold, rgba(224.0, 212.0, 200.0, 0.88), DashTextAlign.left, 0.0, 0.8, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 2 {
            nc2CrispText(canvas, "EST. RANGE", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            nc2CrispText(canvas, rngStr, cx + 18.0, y + 53.0, 32.0, DashFontWeight.heavy, rgba(255.0, 248.0, 240.0), DashTextAlign.left, 0.14, 0.4, rgba(255.0, 210.0, 150.0, 0.30))
            nc2CrispText(canvas, "AUTO-LEARNED", cx + 18.0, y + 81.0, 11.5, DashFontWeight.bold, rgba(224.0, 212.0, 200.0, 0.86), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 3 {
            nc2CrispText(canvas, "POWER", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            nc2CrispText(canvas, kwStr, cx + 18.0, y + 53.0, 31.0, DashFontWeight.heavy, kwCol, DashTextAlign.left, 0.14, 0.4, withAlpha(kwCol, 0.45))
            nc2CrispText(canvas, kwSub, cx + 18.0, y + 81.0, 11.5, DashFontWeight.bold, rgba(224.0, 212.0, 200.0, 0.86), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else {
            nc2CrispText(canvas, "TRIP · CLOCK", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            nc2CrispText(canvas, "\(fmt1(s.displayedTripDistanceKm)) km", cx + 18.0, y + 53.0, 27.0, DashFontWeight.heavy, rgba(240.0, 234.0, 226.0), DashTextAlign.left, 0.14, 0.4, rgba(255.0, 184.0, 48.0, 0.25))
            nc2CrispText(canvas, "\(snapshotClockText(s)) · ISO 3200", cx + 18.0, y + 81.0, 12.0, DashFontWeight.bold, rgba(224.0, 212.0, 200.0, 0.88), DashTextAlign.left, 0.0, 0.8, rgba(0.0, 0.0, 0.0, 0.0))
        }
        i = i + 1
    }
}

private func nc2Cinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.34, 0.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(6.0, 7.0, 16.0, 0.95 * a))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 146.0, width: 1024.0 * p, height: 6.0), color: rgba(255.0, 184.0, 48.0, a))
    canvas.fillRect(rect: DashRect(x: 1024.0 * (1.0 - p), y: 334.0, width: 1024.0 * p, height: 6.0), color: rgba(255.0, 36.0, 72.0, a))
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 236.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(255.0, 243.0, 224.0, a), align: DashTextAlign.center, glowColor: rgba(255.0, 100.0, 40.0, 0.72 * a), skew: 0.16, kern: 6.0)
    canvas.drawText(text: "NOCTURNE LIGHT TRAIL · WAYNE FEAT. GEMINI NEON", x: 512.0, y: 306.0, size: 15.5, weight: DashFontWeight.bold, color: rgba(255.0, 184.0, 48.0, a), align: DashTextAlign.center, kern: 3.4)
}

public func drawNocturneTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "nocturne", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0

    let mode = nc2ModeFromGear(ctx.effectiveGear)
    let isSport = mode == 4
    let accent = nc2GearAccent(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isRegen = hasPower && kw < -0.05

    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let lean = dClamp(s.leanAngleDeg, -32.0, 32.0)
    let refTop = dMin(dMax(25.0, s.maxScaleKmh), 72.0)
    let effSpd = (mode >= 1 && mode <= 4) ? s.speedKmh : 0.0
    let spdFrac = dClamp(effSpd / refTop, 0.0, 1.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(4.0, 6.0, 17.0))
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

    let hr = nc2ClockHours(snapshotClockText(s))
    let shift = ctx.fx.seasonSunShiftHours
    let skyMode = nc2SkyMode(hr, shift)
    nc2DrawSkylineAndTrails(canvas, ctx.fx.neonGridPhase, spdFrac, nm, lean, accent, skyMode, hr, shift)

    // Top-right collab header: Wayne feat. Gemini Neon
    nc2CrispText(canvas, "Wayne feat. Gemini Neon", 986.0, 34.0, 15.0, DashFontWeight.heavy, rgba(255.0, 204.0, 148.0, 0.94), DashTextAlign.right, 0.14, 1.4, withAlpha(accent, 0.55))

    let aRide = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aRide > 0.02 {
        nc2CrispText(canvas, "NOCTURNE · EXPRESSWAY TRAILS", 36.0, 50.0, 14.0, DashFontWeight.bold, rgba(255.0, 184.0, 48.0, aRide), DashTextAlign.left, 0.0, 2.2, rgba(0.0, 0.0, 0.0, 0.0))
        let gn = nc2GearName(mode)
        nc2CrispText(canvas, gn, 34.0, 128.0, strLen(gn) > 7 ? 56.0 : 70.0, DashFontWeight.heavy, withAlpha(accent, aRide), DashTextAlign.left, 0.16, 1.2, withAlpha(accent, 0.72 * aRide))
    }

    let aMus = smoothstep(dClamp((musicMix - 0.20) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        nc2DrawMusicCard(canvas, ctx, s, accent, t, aMus)
    }

    // Right Speed Hero with Long-Exposure Light-Trail Ghost
    let lock = nc2LockGlyph(mode)
    let glyph = lock != "" ? lock : dashboardSpeedText(s)
    let hot = lock == "" && effSpd >= 58.0
    var sz = dLerp(286.0, 254.0, musicMix)
    if strLen(glyph) >= 3 { sz = dLerp(222.0, 204.0, musicMix) }
    let cy = dLerp(202.0, 196.0, musicMix)
    let ghostSpan = 6.0 + spdFrac * 18.0 + nm * 16.0
    if lock == "" && effSpd > 2.0 {
        canvas.drawText(text: glyph, x: 986.0 - ghostSpan, y: cy, size: sz, weight: DashFontWeight.heavy, color: rgba(255.0, 92.0, 48.0, 0.26), align: DashTextAlign.right, skew: 0.14, kern: -0.015 * sz)
        canvas.drawText(text: glyph, x: 986.0 - ghostSpan * 0.5, y: cy, size: sz, weight: DashFontWeight.heavy, color: rgba(255.0, 168.0, 68.0, 0.34), align: DashTextAlign.right, skew: 0.14, kern: -0.015 * sz)
    }
    let sc = lock != "" ? accent : (hot ? rgba(255.0, 36.0, 72.0) : rgba(255.0, 243.0, 224.0))
    nc2CrispText(canvas, glyph, 986.0, cy, sz, DashFontWeight.heavy, sc, DashTextAlign.right, 0.14, -0.015 * sz, hot ? rgba(255.0, 36.0, 72.0, 0.72) : rgba(255.0, 123.0, 36.0, 0.65))
    nc2CrispText(canvas, lock != "" ? nc2GearName(mode) : "KM/H", 986.0, 314.0, 20.0, DashFontWeight.heavy, accent, DashTextAlign.right, 0.14, 3.0, withAlpha(accent, 0.55))

    canvas.fillRect(rect: DashRect(x: 736.0, y: 332.0, width: 250.0, height: 6.0), color: rgba(255.0, 255.0, 255.0, 0.14))
    if lock == "" && spdFrac > 0.01 {
        canvas.fillRect(rect: DashRect(x: 736.0, y: 332.0, width: dMax(8.0, 250.0 * spdFrac), height: 6.0), color: hot ? rgba(255.0, 36.0, 72.0) : rgba(255.0, 184.0, 48.0))
    }

    nc2DrawBottomDock(canvas, ctx, s, mode, accent, kw, isRegen)

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        nc2Cinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawNocturneNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let amb = rgba(255.0, 184.0, 48.0)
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

    canvas.drawRadialGradient(cx: 820.0, cy: 205.0, radius: 270.0, colors: [withAlpha(amb, 0.36 * nm), withAlpha(red, 0.16 * nm), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 0.55, 1.0])
    var i = 0
    while i < 14 {
        let ph = nc2Frac(nt * (2.0 + nc2Hash(i + 5)) + nc2Hash(i + 23))
        let x = 1040.0 - ph * 1240.0
        let y = 32.0 + nc2Hash(i + 41) * 300.0
        let a = nm * 0.72 * dSin(nc2Pi * ph)
        canvas.drawLine(x1: x, y1: y, x2: x + 150.0, y2: y, color: i % 2 == 0 ? withAlpha(amb, a) : withAlpha(red, a), width: 2.5, cap: DashLineCap.round)
        i = i + 1
    }
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: 3.0), color: withAlpha(amb, 0.85 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 477.0, width: 1024.0, height: 3.0), color: withAlpha(red, 0.85 * nm))
    canvas.restore()
}
