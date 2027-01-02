// Copyright (c) 2026 Waynedotapk & ZEE5Dash Contributors (GPL-3.0-only)
// Gemini Neon v2.0.2 — Wayne feat. Gemini Neon · 24h Diurnal Synthwave Cluster for ZEEHO AE5i (1024x480)
// Features: 0–72 km/h live neon speed spectrum + synced Wayne feat. Gemini Neon header
//           24h + seasonal celestial sky (Sunrise -> Midday -> Classic Outrun Sunset -> Cyber Moon & Shooting Star)
//           Anti-dazzle speed-integrated neon perspective grid (ctx.fx.neonGridPhase) with road foreground fade
//           Ultra-translucent commuter glass lyric stage + spacious 968x100 full-width bottom telemetry dock
//           7-gear visual accents + 1.20s SPORT neon-blinds entry cinema + sunset-flare nitro

import Foundation

// @ninebot-theme
// id: outrun
// name: Gemini Neon
// shortTag: NEON
// subtitle: 24h 朝阳/落日/霓虹月 · 0–72km/h 车速霓虹变色 · 护眼低频高速网格 · 通透玻璃歌词大屏
// author: Waynedotapk & Gemini Neon
// appearance: dark
// brands: all
// screens: all
// tags: retro, synthwave, neon, gear, music
// entry: drawOutrunTheme
// nitroEntry: drawOutrunNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let gnPi: Double = 3.141592653589793
private let gnHorizon: Double = 248.0

// MARK: - Gear Resolution & 7-Gear Neon Palette

private func gnModeFromGear(_ gear: VehicleGearReading) -> Int {
    if !gear.hasData { return 3 }
    if let raw = gear.rawValue {
        if raw == -3 { return -2 } // PARK
        if raw == -2 { return 0 }  // HILL HOLD
        if raw == -1 { return -1 } // REVERSE
        if raw == 0 { return 5 }   // NEUTRAL
        if raw == 1 { return 1 }   // ASSIST
        if raw == 2 { return 2 }   // ECO
        if raw == 3 { return 3 }   // STREET
        if raw == 4 { return 4 }   // ZEEHO SPORT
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

private func gnGearAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) } // P: cool steel
    if mode == 0 || mode == 5 { return rgba(56.0, 189.0, 248.0) } // H/N: ice azure
    if mode == -1 { return rgba(255.0, 138.0, 36.0) }  // R: amber copper
    if mode == 1 { return rgba(203.0, 213.0, 225.0) }  // ASSIST: titanium silver
    if mode == 2 { return rgba(34.0, 240.0, 184.0) }   // ECO: glacier mint
    if mode == 4 { return rgba(255.0, 30.0, 66.0) }    // ZEEHO SPORT: racing crimson
    return rgba(255.0, 45.0, 149.0)                    // STREET: neon magenta
}

private func gnGearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func gnGearShort(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUT" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "SPORT" }
    return "STREET"
}

private func gnGearCode(_ mode: Int) -> String {
    if mode == -2 { return "GEAR P" }
    if mode == 0 { return "GEAR H" }
    if mode == 5 { return "GEAR N" }
    if mode == -1 { return "GEAR R" }
    if mode == 1 { return "GEAR 01" }
    if mode == 2 { return "GEAR 02" }
    if mode == 4 { return "GEAR S" }
    return "GEAR 03"
}

private func gnLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

// MARK: - Math & Clock Helpers

private func gnHash(_ i: Int) -> Double {
    let v = dSin(toDouble(i) * 12.9898 + 4.1414) * 43758.5453
    return v - toDouble(floorInt(v))
}

private func gnFrac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

private func gnSqrt(_ v: Double) -> Double {
    if v <= 0.0 { return 0.0 }
    var x = v > 1.0 ? v : 1.0
    var i = 0
    while i < 7 {
        x = 0.5 * (x + v / x)
        i = i + 1
    }
    return x
}

private func gnDigit(_ ch: String) -> Int {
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

// Parses "HH:MM" from snapshotClockText(s) into fractional hour [0.0, 24.0)
private func gnClockHours(_ clockStr: String) -> Double {
    if strLen(clockStr) < 5 { return 18.16 }
    let h = gnDigit(strCharAt(clockStr, 0)) * 10 + gnDigit(strCharAt(clockStr, 1))
    let m = gnDigit(strCharAt(clockStr, 3)) * 10 + gnDigit(strCharAt(clockStr, 4))
    return dClamp(toDouble(h) + toDouble(m) / 60.0, 0.0, 23.99)
}

private func gnFmtMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let mins = sec / 60
    let rem = sec - mins * 60
    return "\(fmtInt2(mins)):\(fmtInt2(rem))"
}

// MARK: - Speed-Reactive Neon Spectrum (Calibrated to real AE5i 0–72 km/h!)
// 0–22: Ice Cyan | 22–42: Cyber Violet-Magenta | 42–58: Sunset Amber-Gold | 58–72+: Laser Crimson Overdrive

private func gnSpeedMidColor(_ spd: Double) -> DashColor {
    let cCyan = rgba(95.0, 246.0, 255.0)
    let cSky = rgba(70.0, 210.0, 255.0)
    let cMag = rgba(218.0, 68.0, 255.0)
    let cGold = rgba(255.0, 184.0, 48.0)
    let cCrim = rgba(255.0, 24.0, 72.0)
    if spd <= 22.0 {
        return mixColor(cCyan, cSky, dClamp(spd / 22.0, 0.0, 1.0))
    }
    if spd <= 42.0 {
        return mixColor(cSky, cMag, (spd - 22.0) / 20.0)
    }
    if spd <= 58.0 {
        return mixColor(cMag, cGold, (spd - 42.0) / 16.0)
    }
    return mixColor(cGold, cCrim, dClamp((spd - 58.0) / 14.0, 0.0, 1.0))
}

private func gnSpeedBotColor(_ spd: Double) -> DashColor {
    let c0 = rgba(0.0, 185.0, 255.0)
    let c1 = rgba(90.0, 130.0, 255.0)
    let c2 = rgba(255.0, 45.0, 149.0)
    let c3 = rgba(255.0, 108.0, 24.0)
    let c4 = rgba(255.0, 14.0, 54.0)
    if spd <= 22.0 {
        return mixColor(c0, c1, dClamp(spd / 22.0, 0.0, 1.0))
    }
    if spd <= 42.0 {
        return mixColor(c1, c2, (spd - 22.0) / 20.0)
    }
    if spd <= 58.0 {
        return mixColor(c2, c3, (spd - 42.0) / 16.0)
    }
    return mixColor(c3, c4, dClamp((spd - 58.0) / 14.0, 0.0, 1.0))
}

// MARK: - 24h + Seasonal Celestial Phase (0=Sunrise, 1=Midday, 2=Sunset, 3=Cyber Moon)

