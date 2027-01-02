// Copyright (c) 2026-2027 Waynedotapk & ZEE5Dash Contributors (GPL-3.0-only)
// Solar Eclipse v1.1.0 — Astra × Wayne feat. Gemini Neon (Native Dual-Res 1024x480 & 1024x600)
// Single .nd package with native 1024x480 & 1024x600 photographic WebP eclipse plates (zero oval stretch!)
// Dynamic 0..maxScaleKmh inner-ring right dial (enlarged on 600p) + widened translucent left lyric card
// Live weather (0..5) + 24h diurnal glaze + regen emerald aurora + SPORT-only corona entry cinema

import Foundation

// @ninebot-theme
// id: solar_eclipse
// name: Solar Eclipse
// shortTag: ECLIPSE
// subtitle: Astra × Wayne feat. Gemini Neon · 原生 480/600 双分辨率 · 7 档变色日蚀与光轨公路 · 动态内圈满刻度 · 回收极光
// author: Astra & Waynedotapk
// appearance: dark
// brands: all
// screens: all
// tags: scifi, eclipse, dial, weather, gear, music, dualres
// entry: drawSolarEclipseTheme
// nitroEntry: drawSolarEclipseNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: true
// usesGear: true
// customWallpaper: false

private let sePi: Double = 3.141592653589793

private func seModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func seGearAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(158.0, 178.0, 204.0) }
    if mode == 0 { return rgba(91.0, 198.0, 255.0) }
    if mode == 5 { return rgba(125.0, 211.0, 252.0) }
    if mode == -1 { return rgba(255.0, 184.0, 56.0) }
    if mode == 1 { return rgba(163.0, 230.0, 53.0) }
    if mode == 2 { return rgba(52.0, 245.0, 184.0) }
    if mode == 4 { return rgba(255.0, 101.0, 42.0) }
    return rgba(45.0, 226.0, 255.0)
}

private func seGearRoadColor(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(130.0, 158.0, 194.0) }
    if mode == 0 { return rgba(64.0, 178.0, 255.0) }
    if mode == 5 { return rgba(86.0, 194.0, 255.0) }
    if mode == -1 { return rgba(255.0, 162.0, 42.0) }
    if mode == 1 { return rgba(132.0, 224.0, 48.0) }
    if mode == 2 { return rgba(36.0, 232.0, 172.0) }
    if mode == 4 { return rgba(255.0, 86.0, 36.0) }
    return rgba(32.0, 196.0, 255.0)
}

private func seGearLabel(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUT" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "SPORT" }
    return "STREET"
}