private func gnSkyMode(_ hr: Double, _ shift: Double) -> Int {
    let dawnStart = 5.8 - shift * 0.75
    let dawnEnd = dawnStart + 3.6
    let sunsetStart = 16.2 + shift * 0.85
    let sunsetEnd = sunsetStart + 3.1
    if hr >= dawnStart && hr < dawnEnd { return 0 }
    if hr >= dawnEnd && hr < sunsetStart { return 1 }
    if hr >= sunsetStart && hr <= sunsetEnd { return 2 }
    return 3
}

private func gnSkyLabel(_ skyMode: Int) -> String {
    if skyMode == 0 { return "清晨朝阳" }
    if skyMode == 1 { return "午后晴空" }
    if skyMode == 2 { return "经典落日" }
    return "深夜霓虹月"
}

// MARK: - Translucent Glass Card & Crisp Shadowed Text Helpers

private func gnGlassCard(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ borderCol: DashColor, _ accentCol: DashColor, _ alpha: Double) {
    let box = DashRect(x: x, y: y, width: w, height: h)
    let p = DashPath()
    p.addRoundedRect(box, r)
    canvas.fillPath(path: p, color: rgba(7.0, 3.0, 19.0, 0.30 * alpha))
    canvas.strokePath(path: p, color: withAlpha(borderCol, 0.48 * alpha), lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.round)
    // Top-left neon signature bar + corner L-brackets
    canvas.fillRect(rect: DashRect(x: x + 14.0, y: y - 1.5, width: 52.0, height: 2.8), color: withAlpha(accentCol, 0.92 * alpha))
    let bl = 11.0
    let cTick = withAlpha(accentCol, 0.88 * alpha)
    canvas.fillRect(rect: DashRect(x: x - 1.0, y: y - 1.0, width: bl, height: 2.0), color: cTick)
    canvas.fillRect(rect: DashRect(x: x - 1.0, y: y - 1.0, width: 2.0, height: bl), color: cTick)
    canvas.fillRect(rect: DashRect(x: x + w - bl + 1.0, y: y + h - 1.0, width: bl, height: 2.0), color: cTick)
    canvas.fillRect(rect: DashRect(x: x + w - 1.0, y: y + h - bl + 1.0, width: 2.0, height: bl), color: cTick)
}

private func gnCrispText(
    canvas: DashCanvas,
    _ text: String,
    _ x: Double,
    _ y: Double,
    _ size: Double,
    _ weight: DashFontWeight,
    _ color: DashColor,
    _ align: DashTextAlign,
    _ skew: Double,
    _ kern: Double,
    _ glow: DashColor
) {
    // Pass 1: crisp dark backing offset so text stays razor-sharp over translucent neon glass
    canvas.drawText(
        text: text, x: x, y: y + 1.4, size: size, weight: weight,
        color: rgba(4.0, 2.0, 12.0, 0.78), align: align, skew: skew, kern: kern
    )
    // Pass 2: luminous foreground text
    canvas.drawText(
        text: text, x: x, y: y, size: size, weight: weight,
        color: color, align: align, glowColor: glow, skew: skew, kern: kern
    )
}

// MARK: - Celestial Sun / Cyber Moon + Wireframe Mountains + Anti-Dazzle Neon Grid

private func gnDrawSun(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ hz: Double, _ topC: DashColor, _ midC: DashColor, _ botC: DashColor, _ cutC: DashColor) {
    let bands = 24
    let step = (r * 2.0) / toDouble(bands)
    var i = 0
    while i < bands {
        let yy = cy - r + toDouble(i) * step
        if yy < hz {
            let bh = dMin(step + 0.9, hz - yy)
            let dy = (yy + bh * 0.5 - cy) / r
            let sq = 1.0 - dy * dy
            if sq > 0.002 {
                let hw = r * gnSqrt(sq) * 1.01
                let tt = dClamp((yy - (cy - r)) / (r * 2.0), 0.0, 1.0)
                let col = tt < 0.5 ? mixColor(topC, midC, tt * 2.0) : mixColor(midC, botC, (tt - 0.5) * 2.0)
                canvas.fillRect(rect: DashRect(x: cx - hw, y: yy, width: hw * 2.0, height: bh), color: col)
            }
        }
        i = i + 1
    }
    var k = 0
    while k < 4 {
        let f = 0.24 + toDouble(k) * 0.16
        let y0 = cy + r * (f - 0.10)
        let sh = 2.8 + toDouble(k) * 2.3
        if y0 < hz {
            let dy2 = (y0 + sh * 0.5 - cy) / r
            let sq2 = 1.0 - dy2 * dy2
            if sq2 > 0.002 {
                let hw2 = r * gnSqrt(sq2) * 1.02
                canvas.fillRect(rect: DashRect(x: cx - hw2, y: y0, width: hw2 * 2.0, height: dMin(sh, hz - y0)), color: cutC)
            }
        }
        k = k + 1
    }
}

private func gnDrawMountain(canvas: DashCanvas, _ x1: Double, _ xm: Double, _ ym: Double, _ x2: Double, _ hz: Double, _ ridgeOff: Double, _ edgeCol: DashColor, _ accent: DashColor) {
    let p = DashPath()
    p.moveTo(x1, hz)
    p.lineTo(xm, ym)
    p.lineTo(x2, hz)
    p.close()
    canvas.fillPath(path: p, color: rgba(16.0, 5.0, 34.0, 0.96))
    canvas.strokePath(path: p, color: withAlpha(edgeCol, 0.84), lineWidth: 1.7, cap: DashLineCap.butt, join: DashLineJoin.round)
    canvas.drawLine(x1: xm, y1: ym, x2: xm + ridgeOff, y2: hz, color: withAlpha(accent, 0.36), width: 1.0, cap: DashLineCap.butt)
}

private func gnDrawScene(
    canvas: DashCanvas,
    _ hr: Double,
    _ seasonShift: Double,
    _ skyMode: Int,
    _ t: Double,
    _ gridPhase: Double,
    _ spdFrac: Double,
    _ nm: Double,
    _ lean: Double,
    _ accent: DashColor,
    _ vh: Double,
    _ hz: Double
) {
    let dawnStart = 5.8 - seasonShift * 0.75
    let dawnEnd = dawnStart + 3.6
    let sunsetStart = 16.2 + seasonShift * 0.85
    let sunsetEnd = sunsetStart + 3.1

    var skyTop = rgba(4.0, 2.0, 14.0)
    var skyMid = rgba(14.0, 6.0, 36.0)
    var skyBot = rgba(36.0, 10.0, 68.0)
    var starAlpha = 1.0
    var sunX = 460.0
    var sunY = 122.0
    var sunR = 76.0
    var bodyTop = rgba(235.0, 250.0, 255.0)
    var bodyMid = rgba(110.0, 238.0, 255.0)
    var bodyBot = rgba(165.0, 92.0, 255.0)

    if skyMode == 0 {
        let f = dClamp((hr - dawnStart) / 3.6, 0.0, 1.0)
        skyTop = mixColor(rgba(12.0, 8.0, 36.0), rgba(18.0, 32.0, 92.0), f)
        skyMid = mixColor(rgba(72.0, 26.0, 76.0), rgba(42.0, 78.0, 152.0), f)
        skyBot = mixColor(rgba(255.0, 116.0, 82.0), rgba(255.0, 198.0, 112.0), f)
        starAlpha = dClamp(1.0 - f * 2.2, 0.0, 0.82)
        sunX = dLerp(260.0, 410.0, f)
        sunY = dLerp(255.0, 128.0, f)
        sunR = dLerp(136.0, 98.0, f)
        bodyTop = rgba(255.0, 250.0, 200.0)
        bodyMid = mixColor(rgba(255.0, 192.0, 92.0), accent, 0.16)
        bodyBot = mixColor(rgba(255.0, 88.0, 118.0), accent, 0.28)
    } else if skyMode == 1 {
        let span = dMax(1.0, sunsetStart - dawnEnd)
        let f = dClamp((hr - dawnEnd) / span, 0.0, 1.0)
        skyTop = rgba(10.0, 22.0, 76.0)
        skyMid = rgba(28.0, 56.0, 138.0)
        skyBot = rgba(98.0, 42.0, 146.0)
        starAlpha = 0.08
        sunX = dLerp(410.0, 560.0, f)
        let arcD = f - 0.45
        sunY = 98.0 + arcD * arcD * 110.0
        sunR = 86.0
        bodyTop = rgba(255.0, 255.0, 235.0)
        bodyMid = mixColor(rgba(255.0, 232.0, 125.0), accent, 0.16)
        bodyBot = mixColor(rgba(0.0, 232.0, 255.0), accent, 0.28)
    } else if skyMode == 2 {
        let f = dClamp((hr - sunsetStart) / 3.1, 0.0, 1.0)
        skyTop = mixColor(rgba(14.0, 16.0, 62.0), rgba(8.0, 2.0, 22.0), f)
        skyMid = mixColor(rgba(44.0, 18.0, 92.0), rgba(36.0, 8.0, 66.0), f)
        skyBot = mixColor(rgba(148.0, 36.0, 118.0), rgba(92.0, 14.0, 88.0), f)
        starAlpha = dClamp((f - 0.35) * 1.4, 0.0, 0.80)
        sunX = dLerp(560.0, 480.0, f)
        sunY = dLerp(136.0, 246.0, f)
        sunR = dLerp(96.0, 142.0, f)
        bodyTop = rgba(255.0, 236.0, 98.0)
        bodyMid = mixColor(rgba(255.0, 136.0, 52.0), accent, 0.18)
        bodyBot = mixColor(rgba(255.0, 36.0, 148.0), accent, 0.32)
    } else {
        let nHr = hr >= sunsetEnd ? (hr - sunsetEnd) : (hr + (24.0 - sunsetEnd))
        let nSpan = dMax(4.0, 24.0 - (sunsetEnd - dawnStart))
        let f = dClamp(nHr / nSpan, 0.0, 1.0)
        sunX = dLerp(310.0, 610.0, f)
        sunY = 126.0 - dSin(f * gnPi) * 34.0
        sunR = 74.0
    }

    // 1. Sky Gradient (native full-height sky up to dynamic horizon hz)
    let hzShift = hz - gnHorizon
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: hz),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: hz,
        colors: [skyTop, skyMid, skyBot],
        locations: [0.0, 0.58, 1.0]
    )

    // 2. Twinkling Starfield + Night Shooting Star
    if starAlpha > 0.02 {
        var si = 0
        while si < 32 {
            let sx = gnFrac(dSin(toDouble(si) * 3.17 + 1.3) * 43.1) * 1024.0
            let sy = 10.0 + gnFrac(dSin(toDouble(si) * 5.31 + 2.1) * 17.7) * (hz - 30.0)
            let sr = 0.85 + toDouble(si % 3) * 0.45
            let tw = 0.35 + 0.65 * (0.5 + 0.5 * dSin(t * 1.8 + toDouble(si) * 1.37))
            canvas.fillCircle(cx: sx, cy: sy, radius: sr, color: rgba(242.0, 248.0, 255.0, starAlpha * tw))
            si = si + 1
        }
        if skyMode == 3 {
            let cyc = gnFrac(t * 0.22)
            if cyc < 0.14 {
                let p = cyc / 0.14
                let mx = dLerp(840.0, 540.0, p)
                let my = dLerp(34.0, 124.0 + hzShift * 0.5, p)
                canvas.drawLine(x1: mx, y1: my, x2: mx + 68.0, y2: my - 21.0, color: rgba(160.0, 248.0, 255.0, 0.85 * (1.0 - p)), width: 2.0, cap: DashLineCap.round)
            }
        }
    }

    // 3. Celestial Halo + Sun / Cyber Crescent Moon (100% ROUND on both 480 & 600!)
    let effSunY = sunY + hzShift * 0.85
    let haloCol = skyMode == 3 ? rgba(95.0, 246.0, 255.0) : bodyMid
    canvas.drawRadialGradient(
        cx: sunX, cy: effSunY, radius: sunR * 2.35,
        colors: [withAlpha(haloCol, 0.42 + 0.18 * nm), withAlpha(bodyBot, 0.14), rgba(0.0, 0.0, 0.0, 0.0)],
        locations: [0.0, 0.52, 1.0]
    )
    if skyMode == 3 {
        canvas.fillCircle(cx: sunX, cy: effSunY, radius: sunR, color: rgba(128.0, 240.0, 255.0))
        canvas.fillCircle(cx: sunX + sunR * 0.36, cy: effSunY - sunR * 0.18, radius: sunR * 0.86, color: withAlpha(skyMid, 0.96))
        canvas.drawArc(cx: sunX, cy: effSunY, radius: sunR, startDeg: 0.0, endDeg: 360.0, color: rgba(95.0, 246.0, 255.0, 0.55), lineWidth: 1.8, cap: DashLineCap.butt)
    } else {
        gnDrawSun(canvas, sunX, effSunY, sunR, hz, bodyTop, bodyMid, bodyBot, withAlpha(skyBot, 0.92))
    }

    // 4. Full-Width Synthwave Wireframe Mountain Range
    let mBase = skyMode == 0 ? rgba(255.0, 196.0, 120.0) : rgba(95.0, 246.0, 255.0)
    let mEdge = mixColor(mBase, accent, 0.38)
    gnDrawMountain(canvas, 0.0, 78.0, 178.0 + hzShift, 162.0, hz, 18.0, mEdge, accent)
    gnDrawMountain(canvas, 118.0, 212.0, 152.0 + hzShift, 314.0, hz, -16.0, mEdge, accent)
    gnDrawMountain(canvas, 262.0, 344.0, 194.0 + hzShift, 428.0, hz, 14.0, mEdge, accent)
    gnDrawMountain(canvas, 548.0, 636.0, 158.0 + hzShift, 728.0, hz, -18.0, mEdge, accent)
    gnDrawMountain(canvas, 682.0, 774.0, 176.0 + hzShift, 868.0, hz, 16.0, mEdge, accent)
    gnDrawMountain(canvas, 838.0, 922.0, 164.0 + hzShift, 1024.0, hz, -16.0, mEdge, accent)

    // 5. Highway Floor + Shimmering Celestial Road Reflection
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: hz, width: 1024.0, height: vh - hz),
        x1: 0.0, y1: hz, x2: 0.0, y2: vh,
        colors: [rgba(34.0, 7.0, 58.0), rgba(12.0, 4.0, 26.0), rgba(5.0, 2.0, 13.0)],
        locations: [0.0, 0.55, 1.0]
    )
    canvas.drawRadialGradient(
        cx: sunX, cy: hz + 44.0, radius: 195.0,
        colors: [withAlpha(haloCol, 0.24), withAlpha(accent, 0.10), rgba(0.0, 0.0, 0.0, 0.0)],
        locations: [0.0, 0.55, 1.0]
    )

    // 6. Dual-Tone Neon Perspective Highway Grid (native full-height down to vh!)
    let neonHot = mixColor(rgba(255.0, 45.0, 149.0), accent, 0.52)
    let neonCyan = rgba(0.0, 245.0, 255.0)
    let boost = 0.74 + spdFrac * 0.36 + nm * 0.25

    let vpx = 512.0 + lean * 1.1
    var k = -6
    while k <= 6 {
        let xb = 512.0 + toDouble(k) * 156.0
        let isEdge = k == -2 || k == 2
        let isCenter = k == 0
        let railCol = isEdge ? neonCyan : (isCenter ? rgba(255.0, 255.0, 255.0) : neonHot)
        let rAlpha = isEdge ? 0.64 : (isCenter ? 0.16 : 0.32 * boost)
        let rw = isEdge ? 2.1 : 1.2
        canvas.drawLine(x1: vpx, y1: hz, x2: xb, y2: vh, color: withAlpha(railCol, rAlpha), width: rw, cap: DashLineCap.butt)
        k = k + 1
    }

    let dockFadeStart = vh - 138.0
    var j = 0
    while j < 12 {
        let p = gnFrac(toDouble(j) / 12.0 + gridPhase)
        if p >= 0.03 {
            let depth = p * p * (0.58 + 0.42 * p)
            let yy = hz + (vh - hz) * depth
            let dockFade = yy <= dockFadeStart ? 1.0 : dLerp(1.0, 0.26, dClamp((yy - dockFadeStart) / 96.0, 0.0, 1.0))
            let a = dClamp((0.18 + 0.68 * p) * boost * dockFade, 0.0, 0.92)
            let lw = 1.0 + 1.8 * p
            let rowCol = j % 3 == 0 ? mixColor(neonCyan, neonHot, 0.42) : neonHot
            canvas.fillRect(rect: DashRect(x: 0.0, y: yy - lw * 1.1, width: 1024.0, height: lw * 3.2), color: withAlpha(rowCol, a * 0.24))
            canvas.fillRect(rect: DashRect(x: 0.0, y: yy, width: 1024.0, height: lw), color: withAlpha(mixColor(rowCol, rgba(255.0, 255.0, 255.0), 0.24 * p), a))
        }
        j = j + 1
    }

    canvas.fillRect(rect: DashRect(x: 0.0, y: hz - 8.0, width: 1024.0, height: 16.0), color: withAlpha(neonHot, 0.24 + 0.14 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: hz - 1.5, width: 1024.0, height: 3.0), color: withAlpha(neonHot, 0.95))
    canvas.fillRect(rect: DashRect(x: 0.0, y: hz - 0.5, width: 1024.0, height: 1.1), color: rgba(255.0, 250.0, 255.0, 0.85))
}