private func seReadyLabel(_ mode: Int) -> String {
    if mode == -2 { return "PARKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    return "READY"
}

private func seDigit(_ ch: String) -> Int {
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

private func seClockHours(_ clockStr: String) -> Double {
    if strLen(clockStr) < 5 { return 6.5 }
    let h = seDigit(strCharAt(clockStr, 0)) * 10 + seDigit(strCharAt(clockStr, 1))
    let m = seDigit(strCharAt(clockStr, 3)) * 10 + seDigit(strCharAt(clockStr, 4))
    return dClamp(toDouble(h) + toDouble(m) / 60.0, 0.0, 23.99)
}

private func seFrac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

private func seFmtMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let mins = sec / 60
    let rem = sec - mins * 60
    return "\(fmtInt2(mins)):\(fmtInt2(rem))"
}

public func drawSolarEclipseTheme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, s: TelemetrySnapshot) {
    let ctx = beginReactiveThemeFrame(themeKey: "solar_eclipse", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let w = canvas.screen.width
    let h = canvas.screen.height
    let is600 = (h / dMax(1.0, w)) > 0.52
    let vh = is600 ? 600.0 : 480.0
    let dockH = is600 ? 104.0 : 94.0
    let dockY = vh - dockH

    canvas.save()
    canvas.clipOutKeepouts()
    canvas.scale(sx: w / 1024.0, sy: h / vh)

    let mode = seModeFromGear(ctx.effectiveGear)
    let gearAccent = seGearAccent(mode)
    let gearRoad = seGearRoadColor(mode)
    let mint = rgba(52.0, 245.0, 184.0)
    let spd = dMax(0.0, s.speedKmh)
    let maxScale = dMax(40.0, s.maxScaleKmh)
    let spdFrac = dClamp(spd / maxScale, 0.0, 1.0)
    let pwrW = s.vehiclePowerWatts ?? 0.0
    let isRegen = pwrW < -40.0
    let regenFrac = isRegen ? dClamp(dAbs(pwrW) / 2800.0, 0.0, 1.0) : 0.0
    let sceneCol = isRegen ? mint : gearAccent
    let roadCol = isRegen ? mint : gearRoad
    let t = ctx.now
    let gridP = ctx.fx.neonGridPhase
    let clockStr = snapshotClockText(s)
    let hr = seClockHours(clockStr)
    let wk = s.weather.weatherKind

    // 1. NATIVE DUAL-RES PHOTOGRAPHIC 7-GEAR BACKDROP DISPATCH (zero oval distortion!)
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: vh), color: rgba(4.0, 8.0, 18.0))
    var bgBase = "bg_cyan"
    if isRegen || mode == 2 {
        bgBase = "bg_mint"
    } else if mode == 4 {
        bgBase = "bg"
    } else if mode == 1 {
        bgBase = "bg_lime"
    } else if mode == -1 {
        bgBase = "bg_amber"
    } else if mode == -2 {
        bgBase = "bg_neutral"
    }
    let bgName = is600 ? "\(bgBase)_600" : bgBase
    canvas.drawImage(name: bgName, cx: 512.0, cy: vh * 0.5, width: 1024.0, height: vh, anchorX: 0.5, anchorY: 0.5, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: 1.0, additive: false)

    // 2. 24H DIURNAL + WEATHER ATMOSPHERIC GLAZE
    if hr >= 9.5 && hr < 15.5 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: dockY), color: rgba(255.0, 224.0, 184.0, 0.06))
    } else if hr >= 15.5 && hr < 19.8 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: dockY), color: rgba(255.0, 100.0, 54.0, 0.07))
    } else if hr >= 20.5 || hr < 5.0 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: dockY), color: rgba(10.0, 32.0, 92.0, 0.16))
    }
    if wk == 4 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: dockY), color: rgba(12.0, 26.0, 52.0, 0.24))
    } else if wk == 5 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: dockY), color: rgba(14.0, 18.0, 46.0, 0.34))
    }

    // 3. REGEN EMERALD AURORA RIBBONS
    if regenFrac > 0.04 {
        var ai = 0
        while ai < 34 {
            let ax = 120.0 + toDouble(ai) * 22.0
            let waveY = 26.0 * dSin(toDouble(ai) * 0.28 + t * 0.65) + 10.0 * dSin(toDouble(ai) * 0.72 - t * 0.42)
            let alpha = regenFrac * (0.14 + 0.10 * dSin(toDouble(ai) * 0.55 + t * 1.15))
            let aurH = is600 ? 245.0 : 192.0
            canvas.fillLinearGradient(
                rect: DashRect(x: ax, y: 22.0 + waveY, width: 13.0, height: aurH),
                x1: ax, y1: 22.0 + waveY, x2: ax, y2: 22.0 + aurH + waveY,
                colors: [rgba(41.0, 255.0, 186.0, 0.0), rgba(41.0, 255.0, 186.0, dClamp(alpha, 0.0, 0.34)), rgba(41.0, 255.0, 186.0, 0.0)]
            )
            ai = ai + 1
        }
    }

    // 4. SPEED-LINKED PERSPECTIVE ROAD LIGHT STREAKS
    let horizonY = is600 ? 342.0 : 274.0
    let roadSpan = dockY - horizonY + 14.0
    if spd > 1.0 {
        var si = 0
        while si < 24 {
            let u = seFrac(gridP + toDouble(si) * 0.1234)
            let z = u * u * roadSpan
            let side = (si % 2 == 0) ? 1.0 : -1.0
            let spread = side * (0.72 + toDouble(si % 8) * 0.32)
            let x1 = 498.0 + z * spread
            let y1 = horizonY + z
            let x2 = 498.0 + z * spread * 1.24
            let y2 = horizonY + z * 1.24
            let a = 0.52 * dSin((z / roadSpan) * sePi) * dClamp(spd / 25.0, 0.25, 1.0)
            canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: withAlpha(roadCol, a), width: 0.75 + z * 0.011, cap: DashLineCap.round)
            si = si + 1
        }
    }

    // 5. LIVE WEATHER OVERLAY
    if wk == 2 || wk == 3 {
        var ci = 0
        while ci < 9 {
            let cx = seFrac(toDouble(ci) * 0.173 + t * 0.011) * 1440.0 - 208.0
            let cy = (wk == 2) ? ((is600 ? 96.0 : 78.0) + 52.0 * dSin(toDouble(ci) * 2.1)) : ((is600 ? 275.0 : 226.0) + 48.0 * dSin(toDouble(ci) * 2.1))
            canvas.drawRadialGlow(cx: cx, cy: cy, radius: 195.0, innerColor: rgba(176.0, 208.0, 236.0, wk == 2 ? 0.19 : 0.26), outerColor: rgba(176.0, 208.0, 236.0, 0.0))
            ci = ci + 1
        }
    } else if wk == 4 || wk == 5 {
        var ri = 0
        while ri < 80 {
            let rx = seFrac(toDouble(ri) * 0.3278 - t * 0.24) * 1060.0 - 18.0
            let ry = seFrac(toDouble(ri) * 0.1744 + t * (0.85 + toDouble(ri % 5) * 0.06)) * (dockY + 14.0) - 16.0
            canvas.drawLine(x1: rx, y1: ry, x2: rx - 7.0, y2: ry + 15.0, color: rgba(194.0, 224.0, 255.0, 0.44), width: 0.95, cap: DashLineCap.round)
            ri = ri + 1
        }
        if wk == 5 {
            let pulse = dMax(0.0, dCos(t * 1.45))
            let flash = pulse * pulse * pulse * pulse * pulse * pulse * pulse * pulse
            if flash > 0.05 {
                canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: dockY), color: rgba(175.0, 205.0, 255.0, 0.24 * flash))
            }
        }
    }

    // 6. CINEMATIC SIDE & HEADER CONTRAST VIGNETTES
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: 415.0, height: dockY),
        x1: 0.0, y1: 0.0, x2: 415.0, y2: 0.0,
        colors: [rgba(2.0, 7.0, 16.0, 0.82), rgba(2.0, 6.0, 16.0, 0.38), rgba(2.0, 6.0, 16.0, 0.0)]
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: 565.0, y: 0.0, width: 459.0, height: dockY),
        x1: 565.0, y1: 0.0, x2: 1024.0, y2: 0.0,
        colors: [rgba(2.0, 7.0, 19.0, 0.0), rgba(2.0, 7.0, 19.0, 0.54), rgba(2.0, 7.0, 17.0, 0.88)]
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: 78.0),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: 78.0,
        colors: [rgba(0.0, 5.0, 14.0, 0.72), rgba(0.0, 5.0, 14.0, 0.0)]
    )

    // 7. TOP STATUS HEADER
    let hdrY = is600 ? 34.0 : 30.0
    canvas.drawText(text: "ZEEHO", x: 34.0, y: hdrY, size: 22.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.left, skew: 0.20, kern: 2.0)
    canvas.fillRect(rect: DashRect(x: 132.0, y: hdrY - 9.0, width: 1.0, height: 18.0), color: rgba(146.0, 173.0, 195.0, 0.42))
    canvas.drawText(text: clockStr, x: 148.0, y: hdrY + 1.0, size: 21.0, weight: DashFontWeight.bold, color: rgba(242.0, 247.0, 255.0, 0.96), align: DashTextAlign.left, monoDigits: true)

    var wLabel = ""
    if s.weather.hasData {
        if let tc = s.weather.temperatureC {
            wLabel = strLen(s.weather.conditionText) > 0 ? "\(roundInt(tc))°C  \(s.weather.conditionText)" : "\(roundInt(tc))°C"
        } else if strLen(s.weather.conditionText) > 0 {
            wLabel = s.weather.conditionText
        }
    }
    if strLen(wLabel) > 0 {
        canvas.fillCircle(cx: 224.0, cy: hdrY, radius: 5.5, color: wk <= 1 ? rgba(255.0, 165.0, 89.0) : rgba(158.0, 212.0, 255.0))
        canvas.drawText(text: wLabel, x: 238.0, y: hdrY + 1.0, size: 16.5, weight: DashFontWeight.semibold, color: rgba(236.0, 244.0, 255.0, 0.92), align: DashTextAlign.left)
    }

    canvas.drawText(text: "Wayne feat. Gemini Neon", x: 934.0, y: hdrY + 1.0, size: 13.5, weight: DashFontWeight.semibold, color: withAlpha(sceneCol, 0.88), align: DashTextAlign.right)
    canvas.fillCircle(cx: 954.0, cy: hdrY, radius: 3.6, color: s.bleConnected ? mint : rgba(120.0, 136.0, 158.0, 0.50))
    canvas.fillCircle(cx: 970.0, cy: hdrY, radius: 3.6, color: s.dashboardConnected ? rgba(91.0, 198.0, 255.0) : rgba(120.0, 136.0, 158.0, 0.50))
    canvas.fillCircle(cx: 986.0, cy: hdrY, radius: 3.6, color: s.hasGPSFix ? rgba(255.0, 184.0, 92.0) : rgba(120.0, 136.0, 158.0, 0.50))

    // 8. LEFT STAGE: WIDENED TRANSLUCENT GLASS LYRIC CARD OR CLEAN TELEMETRY STRIP
    let musicActive = (s.media.isPlaying && strLen(s.media.title) > 0) || (ctx.fx.mediaMix > 0.12 && strLen(s.media.title) > 0)
    if musicActive {
        let cardY = is600 ? 132.0 : 102.0
        let cardH = is600 ? 252.0 : 214.0
        let cardP = DashPath()
        cardP.addRoundedRect(DashRect(x: 30.0, y: cardY, width: 384.0, height: cardH), 20.0)
        canvas.fillPath(path: cardP, color: rgba(7.0, 14.0, 26.0, 0.36))
        canvas.fillLinearGradient(
            rect: DashRect(x: 32.0, y: cardY + 1.0, width: 380.0, height: 86.0),
            x1: 30.0, y1: cardY, x2: 30.0, y2: cardY + 86.0,
            colors: [rgba(255.0, 255.0, 255.0, 0.11), rgba(255.0, 255.0, 255.0, 0.0)]
        )
        canvas.strokePath(path: cardP, color: withAlpha(sceneCol, 0.26), lineWidth: 1.15, cap: DashLineCap.butt, join: DashLineJoin.round)

        let coverX = 48.0
        let coverY = cardY + 18.0
        if s.media.hasAlbumArt {
            canvas.drawImage(name: "__media_album_art", cx: coverX + 34.0, cy: coverY + 34.0, width: 68.0, height: 68.0, anchorX: 0.5, anchorY: 0.5, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: 0.96, additive: false)
        } else {
            let cp = DashPath()
            cp.addRoundedRect(DashRect(x: coverX, y: coverY, width: 68.0, height: 68.0), 11.0)
            canvas.fillPath(path: cp, color: rgba(34.0, 26.0, 56.0, 0.92))
            canvas.drawRadialGlow(cx: coverX + 34.0, cy: coverY + 30.0, radius: 24.0, innerColor: withAlpha(sceneCol, 0.82), outerColor: withAlpha(sceneCol, 0.0))
            canvas.drawText(text: "♫", x: coverX + 34.0, y: coverY + 35.0, size: 25.0, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.94), align: DashTextAlign.center)
        }

        let topSongTitle = strLen(s.media.album) > 0 ? s.media.album : "Now Playing"
        canvas.drawText(text: topSongTitle, x: 132.0, y: coverY + 20.0, size: 19.5, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.left)
        let subArtist = strLen(s.media.artist) > 0 ? s.media.artist : "Wayne feat. Gemini Neon"
        canvas.drawText(text: subArtist, x: 132.0, y: coverY + 46.0, size: 13.5, weight: DashFontWeight.medium, color: rgba(196.0, 214.0, 234.0, 0.84), align: DashTextAlign.left)

        var bi = 0
        while bi < 5 {
            let bh = 5.0 + 14.0 * (0.5 + 0.5 * dSin(t * 5.2 + toDouble(bi) * 1.15))
            let bp = DashPath()
            bp.addRoundedRect(DashRect(x: 362.0 + toDouble(bi) * 6.5, y: coverY + 28.0 - bh * 0.5, width: 3.2, height: bh), 1.6)
            canvas.fillPath(path: bp, color: withAlpha(sceneCol, 0.96))
            bi = bi + 1
        }

        let lyricLine = s.media.title
        let lyricSize = strLen(lyricLine) > 13 ? (is600 ? 22.5 : 21.0) : (is600 ? 27.0 : 25.0)
        canvas.drawText(text: lyricLine, x: 48.0, y: cardY + (is600 ? 146.0 : 124.0), size: lyricSize, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.98), align: DashTextAlign.left, glowColor: rgba(0.0, 0.0, 0.0, 0.78))

        let barY = cardY + cardH - 48.0
        let barBg = DashPath()
        barBg.addRoundedRect(DashRect(x: 48.0, y: barY, width: 348.0, height: 4.0), 2.0)
        canvas.fillPath(path: barBg, color: rgba(130.0, 152.0, 180.0, 0.34))
        let prog = dClamp(s.media.progress, 0.0, 1.0)
        let fillW = dMax(8.0, 348.0 * prog)
        canvas.fillLinearGradient(
            rect: DashRect(x: 48.0, y: barY, width: fillW, height: 4.0),
            x1: 48.0, y1: barY, x2: 48.0 + fillW, y2: barY,
            colors: [withAlpha(sceneCol, 0.65), sceneCol]
        )
        canvas.fillCircle(cx: 48.0 + fillW, cy: barY + 2.0, radius: 4.0, color: rgba(255.0, 255.0, 255.0, 0.96))

        if s.media.durationSec > 1.0 {
            canvas.drawText(text: seFmtMMSS(s.media.durationSec * prog), x: 48.0, y: barY + 24.0, size: 13.0, weight: DashFontWeight.semibold, color: rgba(232.0, 240.0, 252.0, 0.88), align: DashTextAlign.left, monoDigits: true)
            canvas.drawText(text: seFmtMMSS(s.media.durationSec), x: 396.0, y: barY + 24.0, size: 13.0, weight: DashFontWeight.semibold, color: rgba(165.0, 184.0, 209.0, 0.78), align: DashTextAlign.right, monoDigits: true)
        }
    } else {
        let baseY = is600 ? 202.0 : 152.0
        canvas.drawText(text: isRegen ? "ENERGY RECOVERY" : "ECLIPSE TELEMETRY", x: 38.0, y: baseY, size: 13.0, weight: DashFontWeight.bold, color: withAlpha(sceneCol, 0.92), align: DashTextAlign.left, kern: 1.8)
        let peakStr = "\(fmt1(dMax(0.0, s.peakPowerWatts) / 1000.0)) kW"
        let heroLeft = isRegen ? "REGEN  -\(fmt1(dAbs(pwrW) / 1000.0)) kW" : "PEAK  \(peakStr)"
        canvas.drawText(text: heroLeft, x: 38.0, y: baseY + 36.0, size: is600 ? 26.0 : 24.0, weight: DashFontWeight.bold, color: isRegen ? mint : rgba(242.0, 247.0, 255.0, 0.95), align: DashTextAlign.left, monoDigits: true)
        canvas.drawText(text: "MAX \(roundInt(s.maxSpeedKmh)) km/h  ·  AVG \(roundInt(s.avgSpeedKmh)) km/h", x: 38.0, y: baseY + 70.0, size: 14.5, weight: DashFontWeight.medium, color: rgba(188.0, 206.0, 228.0, 0.82), align: DashTextAlign.left, monoDigits: true)

        let pbBg = DashPath()
        pbBg.addRoundedRect(DashRect(x: 38.0, y: baseY + 92.0, width: 248.0, height: 5.5), 2.8)
        canvas.fillPath(path: pbBg, color: rgba(110.0, 132.0, 160.0, 0.34))
        let pf = isRegen ? regenFrac : dClamp(pwrW / 6000.0, 0.0, 1.0)
        if pf > 0.01 {
            let pbFg = DashPath()
            pbFg.addRoundedRect(DashRect(x: 38.0, y: baseY + 92.0, width: dMax(8.0, 248.0 * pf), height: 5.5), 2.8)
            canvas.fillPath(path: pbFg, color: sceneCol)
        }
    }

    // 9. RIGHT-ANCHORED DYNAMIC ENERGY DIAL — ENLARGED 100% ROUND ON 1024x600!
    let dcx = is600 ? 806.0 : 816.0
    let dcy = is600 ? 262.0 : 210.0
    let startDeg = 138.0
    let sweepDeg = 264.0
    let dialR = is600 ? 168.0 : 144.0
    let dialScale = dialR / 144.0

    canvas.drawRadialGradient(
        cx: dcx, cy: dcy, radius: 156.0 * dialScale,
        colors: [rgba(3.0, 8.0, 17.0, 0.90), rgba(4.0, 11.0, 22.0, 0.72), rgba(8.0, 16.0, 31.0, 0.0)],
        locations: [0.0, 0.78, 1.0]
    )
    canvas.drawArc(cx: dcx, cy: dcy, radius: dialR, startDeg: startDeg, endDeg: startDeg + sweepDeg, color: rgba(30.0, 45.0, 65.0, 0.88), lineWidth: 8.5 * dialScale, cap: DashLineCap.butt)
    canvas.drawArc(cx: dcx, cy: dcy, radius: dialR - 7.0 * dialScale, startDeg: startDeg, endDeg: startDeg + sweepDeg, color: rgba(114.0, 130.0, 152.0, 0.48), lineWidth: 0.9, cap: DashLineCap.butt)
    canvas.drawArc(cx: dcx, cy: dcy, radius: dialR + 8.0 * dialScale, startDeg: startDeg, endDeg: startDeg + sweepDeg, color: rgba(135.0, 157.0, 188.0, 0.38), lineWidth: 0.7, cap: DashLineCap.butt)

    let majorSteps = (maxScale <= 65.0) ? 6 : ((maxScale <= 85.0) ? 8 : ((maxScale <= 105.0) ? 5 : 6))
    let totalTicks = majorSteps * 10
    var ti = 0
    while ti <= totalTicks {
        let f = toDouble(ti) / toDouble(totalTicks)
        let deg = startDeg + f * sweepDeg
        let rad = deg * sePi / 180.0
        let major = (ti % 5 == 0)
        let labelTick = (ti % 10 == 0)
        let rIn = (major ? 124.0 : 130.0) * dialScale
        let rOut = 135.0 * dialScale
        let lit = f <= spdFrac
        let tCol = lit ? withAlpha(sceneCol, 0.96) : (major ? rgba(202.0, 214.0, 230.0, 0.84) : rgba(128.0, 145.0, 168.0, 0.56))
        canvas.drawLine(x1: dcx + rIn * dCos(rad), y1: dcy + rIn * dSin(rad), x2: dcx + rOut * dCos(rad), y2: dcy + rOut * dSin(rad), color: tCol, width: major ? 1.9 : 0.9, cap: DashLineCap.butt)
        if labelTick {
            let lblVal = roundInt(f * maxScale)
            let lx = dcx + 107.0 * dialScale * dCos(rad)
            let ly = dcy + 107.0 * dialScale * dSin(rad)
            canvas.drawText(text: "\(lblVal)", x: lx, y: ly, size: is600 ? 14.0 : 12.5, weight: DashFontWeight.bold, color: lit ? withAlpha(sceneCol, 0.98) : rgba(165.0, 182.0, 202.0, 0.82), align: DashTextAlign.center, monoDigits: true)
        }
        ti = ti + 1
    }

    if spdFrac > 0.005 {
        let activeEnd = startDeg + spdFrac * sweepDeg
        canvas.drawArc(cx: dcx, cy: dcy, radius: dialR, startDeg: startDeg, endDeg: activeEnd, color: withAlpha(sceneCol, 0.24), lineWidth: 13.0 * dialScale, cap: DashLineCap.butt)
        canvas.drawArc(cx: dcx, cy: dcy, radius: dialR, startDeg: startDeg, endDeg: activeEnd, color: sceneCol, lineWidth: 8.0 * dialScale, cap: DashLineCap.butt)
        canvas.drawArc(cx: dcx, cy: dcy, radius: dialR + 3.2 * dialScale, startDeg: startDeg, endDeg: activeEnd, color: rgba(255.0, 244.0, 235.0, 0.84), lineWidth: 1.1, cap: DashLineCap.butt)

        let tipRad = activeEnd * sePi / 180.0
        canvas.drawLine(x1: dcx + 121.0 * dialScale * dCos(tipRad), y1: dcy + 121.0 * dialScale * dSin(tipRad), x2: dcx + 151.0 * dialScale * dCos(tipRad), y2: dcy + 151.0 * dialScale * dSin(tipRad), color: rgba(255.0, 255.0, 255.0, 0.98), width: 3.2, cap: DashLineCap.round)
        canvas.drawRadialGlow(cx: dcx + dialR * dCos(tipRad), cy: dcy + dialR * dSin(tipRad), radius: 14.0, innerColor: rgba(255.0, 255.0, 255.0, 0.92), outerColor: withAlpha(sceneCol, 0.0))
    }

    let readyText = isRegen ? "REGEN" : seReadyLabel(mode)
    let readyCol = isRegen ? mint : (mode == -1 ? rgba(255.0, 184.0, 56.0) : rgba(52.0, 245.0, 184.0, 0.95))
    canvas.drawText(text: readyText, x: dcx, y: dcy - 68.0 * dialScale, size: is600 ? 14.0 : 12.5, weight: DashFontWeight.bold, color: readyCol, align: DashTextAlign.center, skew: 0.14, kern: 2.0)

    let spdInt = roundInt(spd)
    let spdStr = "\(spdInt)"
    let spdSize = (spdInt >= 100 ? 88.0 : 104.0) * dialScale
    let spdCol = (spd >= 62.0 && !isRegen) ? rgba(255.0, 236.0, 227.0) : rgba(255.0, 255.0, 255.0, 0.98)
    canvas.drawText(text: spdStr, x: dcx, y: dcy + 2.0, size: spdSize, weight: DashFontWeight.heavy, color: spdCol, align: DashTextAlign.center, monoDigits: true, glowColor: withAlpha(sceneCol, spd >= 45.0 ? 0.56 : 0.30), skew: 0.15)
    canvas.drawText(text: "km/h", x: dcx, y: dcy + 62.0 * dialScale, size: is600 ? 18.0 : 16.0, weight: DashFontWeight.bold, color: rgba(194.0, 207.0, 224.0, 0.90), align: DashTextAlign.center, skew: 0.12, kern: 2.2)

    let gearText = seGearLabel(mode)
    canvas.drawText(text: "///   \(gearText)   ///", x: dcx, y: dcy + 134.0 * dialScale, size: is600 ? 19.5 : 17.5, weight: DashFontWeight.heavy, color: sceneCol, align: DashTextAlign.center, glowColor: withAlpha(sceneCol, 0.48), skew: 0.14, kern: 1.8)

    // 10. BOTTOM 5-CELL FROSTED GLASS DOCK (anchored flush to bottom edge on both 480 & 600!)
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: dockY, width: 1024.0, height: dockH),
        x1: 0.0, y1: dockY, x2: 0.0, y2: vh,
        colors: [rgba(9.0, 17.0, 29.0, 0.72), rgba(4.0, 8.0, 16.0, 0.94)]
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: dockY, width: 1024.0, height: 1.5),
        x1: 0.0, y1: dockY, x2: 1024.0, y2: dockY,
        colors: [rgba(130.0, 150.0, 180.0, 0.0), rgba(177.0, 196.0, 215.0, 0.38), sceneCol, rgba(177.0, 196.0, 215.0, 0.38), rgba(130.0, 150.0, 180.0, 0.0)]
    )

    let cellW = 1008.0 / 5.0
    var di = 1
    while di < 5 {
        let sxLine = 8.0 + toDouble(di) * cellW
        canvas.drawLine(x1: sxLine + 4.0, y1: dockY + 20.0, x2: sxLine - 4.0, y2: dockY + dockH - 20.0, color: rgba(134.0, 160.0, 196.0, 0.28), width: 1.0, cap: DashLineCap.butt)
        di = di + 1
    }

    let bat = ctx.battery
    let kwText = isRegen ? "-\(fmt1(dAbs(pwrW) / 1000.0)) kW" : "\(fmt1(dMax(0.0, pwrW) / 1000.0)) kW"
    let socText = bat.percentText
    var voltText = "-- V"
    if let vv = bat.voltageVolts { voltText = "\(fmt1(vv)) V" }
    var rangeText = "-- km"
    if let rk = s.vehicleRangeKm { rangeText = "\(roundInt(rk)) km" }
    let tripText = "\(fmt1(s.displayedTripDistanceKm)) km"

    let lblCol = rgba(182.0, 198.0, 219.0, 0.86)
    let c0 = 8.0 + cellW * 0.5
    let c1 = 8.0 + cellW * 1.5
    let c2 = 8.0 + cellW * 2.5
    let c3 = 8.0 + cellW * 3.5
    let c4 = 8.0 + cellW * 4.5
    let dLblY = dockY + (is600 ? 29.0 : 26.0)
    let dValY = dockY + (is600 ? 68.0 : 62.0)
    let dValSz = is600 ? 31.0 : 29.0

    canvas.drawText(text: isRegen ? "能量回收" : "功率", x: c0, y: dLblY, size: 14.5, weight: DashFontWeight.semibold, color: isRegen ? mint : lblCol, align: DashTextAlign.center)
    canvas.drawText(text: kwText, x: c0, y: dValY, size: dValSz, weight: DashFontWeight.bold, color: isRegen ? mint : rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.center, monoDigits: true)

    canvas.drawText(text: "电量", x: c1, y: dLblY, size: 14.5, weight: DashFontWeight.semibold, color: lblCol, align: DashTextAlign.center)
    canvas.drawText(text: socText, x: c1, y: dValY, size: dValSz, weight: DashFontWeight.bold, color: mint, align: DashTextAlign.center, monoDigits: true)

    canvas.drawText(text: "电压", x: c2, y: dLblY, size: 14.5, weight: DashFontWeight.semibold, color: lblCol, align: DashTextAlign.center)
    canvas.drawText(text: voltText, x: c2, y: dValY, size: dValSz, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.center, monoDigits: true)

    canvas.drawText(text: "剩余续航", x: c3, y: dLblY, size: 14.5, weight: DashFontWeight.semibold, color: lblCol, align: DashTextAlign.center)
    canvas.drawText(text: rangeText, x: c3, y: dValY, size: dValSz, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.center, monoDigits: true)

    canvas.drawText(text: "单次里程", x: c4, y: dLblY, size: 14.5, weight: DashFontWeight.semibold, color: lblCol, align: DashTextAlign.center)
    canvas.drawText(text: tripText, x: c4, y: dValY, size: dValSz, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.center, monoDigits: true)

    // 11. SPORT-ONLY CORONA IGNITION ENTRY CINEMA (1.15s)
    if mode == 4 && ctx.fx.gearShiftElapsedSec < 1.15 {
        let p = dClamp(ctx.fx.gearShiftElapsedSec / 1.15, 0.0, 1.0)
        let fade = (1.0 - p) * (1.0 - p)
        canvas.drawRadialGradient(
            cx: 498.0, cy: is600 ? 210.0 : 168.0, radius: 320.0 + p * 200.0,
            colors: [rgba(255.0, 101.0, 42.0, 0.0), rgba(255.0, 101.0, 42.0, 0.46 * fade), rgba(255.0, 101.0, 42.0, 0.0)],
            locations: [0.28, 0.42, 1.0]
        )
        canvas.drawText(text: "ECLIPSE SPORT", x: 512.0, y: vh * 0.45, size: is600 ? 62.0 : 54.0, weight: DashFontWeight.heavy, color: rgba(255.0, 244.0, 236.0, 0.92 * fade), align: DashTextAlign.center, glowColor: rgba(255.0, 101.0, 42.0, 0.85 * fade), skew: 0.14)
    }

    canvas.restore()
}

public func drawSolarEclipseNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }
    let w = canvas.screen.width
    let h = canvas.screen.height
    canvas.save()
    canvas.clipOutKeepouts()
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: w, height: h * 0.20),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: h * 0.20,
        colors: [rgba(255.0, 101.0, 42.0, 0.28 * mix), rgba(255.0, 101.0, 42.0, 0.0)]
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: h * 0.80, width: w, height: h * 0.20),
        x1: 0.0, y1: h, x2: 0.0, y2: h * 0.80,
        colors: [rgba(52.0, 245.0, 184.0, 0.22 * mix), rgba(52.0, 245.0, 184.0, 0.0)]
    )
    canvas.restore()
}