// MARK: - Top-Right Synced Neon Tribute Header ("Wayne feat. Gemini Neon")

private func gnDrawTopRightTribute(canvas: DashCanvas, _ spdMid: DashColor, _ spdFrac: Double) {
    let col = mixColor(spdMid, rgba(255.0, 255.0, 255.0), 0.22)
    let glow = withAlpha(spdMid, 0.72 + spdFrac * 0.26)
    gnCrispText(
        canvas, "Wayne feat. Gemini Neon", 986.0, 34.0, 15.5,
        DashFontWeight.heavy, withAlpha(col, 0.96), DashTextAlign.right, 0.14, 1.4, glow
    )
    let lineW = 148.0 + spdFrac * 96.0
    canvas.fillLinearGradient(
        rect: DashRect(x: 986.0 - lineW, y: 49.0, width: lineW, height: 1.8),
        x1: 986.0 - lineW, y1: 49.0, x2: 986.0, y2: 49.0,
        colors: [rgba(0.0, 0.0, 0.0, 0.0), withAlpha(spdMid, 0.88)],
        locations: [0.0, 1.0]
    )
}

// MARK: - Hero Speed Numeral (Right-Anchored · 0–72 km/h Neon Spectrum)

private func gnDrawSpeedHero(canvas: DashCanvas, _ s: TelemetrySnapshot, _ mode: Int, _ accent: DashColor, _ spdMid: DashColor, _ spdBot: DashColor, _ spdFrac: Double, _ musicMix: Double, _ t: Double, _ nm: Double, _ extraY: Double) {
    let lock = gnLockGlyph(mode)
    let glyph = lock != "" ? lock : dashboardSpeedText(s)
    let isLocked = lock != ""
    let boost600 = extraY > 40.0 ? 1.08 : 1.0
    var size = dLerp(290.0, 260.0, musicMix) * boost600
    if strLen(glyph) >= 3 {
        size = dLerp(222.0, 206.0, musicMix) * boost600
    } else if isLocked {
        size = dLerp(310.0, 276.0, musicMix) * boost600
    }
    let cy = dLerp(202.0, 194.0, musicMix) + extraY * 0.44
    let nx = 986.0 + dSin(t * 72.0) * 2.4 * nm
    let activeMid = isLocked ? accent : spdMid
    let activeBot = isLocked ? mixColor(accent, rgba(20.0, 10.0, 40.0), 0.25) : spdBot

    let overdrive = isLocked ? 0.0 : dClamp((s.speedKmh - 56.0) / 16.0, 0.0, 1.0)
    let chroma = dMax(overdrive, nm)
    if chroma > 0.02 {
        let off = 6.0 * chroma
        canvas.drawText(text: glyph, x: nx - off, y: cy, size: size, weight: DashFontWeight.heavy, color: rgba(0.0, 245.0, 255.0, 0.44 * chroma), align: DashTextAlign.right, skew: 0.14, kern: -0.015 * size)
        canvas.drawText(text: glyph, x: nx + off, y: cy, size: size, weight: DashFontWeight.heavy, color: rgba(255.0, 24.0, 72.0, 0.48 * chroma), align: DashTextAlign.right, skew: 0.14, kern: -0.015 * size)
    }

    canvas.drawGradientText(
        text: glyph, x: nx, y: cy, size: size,
        colors: [rgba(255.0, 255.0, 255.0), activeMid, activeBot],
        glowColor: withAlpha(activeMid, 0.58 + 0.34 * dMax(spdFrac, nm)),
        skew: 0.14, align: DashTextAlign.right, kern: -0.015 * size, horizontal: false
    )

    let unitY = dLerp(320.0, 308.0, musicMix) + extraY * 0.68
    let unitText = isLocked ? gnGearName(mode) : "KM/H"
    gnCrispText(canvas, unitText, nx, unitY, 20.0, DashFontWeight.heavy, withAlpha(activeMid, 0.98), DashTextAlign.right, 0.14, 3.0, withAlpha(activeMid, 0.72))

    let bw = 250.0
    let bx = nx - bw
    let by = unitY + 17.0
    canvas.drawPill(rect: DashRect(x: bx, y: by, width: bw, height: 7.0), fill: rgba(255.0, 255.0, 255.0, 0.14), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 3.5)
    if !isLocked && spdFrac > 0.01 {
        let fw = dMax(10.0, bw * spdFrac)
        canvas.fillLinearGradient(
            rect: DashRect(x: bx, y: by, width: fw, height: 7.0),
            x1: bx, y1: by, x2: bx + bw, y2: by,
            colors: [rgba(95.0, 246.0, 255.0), rgba(218.0, 68.0, 255.0), rgba(255.0, 184.0, 48.0), rgba(255.0, 24.0, 72.0)],
            locations: [0.0, 0.35, 0.70, 1.0]
        )
    }
}

// MARK: - Left Zone: Open-Sky Riding Gear Hero <-> Spacious Translucent Music Stage

private func gnDrawRidingLeft(canvas: DashCanvas, _ mode: Int, _ accent: DashColor, _ alpha: Double) {
    if alpha <= 0.02 { return }
    gnCrispText(canvas, "ZEEHO AE5i · GEMINI NEON", 36.0, 44.0, 15.0, DashFontWeight.bold, rgba(95.0, 246.0, 255.0, alpha), DashTextAlign.left, 0.0, 2.6, rgba(95.0, 246.0, 255.0, 0.55 * alpha))
    let gName = gnGearName(mode)
    let gSz = strLen(gName) > 7 ? 56.0 : 68.0
    gnCrispText(canvas, gName, 34.0, 118.0, gSz, DashFontWeight.heavy, withAlpha(accent, alpha), DashTextAlign.left, 0.16, 1.2, withAlpha(accent, 0.72 * alpha))

    let lit = (mode >= 1 && mode <= 4) ? mode : 0
    var i = 0
    while i < 4 {
        let bx = 38.0 + toDouble(i) * 74.0
        let by = 170.0
        let bw = 56.0
        let bh = 11.0
        let sk = 6.0
        let bar = DashPath()
        bar.moveTo(bx + sk, by)
        bar.lineTo(bx + bw + sk, by)
        bar.lineTo(bx + bw, by + bh)
        bar.lineTo(bx, by + bh)
        bar.close()
        canvas.fillPath(path: bar, color: i < lit ? withAlpha(accent, alpha) : rgba(255.0, 255.0, 255.0, 0.14 * alpha))
        i = i + 1
    }
}

private func gnDrawMusicStage(canvas: DashCanvas, _ ctx: DashThemeContext, _ s: TelemetrySnapshot, _ accent: DashColor, _ t: Double, _ alpha: Double) {
    if alpha <= 0.02 { return }
    let x = 28.0
    let y = 22.0
    let w = 556.0
    let h = 304.0
    gnGlassCard(canvas, x, y, w, h, 14.0, rgba(95.0, 246.0, 255.0), accent, alpha)

    let ax = x + 18.0
    let ay = y + 18.0
    let asz = 74.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: ax + asz * 0.5, cy: ay + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.fillLinearGradient(
            rect: DashRect(x: ax, y: ay, width: asz, height: asz),
            x1: ax, y1: ay, x2: ax + asz, y2: ay + asz,
            colors: [withAlpha(accent, 0.85 * alpha), rgba(0.0, 245.0, 255.0, 0.85 * alpha)],
            locations: [0.0, 1.0]
        )
        canvas.drawText(text: "NEON", x: ax + asz * 0.5, y: ay + asz * 0.52, size: 18.0, weight: DashFontWeight.heavy, color: rgba(9.0, 4.0, 22.0, alpha), align: DashTextAlign.center)
    }

    canvas.setFontDesign(design: DashFontDesign.mecha)
    gnCrispText(canvas, "NOW PLAYING · BLUETOOTH LYRIC", ax + asz + 16.0, ay + 12.0, 11.0, DashFontWeight.bold, rgba(95.0, 246.0, 255.0, alpha), DashTextAlign.left, 0.0, 1.8, rgba(0.0, 0.0, 0.0, 0.0))

    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let titleLine = strWrapLine(titleRaw, 22, 0)
    let artistLine = strWrapLine(s.mediaArtist, 28, 0)
    if strLen(titleLine) > 0 {
        gnCrispText(canvas, titleLine, ax + asz + 16.0, ay + 38.0, 21.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }
    if strLen(artistLine) > 0 {
        gnCrispText(canvas, artistLine, ax + asz + 16.0, ay + 63.0, 14.0, DashFontWeight.medium, rgba(228.0, 220.0, 248.0, 0.92 * alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }

    // 6 smooth neon EQ bars top-right inside music card
    var ei = 0
    while ei < 6 {
        let eh = 7.0 + 22.0 * dAbs(dSin(t * 2.8 + toDouble(ei) * 0.95))
        let ex = x + w - 82.0 + toDouble(ei) * 11.0
        let ecol = ei % 2 == 0 ? rgba(95.0, 246.0, 255.0, 0.90 * alpha) : withAlpha(accent, 0.90 * alpha)
        canvas.fillRect(rect: DashRect(x: ex, y: ay + 58.0 - eh, width: 6.0, height: eh), color: ecol)
        ei = ei + 1
    }

    canvas.fillRect(rect: DashRect(x: x + 18.0, y: y + 108.0, width: w - 36.0, height: 1.2), color: rgba(95.0, 246.0, 255.0, 0.22 * alpha))

    // Previous Lyric + GIANT Wide Glowing Current Lyrics (2 lines, 516px wide!)
    let prev = ctx.fx.previousMediaTitle
    if strLen(prev) > 0 {
        gnCrispText(canvas, strWrapLine(prev, 34, 0), x + 20.0, y + 140.0, 15.0, DashFontWeight.medium, rgba(210.0, 198.0, 242.0, 0.80 * alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let fade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.38, 0.0, 1.0))
    let dy = (1.0 - fade) * 10.0
    let la = alpha * (0.25 + 0.75 * fade)
    let line0 = strWrapLine(lyric, 24, 0)
    let line1 = strWrapLine(lyric, 24, 1)
    if strLen(line0) > 0 {
        gnCrispText(canvas, line0, x + 20.0, y + 190.0 + dy, 31.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, la), DashTextAlign.left, 0.0, 0.4, rgba(0.0, 245.0, 255.0, 0.65 * la))
    }
    if strLen(line1) > 0 {
        gnCrispText(canvas, line1, x + 20.0, y + 234.0 + dy, 31.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, la), DashTextAlign.left, 0.0, 0.4, withAlpha(accent, 0.65 * la))
    }

    // Progress Bar & Timers
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    let py = y + 272.0
    let pw = w - 36.0
    canvas.drawPill(rect: DashRect(x: x + 18.0, y: py, width: pw, height: 5.0), fill: rgba(255.0, 255.0, 255.0, 0.16 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    if prog > 0.005 {
        canvas.fillLinearGradient(
            rect: DashRect(x: x + 18.0, y: py, width: dMax(6.0, pw * prog), height: 5.0),
            x1: x + 18.0, y1: py, x2: x + 18.0 + pw, y2: py,
            colors: [rgba(0.0, 245.0, 255.0, alpha), withAlpha(accent, alpha)],
            locations: [0.0, 1.0]
        )
    }
    gnCrispText(canvas, gnFmtMMSS(s.mediaDurationSec * prog), x + 18.0, py + 17.0, 12.0, DashFontWeight.bold, rgba(220.0, 232.0, 248.0, 0.90 * alpha), DashTextAlign.left, 0.0, 0.6, rgba(0.0, 0.0, 0.0, 0.0))
    gnCrispText(canvas, gnFmtMMSS(s.mediaDurationSec), x + w - 18.0, py + 17.0, 12.0, DashFontWeight.bold, rgba(220.0, 232.0, 248.0, 0.90 * alpha), DashTextAlign.right, 0.0, 0.6, rgba(0.0, 0.0, 0.0, 0.0))
}

// MARK: - Bottom Full-Width Translucent Telemetry Dock (Always Large & Spacious!)

private func gnDrawBottomDock(canvas: DashCanvas, _ ctx: DashThemeContext, _ s: TelemetrySnapshot, _ mode: Int, _ accent: DashColor, _ kw: Double, _ isRegen: Bool, _ skyLabel: String) {
    let x = 28.0
    let y = 358.0
    let w = 968.0
    let h = 100.0
    gnGlassCard(canvas, x, y, w, h, 14.0, rgba(255.0, 45.0, 149.0), accent, 1.0)

    let batPct = ctx.battery.percent ?? 0
    let low = ctx.battery.hasData && batPct <= 20
    let batStr = ctx.battery.hasData ? "\(batPct)%" : "--"
    var voltStr = "-- V"
    if let v = ctx.battery.voltageVolts { voltStr = "\(fmt1(v)) V" }
    var rngStr = "-- km"
    if let rKm = s.vehicleRangeKm { rngStr = "\(roundInt(rKm)) km" }
    let kwStr = isRegen ? "-\(fmt1(dAbs(kw))) kW" : "\(fmt1(dMax(0.0, kw))) kW"
    let kwCol = isRegen ? rgba(46.0, 238.0, 168.0) : (kw > 4.0 ? rgba(255.0, 77.0, 109.0) : rgba(255.0, 184.0, 48.0))
    let kwSub = isRegen ? "REGEN ACTIVE" : (kw > 4.0 ? "HIGH BOOST" : "DRIVE FLOW")

    let cw = w / 5.0
    var i = 0
    while i < 5 {
        let cx = x + toDouble(i) * cw
        if i > 0 {
            canvas.fillRect(rect: DashRect(x: cx, y: y + 18.0, width: 1.2, height: h - 36.0), color: rgba(255.0, 255.0, 255.0, 0.14))
        }
        canvas.setFontDesign(design: DashFontDesign.mecha)
        if i == 0 {
            gnCrispText(canvas, "MODE / GEAR", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, rgba(226.0, 192.0, 248.0, 0.92), DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            gnCrispText(canvas, gnGearShort(mode), cx + 18.0, y + 54.0, 28.0, DashFontWeight.heavy, accent, DashTextAlign.left, 0.14, 0.8, withAlpha(accent, 0.55))
            gnCrispText(canvas, gnGearCode(mode), cx + 18.0, y + 83.0, 12.0, DashFontWeight.bold, rgba(204.0, 222.0, 245.0, 0.90), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 1 {
            let bCol = low ? rgba(255.0, 68.0, 86.0) : rgba(95.0, 246.0, 255.0)
            gnCrispText(canvas, "BATTERY", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, rgba(226.0, 192.0, 248.0, 0.92), DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            gnCrispText(canvas, batStr, cx + 18.0, y + 54.0, 34.0, DashFontWeight.heavy, bCol, DashTextAlign.left, 0.14, 0.4, withAlpha(bCol, 0.48))
            gnCrispText(canvas, voltStr, cx + 18.0, y + 83.0, 12.5, DashFontWeight.bold, rgba(204.0, 222.0, 245.0, 0.90), DashTextAlign.left, 0.0, 0.8, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 2 {
            gnCrispText(canvas, "EST. RANGE", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, rgba(226.0, 192.0, 248.0, 0.92), DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            gnCrispText(canvas, rngStr, cx + 18.0, y + 54.0, 32.0, DashFontWeight.heavy, rgba(248.0, 250.0, 252.0), DashTextAlign.left, 0.14, 0.4, rgba(255.0, 255.0, 255.0, 0.30))
            gnCrispText(canvas, "AUTO-LEARNED", cx + 18.0, y + 83.0, 11.5, DashFontWeight.bold, rgba(204.0, 222.0, 245.0, 0.88), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 3 {
            gnCrispText(canvas, "POWER", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, rgba(226.0, 192.0, 248.0, 0.92), DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            gnCrispText(canvas, kwStr, cx + 18.0, y + 54.0, 31.0, DashFontWeight.heavy, kwCol, DashTextAlign.left, 0.14, 0.4, withAlpha(kwCol, 0.50))
            gnCrispText(canvas, kwSub, cx + 18.0, y + 83.0, 11.5, DashFontWeight.bold, rgba(204.0, 222.0, 245.0, 0.88), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else {
            gnCrispText(canvas, "TRIP · TIME", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, rgba(226.0, 192.0, 248.0, 0.92), DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            gnCrispText(canvas, "\(fmt1(s.displayedTripDistanceKm)) km", cx + 18.0, y + 54.0, 26.0, DashFontWeight.heavy, rgba(226.0, 232.0, 240.0), DashTextAlign.left, 0.14, 0.4, rgba(95.0, 246.0, 255.0, 0.30))
            canvas.setFontDesign(design: DashFontDesign.standard)
            gnCrispText(canvas, snapshotClockText(s), cx + 18.0, y + 83.0, 13.0, DashFontWeight.bold, rgba(204.0, 222.0, 245.0, 0.90), DashTextAlign.left, 0.0, 0.6, rgba(0.0, 0.0, 0.0, 0.0))
            canvas.setFontDesign(design: DashFontDesign.mecha)
        }
        i = i + 1
    }
}

// MARK: - Preserved 1.20s SPORT Neon-Blinds Entry Cinema (mode == 4 ONLY!)

private func gnSportCinema(canvas: DashCanvas, _ el: Double, _ vh: Double) {
    let cA = rgba(255.0, 45.0, 149.0)
    let cB = rgba(95.0, 246.0, 255.0)
    let barH = vh / 7.0
    canvas.setFontDesign(design: DashFontDesign.mecha)
    if el < 0.26 {
        let p1 = smoothstep(dClamp(el / 0.26, 0.0, 1.0))
        let w = 1024.0 * p1
        var i = 0
        while i < 7 {
            let yy = toDouble(i) * barH
            if i % 2 == 0 {
                canvas.fillRect(rect: DashRect(x: 0.0, y: yy, width: w, height: barH + 0.6), color: cA)
            } else {
                canvas.fillRect(rect: DashRect(x: 1024.0 - w, y: yy, width: w, height: barH + 0.6), color: cB)
            }
            i = i + 1
        }
    } else if el < 0.86 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: vh), color: rgba(12.0, 3.0, 26.0))
        let extraY = vh - 480.0
        let cHz = 322.0 + extraY * 0.62
        let groundH = vh - cHz
        let midY = extraY * 0.45
        let pp = (el - 0.26) / 0.60
        let conv = smoothstep(dClamp(pp / 0.75, 0.0, 1.0))
        canvas.drawRadialGradient(cx: 190.0, cy: cHz, radius: 240.0, colors: [rgba(255.0, 170.0, 110.0, 0.42), rgba(255.0, 45.0, 149.0, 0.0)], locations: [0.0, 1.0])
        gnDrawSun(canvas, 190.0, cHz, 130.0, cHz, rgba(255.0, 236.0, 98.0), rgba(255.0, 136.0, 52.0), rgba(255.0, 32.0, 62.0), rgba(18.0, 4.0, 31.0))
        canvas.fillRect(rect: DashRect(x: 0.0, y: cHz, width: 1024.0, height: groundH), color: rgba(18.0, 4.0, 31.0))
        canvas.fillRect(rect: DashRect(x: 0.0, y: cHz - 1.5, width: 1024.0, height: 2.6), color: rgba(255.0, 45.0, 149.0, 0.90))
        var j = 0
        while j < 4 {
            let pj = toDouble(j + 1) / 4.0
            let yy = cHz + groundH * pj * pj
            canvas.fillRect(rect: DashRect(x: 0.0, y: yy, width: 1024.0, height: 1.0 + toDouble(j) * 0.5), color: rgba(255.0, 45.0, 149.0, 0.26 + 0.10 * toDouble(j)))
            j = j + 1
        }
        var k = 0
        while k <= 10 {
            let xb = 512.0 + (toDouble(k) - 5.0) * 150.0
            canvas.drawLine(x1: 512.0, y1: cHz, x2: xb, y2: vh, color: rgba(255.0, 45.0, 149.0, 0.50), width: 1.4, cap: DashLineCap.butt)
            k = k + 1
        }
        let amp = dLerp(30.0, 0.0, conv)
        let jit = dSin(el * 58.0) * amp * 0.22
        let sc = dLerp(1.05, 1.0, smoothstep(dClamp(pp / 0.45, 0.0, 1.0)))
        let ghostA = 0.75 * (1.0 - conv * 0.9)
        canvas.save()
        canvas.translate(dx: 612.0, dy: 240.0 + midY)
        canvas.scale(sx: sc, sy: sc)
        canvas.translate(dx: -612.0, dy: -(240.0 + midY))
        if ghostA > 0.02 {
            canvas.drawText(text: "ZEEHO", x: 612.0 + amp + jit, y: 136.0 + midY, size: 106.0, weight: DashFontWeight.heavy, color: rgba(95.0, 246.0, 255.0, ghostA), align: DashTextAlign.center, skew: 0.16)
            canvas.drawText(text: "SPORT", x: 612.0 - amp + jit, y: 244.0 + midY, size: 148.0, weight: DashFontWeight.heavy, color: rgba(255.0, 45.0, 149.0, ghostA), align: DashTextAlign.center, skew: 0.16)
        }
        canvas.drawGradientText(
            text: "ZEEHO", x: 612.0, y: 136.0 + midY, size: 106.0,
            colors: [rgba(255.0, 255.0, 255.0), rgba(184.0, 246.0, 255.0), rgba(95.0, 246.0, 255.0)],
            glowColor: rgba(95.0, 246.0, 255.0, 0.75), skew: 0.16, align: DashTextAlign.center, kern: -2.0, horizontal: false
        )
        canvas.drawGradientText(
            text: "SPORT", x: 612.0, y: 244.0 + midY, size: 148.0,
            colors: [rgba(255.0, 228.0, 92.0), rgba(255.0, 154.0, 60.0), rgba(255.0, 45.0, 149.0), rgba(255.0, 24.0, 72.0)],
            glowColor: rgba(255.0, 45.0, 149.0, 0.85), skew: 0.16, align: DashTextAlign.center, kern: -2.0, horizontal: false
        )
        canvas.restore()
        canvas.drawText(text: "GEAR S · ZEEHO SPORT", x: 612.0, y: vh - 38.0, size: 15.0, weight: DashFontWeight.bold, color: rgba(95.0, 246.0, 255.0, 0.95), align: DashTextAlign.center, glowColor: rgba(95.0, 246.0, 255.0, 0.45), kern: 6.0)
        canvas.drawText(text: "GEMINI NEON · OVERDRIVE", x: 512.0, y: 36.0, size: 12.5, weight: DashFontWeight.bold, color: rgba(255.0, 107.0, 214.0, 0.92), align: DashTextAlign.center, kern: 7.0)
    } else {
        let p3 = smoothstep(dClamp((el - 0.86) / 0.34, 0.0, 1.0))
        let w = 1024.0 * (1.0 - p3)
        var i = 0
        while i < 7 {
            let yy = toDouble(i) * barH
            if i % 2 == 0 {
                canvas.fillRect(rect: DashRect(x: 0.0, y: yy, width: w, height: barH + 0.6), color: cA)
            } else {
                canvas.fillRect(rect: DashRect(x: 1024.0 - w, y: yy, width: w, height: barH + 0.6), color: cB)
            }
            i = i + 1
        }
    }
}

// MARK: - Main Theme Entry

public func drawOutrunTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "outrun", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let is600 = (work.height / dMax(1.0, work.width)) > 0.52
    let vh = is600 ? 600.0 : 480.0
    let extraY = vh - 480.0
    let hz = is600 ? 310.0 : gnHorizon
    let sx = work.width / 1024.0
    let sy = work.height / vh

    let mode = gnModeFromGear(ctx.effectiveGear)
    let isSport = mode == 4
    let accent = gnGearAccent(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawWatts = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let activeWatts = hasPower ? rawWatts : 0.0
    let smoothWatts = hasPower ? ctx.fx.powerDialWattsSmooth + (activeWatts - ctx.fx.powerDialWattsSmooth) * 0.4 : 0.0
    let kw = smoothWatts / 1000.0
    let isRegen = hasPower && kw < -0.05

    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let lean = dClamp(s.leanAngleDeg, -32.0, 32.0)
    let refTop = dMin(dMax(25.0, s.maxScaleKmh), 72.0)
    let spdFrac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / refTop, 0.0, 1.0) : 0.0
    let effSpd = (mode >= 1 && mode <= 4) ? s.speedKmh : 0.0
    let spdMid = gnSpeedMidColor(effSpd)
    let spdBot = gnSpeedBotColor(effSpd)

    let hr = gnClockHours(snapshotClockText(s))
    let seasonShift = ctx.fx.seasonSunShiftHours
    let skyMode = gnSkyMode(hr, seasonShift)
    let skyLabel = gnSkyLabel(skyMode)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(4.0, 2.0, 14.0))
    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()
    canvas.translate(dx: work.minX, dy: work.minY)
    canvas.scale(sx: sx, sy: sy)

    // 1. 24h Diurnal Celestial Sky + Mountains + Anti-Dazzle Speed-Linked Neon Grid (native 480 & 600!)
    gnDrawScene(canvas, hr, seasonShift, skyMode, t, ctx.fx.neonGridPhase, spdFrac, nm, lean, accent, vh, hz)

    // 2. Top-Right Synced Neon Tribute Header ("Wayne feat. Gemini Neon")
    gnDrawTopRightTribute(canvas, gnLockGlyph(mode) != "" ? accent : spdMid, spdFrac)

    // 3. Left Zone: Open-Sky Gear Hero <-> Spacious Translucent Commuter Music Stage
    let aRide = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aRide > 0.02 {
        canvas.save()
        canvas.translate(dx: 0.0, dy: extraY * 0.22)
        gnDrawRidingLeft(canvas, mode, accent, aRide)
        canvas.restore()
    }
    let aMus = smoothstep(dClamp((musicMix - 0.20) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        canvas.save()
        canvas.translate(dx: 0.0, dy: extraY * 0.34)
        gnDrawMusicStage(canvas, ctx, s, accent, t, aMus)
        canvas.restore()
    }

    // 4. Right Hero Speed Numeral (0–72 km/h Neon Spectrum)
    gnDrawSpeedHero(canvas, s, mode, accent, spdMid, spdBot, spdFrac, musicMix, t, nm, extraY)

    // 5. Bottom Full-Width Translucent Telemetry Dock (flush to bottom on both 480 & 600!)
    canvas.save()
    canvas.translate(dx: 0.0, dy: extraY)
    gnDrawBottomDock(canvas, ctx, s, mode, accent, kw, isRegen, skyLabel)
    canvas.restore()

    // 6. Preserved 1.20s SPORT Neon-Blinds Entry Cinema (native full-height on both 480 & 600!)
    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        gnSportCinema(canvas, ctx.fx.gearShiftElapsedSec, vh)
    }
    canvas.restore()
}

// MARK: - Preserved Sunset-Flare & Neon Speed-Line Nitro (Zero Side Pillars, Native 480 & 600)

public func drawOutrunNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let is600 = (wH / dMax(1.0, wW)) > 0.52
    let vh = is600 ? 600.0 : 480.0
    let hz = is600 ? 310.0 : gnHorizon
    let sx = wW / 1024.0
    let sy = wH / vh
    let mode = gnModeFromGear(ctx.s.vehicleGear)
    let acc = gnGearAccent(mode)
    let nt = ctx.fx.effectTime

    canvas.save()
    canvas.clipOutKeepouts()
    canvas.translate(dx: sp.leftInset, dy: sp.topInset)
    canvas.scale(sx: sx, sy: sy)

    if nt >= 0.0 && nt < 0.14 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: vh), color: rgba(255.0, 240.0, 255.0, (1.0 - nt / 0.14) * 0.28))
    }
    canvas.drawRadialGradient(
        cx: 480.0, cy: hz, radius: 260.0,
        colors: [rgba(255.0, 214.0, 120.0, 0.40 * nm), rgba(255.0, 110.0, 120.0, 0.18 * nm), rgba(255.0, 45.0, 149.0, 0.0)],
        locations: [0.0, 0.6, 1.0]
    )
    canvas.fillRect(rect: DashRect(x: 0.0, y: hz - 10.0, width: 1024.0, height: 20.0), color: rgba(95.0, 246.0, 255.0, 0.22 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: hz - 3.0, width: 1024.0, height: 5.0), color: rgba(255.0, 45.0, 149.0, 0.85 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: hz - 1.2, width: 1024.0, height: 2.2), color: rgba(255.0, 255.0, 255.0, 0.85 * nm))

    var i = 0
    while i < 18 {
        let top = i % 2 == 0
        let yA = top ? 26.0 : (hz + 24.0)
        let yB = top ? (hz - 26.0) : (vh - 28.0)
        let ph = gnFrac(nt * (1.7 + gnHash(i + 5) * 1.3) + gnHash(i + 21))
        let len = 90.0 + 240.0 * gnHash(i + 33)
        let x = 1040.0 - ph * (1024.0 + len)
        let y = yA + (yB - yA) * gnHash(i + 41)
        let a = nm * 0.70 * dSin(gnPi * ph)
        if a > 0.01 {
            let m3 = i % 3
            let col = m3 == 0 ? rgba(245.0, 240.0, 255.0, a) : (m3 == 1 ? rgba(95.0, 246.0, 255.0, a) : rgba(255.0, 45.0, 149.0, a))
            canvas.fillRect(rect: DashRect(x: x, y: y, width: len, height: i % 4 == 0 ? 3.2 : 1.8), color: col)
        }
        i = i + 1
    }

    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: 3.0), color: rgba(95.0, 246.0, 255.0, 0.82 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: vh - 3.0, width: 1024.0, height: 3.0), color: rgba(255.0, 45.0, 149.0, 0.82 * nm))
    let bl = 26.0 + 8.0 * nm
    let cy = rgba(95.0, 246.0, 255.0, 0.85 * nm)
    let pk = rgba(255.0, 45.0, 149.0, 0.85 * nm)
    canvas.fillRect(rect: DashRect(x: 14.0, y: 14.0, width: bl, height: 2.4), color: cy)
    canvas.fillRect(rect: DashRect(x: 14.0, y: 14.0, width: 2.4, height: bl), color: cy)
    canvas.fillRect(rect: DashRect(x: 1010.0 - bl, y: 14.0, width: bl, height: 2.4), color: cy)
    canvas.fillRect(rect: DashRect(x: 1007.6, y: 14.0, width: 2.4, height: bl), color: cy)
    canvas.fillRect(rect: DashRect(x: 14.0, y: vh - 16.4, width: bl, height: 2.4), color: pk)
    canvas.fillRect(rect: DashRect(x: 14.0, y: vh - 14.0 - bl, width: 2.4, height: bl), color: pk)
    canvas.fillRect(rect: DashRect(x: 1010.0 - bl, y: vh - 16.4, width: bl, height: 2.4), color: pk)
    canvas.fillRect(rect: DashRect(x: 1007.6, y: vh - 14.0 - bl, width: 2.4, height: bl), color: pk)

    var k = 0
    while k < 3 {
        let w2 = 260.0 * nm * (0.55 + 0.45 * dSin(nt * 9.0 + toDouble(k) * 1.9))
        canvas.fillRect(rect: DashRect(x: 760.0 - w2, y: vh - 32.0 + toDouble(k) * 6.0, width: w2, height: 2.0), color: withAlpha(acc, 0.55 * nm))
        k = k + 1
    }
    canvas.restore()
}
