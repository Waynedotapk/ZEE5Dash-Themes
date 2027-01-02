// Copyright (c) 2026 Waynedotapk & ZEE5Dash Contributors (GPL-3.0-only)
// Aero Weather v1.0.0 — Wayne feat. Gemini Neon · Live Atmospheric Sky + Offline 24h Celestial Fallback (1024x480)
// Strict layout law: Speed is ALWAYS anchored on the RIGHT; zero literal time-phase Chinese labels.

import Foundation

// @ninebot-theme
// id: aero_weather
// name: Aero Weather
// shortTag: AERO
// subtitle: Wayne feat. Gemini Neon · 实况天穹气象 + 离线 24h 兜底 · 回收极光 · 右置车速通透歌词
// author: Waynedotapk & Gemini Neon
// appearance: dark
// brands: all
// screens: all
// tags: weather, glass, celestial, gear, music
// entry: drawAeroWeatherTheme
// nitroEntry: drawAeroWeatherNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: true
// usesGear: true
// customWallpaper: false

private let awPi: Double = 3.141592653589793

private func awModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func awGearAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(96.0, 195.0, 255.0) }
    if mode == -1 { return rgba(255.0, 152.0, 62.0) }
    if mode == 1 { return rgba(163.0, 230.0, 53.0) }
    if mode == 2 { return rgba(52.0, 211.0, 153.0) }
    if mode == 4 { return rgba(255.0, 77.0, 109.0) }
    return rgba(56.0, 232.0, 255.0)
}

private func awGearLabel(_ mode: Int) -> String {
    if mode == -2 { return "P · PARK" }
    if mode == 0 { return "H · HOLD" }
    if mode == 5 { return "N · NEUT" }
    if mode == -1 { return "R · REVERSE" }
    if mode == 1 { return "1 · ECO" }
    if mode == 2 { return "2 · TOUR" }
    if mode == 4 { return "S · SPORT" }
    return "3 · STREET"
}

private func awDigit(_ ch: String) -> Int {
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

private func awClockHours(_ clockStr: String) -> Double {
    if strLen(clockStr) < 5 { return 17.65 }
    let h = awDigit(strCharAt(clockStr, 0)) * 10 + awDigit(strCharAt(clockStr, 1))
    let m = awDigit(strCharAt(clockStr, 3)) * 10 + awDigit(strCharAt(clockStr, 4))
    return dClamp(toDouble(h) + toDouble(m) / 60.0, 0.0, 23.99)
}

private func awFrac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

private func awSkyMode(_ hr: Double, _ shift: Double) -> Int {
    let dawnStart = 5.6 - shift * 0.75
    let dawnEnd = dawnStart + 3.1
    let sunsetStart = 16.2 + shift * 0.85
    let sunsetEnd = sunsetStart + 3.1
    if hr >= dawnStart && hr < dawnEnd { return 0 }
    if hr >= dawnEnd && hr < sunsetStart { return 1 }
    if hr >= sunsetStart && hr <= sunsetEnd { return 2 }
    return 3
}

private func awSkyProgress(_ hr: Double, _ shift: Double, _ mode: Int) -> Double {
    let dawnStart = 5.6 - shift * 0.75
    let dawnEnd = dawnStart + 3.1
    let sunsetStart = 16.2 + shift * 0.85
    let sunsetEnd = sunsetStart + 3.1
    if mode == 0 { return dClamp((hr - dawnStart) / 3.1, 0.0, 1.0) }
    if mode == 1 { return dClamp((hr - dawnEnd) / dMax(1.0, sunsetStart - dawnEnd), 0.0, 1.0) }
    if mode == 2 { return dClamp((hr - sunsetStart) / 3.1, 0.0, 1.0) }
    let nHr = hr >= sunsetEnd ? (hr - sunsetEnd) : (hr + (24.0 - sunsetEnd))
    let nSpan = dMax(4.0, 24.0 - (sunsetEnd - dawnStart))
    return dClamp(nHr / nSpan, 0.0, 1.0)
}

private func awFmtMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let mins = sec / 60
    let rem = sec - mins * 60
    return "\(fmtInt2(mins)):\(fmtInt2(rem))"
}

private func awGlassPanel(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fillA: Double, _ strokeA: Double) {
    let rect = DashRect(x: x, y: y, width: w, height: h)
    let p = DashPath()
    p.addRoundedRect(rect, r)
    canvas.fillPath(path: p, color: rgba(10.0, 16.0, 30.0, 0.36 * fillA))
    canvas.fillLinearGradient(
        rect: DashRect(x: x + 2.0, y: y + 1.0, width: w - 4.0, height: h * 0.42),
        x1: x, y1: y, x2: x, y2: y + h * 0.42,
        colors: [rgba(255.0, 255.0, 255.0, 0.14 * fillA), rgba(255.0, 255.0, 255.0, 0.0)]
    )
    canvas.strokePath(path: p, color: rgba(255.0, 255.0, 255.0, strokeA), lineWidth: 1.35, cap: DashLineCap.butt, join: DashLineJoin.round)
}

private func awCloudCluster(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ sc: Double, _ col: DashColor) {
    canvas.fillCircle(cx: cx - 48.0 * sc, cy: cy + 8.0 * sc, radius: 28.0 * sc, color: col)
    canvas.fillCircle(cx: cx - 14.0 * sc, cy: cy - 8.0 * sc, radius: 38.0 * sc, color: col)
    canvas.fillCircle(cx: cx + 26.0 * sc, cy: cy - 3.0 * sc, radius: 34.0 * sc, color: col)
    canvas.fillCircle(cx: cx + 56.0 * sc, cy: cy + 12.0 * sc, radius: 24.0 * sc, color: col)
    canvas.fillCircle(cx: cx + 6.0 * sc, cy: cy + 13.0 * sc, radius: 40.0 * sc, color: col)
}

public func drawAeroWeatherTheme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, s: TelemetrySnapshot) {
    let ctx = beginReactiveThemeFrame(themeKey: "aero_weather", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let w = canvas.screen.width
    let h = canvas.screen.height
    let is600 = (h / dMax(1.0, w)) > 0.52
    let vh = is600 ? 600.0 : 480.0
    let extraY = vh - 480.0
    let sx = w / 1024.0
    let sy = h / vh

    canvas.save()
    canvas.clipOutKeepouts()
    canvas.scale(sx: sx, sy: sy)

    let mode = awModeFromGear(ctx.effectiveGear)
    let accent = awGearAccent(mode)
    let spd = dMax(0.0, s.speedKmh)
    let spdFrac = dClamp(spd / 72.0, 0.0, 1.0)
    let pwrW = s.vehiclePowerWatts ?? 0.0
    let isRegen = pwrW < -50.0
    let regenFrac = isRegen ? dClamp(dAbs(pwrW) / 1500.0, 0.0, 1.0) : 0.0
    let clockStr = snapshotClockText(s)
    let hr = awClockHours(clockStr)
    let shift = ctx.fx.seasonSunShiftHours
    let sky = awSkyMode(hr, shift)
    let skyT = awSkyProgress(hr, shift, sky)

    // Live weather state (0=offline -> seamless 24h clear sky, 1=clear, 2=cloudy, 3=fog, 4=rain, 5=storm)
    let wKind = s.weather.weatherKind
    let hasLiveWeather = wKind > 0
    let effKind = hasLiveWeather ? wKind : 1
    let isGloomy = (effKind == 3 || effKind == 4 || effKind == 5)

    // 1. Dynamic 24h + Weather Sky Backdrop
    let skyTop: DashColor
    let skyMid: DashColor
    let skyBot: DashColor
    if effKind == 5 {
        skyTop = rgba(8.0, 12.0, 24.0)
        skyMid = sky == 3 ? rgba(14.0, 23.0, 42.0) : rgba(28.0, 38.0, 59.0)
        skyBot = rgba(9.0, 13.0, 22.0)
    } else if sky == 0 {
        skyTop = isGloomy ? rgba(30.0, 41.0, 59.0) : rgba(27.0, 51.0, 88.0)
        skyMid = isGloomy ? rgba(71.0, 85.0, 105.0) : rgba(168.0, 92.0, 117.0)
        skyBot = isGloomy ? rgba(26.0, 36.0, 52.0) : rgba(255.0, 158.0, 100.0)
    } else if sky == 1 {
        skyTop = isGloomy ? rgba(43.0, 58.0, 74.0) : rgba(16.0, 85.0, 154.0)
        skyMid = isGloomy ? rgba(71.0, 90.0, 110.0) : rgba(46.0, 139.0, 192.0)
        skyBot = isGloomy ? rgba(24.0, 36.0, 48.0) : rgba(14.0, 48.0, 82.0)
    } else if sky == 2 {
        skyTop = isGloomy ? rgba(28.0, 32.0, 48.0) : rgba(33.0, 24.0, 71.0)
        skyMid = isGloomy ? rgba(74.0, 56.0, 70.0) : rgba(184.0, 69.0, 110.0)
        skyBot = isGloomy ? rgba(26.0, 22.0, 34.0) : rgba(245.0, 158.0, 11.0)
    } else {
        skyTop = rgba(4.0, 7.0, 20.0)
        skyMid = rgba(11.0, 23.0, 51.0)
        skyBot = rgba(6.0, 11.0, 24.0)
    }
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: vh),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: vh,
        colors: [skyTop, skyMid, skyBot],
        locations: [0.0, 0.56, 1.0]
    )

    // 2. Stars & Celestial Body (Sun or Crescent Moon)
    let vis = effKind == 1 ? 1.0 : (effKind == 2 ? 0.65 : (effKind == 5 ? 0.08 : 0.30))
    let t = ctx.now
    if (sky == 3 || sky == 0) && vis > 0.2 {
        let starBase = (sky == 3 ? 0.80 : (1.0 - skyT) * 0.45) * vis
        var si = 0
        while si < 32 {
            let sxP = toDouble((si * 193 + 37) % 1024)
            let syP = toDouble((si * 79 + 18) % 230)
            let tw = 0.58 + 0.42 * dSin(t * 2.2 + toDouble(si) * 1.1)
            let sr = (si % 4 == 0) ? 1.8 : 1.1
            canvas.fillCircle(cx: sxP, cy: syP, radius: sr, color: rgba(235.0, 245.0, 255.0, starBase * tw))
            si = si + 1
        }
    }
    let bodyX = 180.0 + skyT * 660.0
    let bodyY = 186.0 - dSin(skyT * awPi) * 106.0
    if vis > 0.2 {
        if sky == 3 {
            canvas.drawRadialGlow(cx: bodyX, cy: bodyY, radius: 66.0, innerColor: rgba(186.0, 230.0, 253.0, 0.34 * vis), outerColor: rgba(0.0, 0.0, 0.0, 0.0))
            canvas.fillCircle(cx: bodyX, cy: bodyY, radius: 22.0, color: rgba(224.0, 242.0, 254.0, 0.94 * vis))
            canvas.fillCircle(cx: bodyX + 9.0, cy: bodyY - 5.0, radius: 19.0, color: skyTop)
        } else {
            let sunCol = sky == 0 ? rgba(255.0, 209.0, 153.0) : (sky == 1 ? rgba(255.0, 248.0, 219.0) : rgba(255.0, 133.0, 82.0))
            canvas.drawRadialGlow(cx: bodyX, cy: bodyY, radius: 148.0, innerColor: withAlpha(sunCol, 0.46 * vis), outerColor: rgba(0.0, 0.0, 0.0, 0.0))
            canvas.fillCircle(cx: bodyX, cy: bodyY, radius: sky == 2 ? 30.0 : 22.0, color: withAlpha(sunCol, 0.95 * vis))
        }
    }

    // 3. Regen Energy Recovery Aurora Ribbons (continuous monotonic time -> zero snap)
    if isRegen {
        var ar = 0
        while ar < 3 {
            let baseY = 86.0 + toDouble(ar) * 30.0
            let ap = DashPath()
            var ax = 0.0
            var first = true
            while ax <= 1024.0 {
                let ay = baseY + dSin(ax * 0.008 + t * (1.2 + toDouble(ar) * 0.35) + toDouble(ar)) * 22.0
                if first { ap.moveTo(ax, ay); first = false } else { ap.lineTo(ax, ay) }
                ax = ax + 48.0
            }
            let aCol = (ar % 2 == 0) ? rgba(46.0, 242.0, 162.0, 0.28 * regenFrac) : rgba(56.0, 232.0, 255.0, 0.30 * regenFrac)
            canvas.strokePath(path: ap, color: aCol, lineWidth: 20.0 - toDouble(ar) * 4.5, cap: DashLineCap.round, join: DashLineJoin.round)
            ar = ar + 1
        }
    }

    // 4. Speed-Linked Volumetric Clouds (integer-period neonGridPhase + monotonic ctx.now -> 100% seamless wrap!)
    let cloudCount = effKind == 1 ? 3 : (effKind == 2 ? 6 : 7)
    let cloudRgb = effKind == 5 ? rgba(30.0, 41.0, 59.0)
        : (effKind == 4 ? (sky == 3 ? rgba(30.0, 41.0, 59.0) : rgba(100.0, 116.0, 139.0))
        : (sky == 2 ? rgba(253.0, 164.0, 175.0)
        : (sky == 0 ? rgba(254.0, 215.0, 170.0)
        : (sky == 3 ? rgba(51.0, 65.0, 85.0) : rgba(255.0, 255.0, 255.0)))))
    let cloudA = effKind == 1 ? 0.14 : (effKind == 5 ? 0.48 : 0.28)
    let gPh = ctx.fx.neonGridPhase
    var ci = 0
    while ci < cloudCount {
        let baseDrift = 0.012 + toDouble(ci % 3) * 0.006
        let cxP = awFrac(toDouble(ci) * 0.19 + t * baseDrift + gPh) * 1280.0 - 128.0
        let cyP = 78.0 + toDouble(ci % 4) * 40.0
        awCloudCluster(canvas: canvas, cxP, cyP, 0.95 + toDouble(ci % 3) * 0.34, withAlpha(cloudRgb, cloudA))
        ci = ci + 1
    }

    // 5. Fog Mist Bands
    if effKind == 3 {
        var fi = 0
        while fi < 4 {
            let fy = 148.0 + toDouble(fi) * 62.0
            canvas.fillLinearGradient(
                rect: DashRect(x: 0.0, y: fy - 24.0, width: 1024.0, height: 48.0),
                x1: 0.0, y1: fy - 24.0, x2: 0.0, y2: fy + 24.0,
                colors: [rgba(226.0, 232.0, 240.0, 0.0), rgba(226.0, 232.0, 240.0, 0.18), rgba(226.0, 232.0, 240.0, 0.0)],
                locations: [0.0, 0.5, 1.0]
            )
            fi = fi + 1
        }
    }

    // 6. Storm Periodic Lightning + Wind-Shear Rain (seamless integer-period wrap!)
    if effKind == 5 {
        let pulse = dSin(t * 1.45) * dSin(t * 3.85)
        if pulse > 0.88 {
            let flash = dClamp((pulse - 0.88) / 0.12, 0.0, 1.0)
            canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: vh), color: rgba(186.0, 230.0, 253.0, 0.16 * flash))
            let bx = 280.0 + awFrac(toDouble(floorInt(t * 0.5)) * 0.37) * 440.0
            let bp = DashPath()
            bp.moveTo(bx, 38.0)
            bp.lineTo(bx + 22.0, 92.0)
            bp.lineTo(bx - 16.0, 140.0)
            bp.lineTo(bx + 18.0, 206.0)
            bp.lineTo(bx - 10.0, 268.0)
            canvas.strokePath(path: bp, color: rgba(224.0, 242.0, 255.0, 0.90 * flash), lineWidth: 2.6, cap: DashLineCap.round, join: DashLineJoin.round)
        }
    }
    if effKind == 4 || effKind == 5 {
        let dropCount = effKind == 5 ? 54 : 40
        let shear = spdFrac * 26.0
        let dropCol = sky == 2 ? rgba(255.0, 224.0, 198.0, 0.32) : rgba(219.0, 238.0, 255.0, 0.30)
        var ri = 0
        while ri < dropCount {
            let rSeedX = awFrac(toDouble(ri) * 0.071 + toDouble(ri % 5) * 0.13)
            let rSeedY = awFrac(toDouble(ri) * 0.137)
            let speedLayer = (ri % 2 == 0) ? 1.0 : 2.0
            let ry = awFrac(rSeedY + t * (0.72 + toDouble(ri % 3) * 0.18) + gPh * speedLayer) * (vh + 60.0) - 30.0
            let rx = awFrac(rSeedX + 2.0 - (ry / (vh + 60.0)) * spdFrac * 0.24) * 1120.0 - 48.0
            canvas.drawLine(x1: rx, y1: ry, x2: rx - shear, y2: ry + 22.0 + spdFrac * 18.0, color: dropCol, width: 1.35, cap: DashLineCap.round)
            ri = ri + 1
        }
    }

    // Bottom readability gradient scrim
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: vh - 196.0, width: 1024.0, height: 196.0),
        x1: 0.0, y1: vh - 196.0, x2: 0.0, y2: vh,
        colors: [rgba(5.0, 8.0, 16.0, 0.0), rgba(5.0, 8.0, 16.0, 0.56)]
    )

    // 7. TOP BAR (Collab Left | Clean Temp & Time Center — ZERO phase words! | 7-Gear Right)
    canvas.drawText(text: "Wayne feat. Gemini Neon", x: 30.0, y: 36.0, size: 17.0, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.86), align: DashTextAlign.left)

    var centerText = clockStr
    if hasLiveWeather {
        if let tc = s.weather.temperatureC {
            let tInt = roundInt(tc)
            if strLen(s.weather.conditionText) > 0 {
                centerText = "\(tInt)°C · \(s.weather.conditionText) · \(clockStr)"
            } else {
                centerText = "\(tInt)°C · \(clockStr)"
            }
        } else if strLen(s.weather.conditionText) > 0 {
            centerText = "\(s.weather.conditionText) · \(clockStr)"
        }
    }
    let pillW = hasLiveWeather ? 236.0 : 114.0
    awGlassPanel(canvas: canvas, 512.0 - pillW * 0.5, 18.0, pillW, 36.0, 18.0, 1.0, 0.30)
    canvas.drawText(text: centerText, x: 512.0, y: 36.0, size: 15.5, weight: DashFontWeight.semibold, color: rgba(255.0, 255.0, 255.0, 0.94), align: DashTextAlign.center, monoDigits: true)

    awGlassPanel(canvas: canvas, 864.0, 18.0, 132.0, 36.0, 18.0, 1.1, 0.36)
    canvas.drawText(text: awGearLabel(mode), x: 930.0, y: 36.0, size: 15.5, weight: DashFontWeight.heavy, color: accent, align: DashTextAlign.center, monoDigits: true)

    // 8. MAIN STAGE — LEFT: Lyric Stage or Sky Power Card | RIGHT: ALWAYS GIANT SPEED!
    let musicActive = s.media.isPlaying && strLen(s.media.title) > 0
    canvas.save()
    canvas.translate(dx: 0.0, dy: extraY * 0.42)
    if musicActive {
        awGlassPanel(canvas: canvas, 30.0, 84.0, 566.0, 238.0, 28.0, 1.05, 0.34)
        if s.media.hasAlbumArt {
            canvas.drawImage(name: "__media_album_art", cx: 104.0, cy: 164.0, width: 96.0, height: 96.0, anchorX: 0.5, anchorY: 0.5, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: 0.96, additive: false)
        } else {
            let ap = DashPath()
            ap.addRoundedRect(DashRect(x: 56.0, y: 116.0, width: 96.0, height: 96.0), 20.0)
            canvas.fillPath(path: ap, color: withAlpha(accent, 0.28))
            canvas.drawText(text: "♫", x: 104.0, y: 166.0, size: 34.0, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.92), align: DashTextAlign.center)
        }
        canvas.drawText(text: "NOW PLAYING", x: 174.0, y: 128.0, size: 13.0, weight: DashFontWeight.bold, color: withAlpha(accent, 0.90), align: DashTextAlign.left)
        canvas.drawText(text: s.media.title, x: 174.0, y: 170.0, size: 28.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, 0.98), align: DashTextAlign.left)
        let subArtist = strLen(s.media.artist) > 0 ? s.media.artist : "ZEEHO Audio"
        canvas.drawText(text: subArtist, x: 174.0, y: 206.0, size: 17.5, weight: DashFontWeight.medium, color: rgba(255.0, 255.0, 255.0, 0.72), align: DashTextAlign.left)

        let barBg = DashPath()
        barBg.addRoundedRect(DashRect(x: 56.0, y: 256.0, width: 514.0, height: 7.0), 3.5)
        canvas.fillPath(path: barBg, color: rgba(255.0, 255.0, 255.0, 0.18))
        let prog = dClamp(s.media.progress, 0.0, 1.0)
        if prog > 0.01 {
            let barFg = DashPath()
            barFg.addRoundedRect(DashRect(x: 56.0, y: 256.0, width: dMax(8.0, 514.0 * prog), height: 7.0), 3.5)
            canvas.fillPath(path: barFg, color: accent)
        }
        if s.media.durationSec > 1.0 {
            canvas.drawText(text: awFmtMMSS(s.media.durationSec * prog), x: 56.0, y: 284.0, size: 13.0, weight: DashFontWeight.semibold, color: rgba(255.0, 255.0, 255.0, 0.56), align: DashTextAlign.left, monoDigits: true)
            canvas.drawText(text: awFmtMMSS(s.media.durationSec), x: 570.0, y: 284.0, size: 13.0, weight: DashFontWeight.semibold, color: rgba(255.0, 255.0, 255.0, 0.56), align: DashTextAlign.right, monoDigits: true)
        }
    } else {
        awGlassPanel(canvas: canvas, 30.0, 94.0, 480.0, 222.0, 28.0, 0.96, 0.30)
        canvas.drawText(text: hasLiveWeather ? "LIVE ATMOSPHERE" : "AERO WEATHER", x: 58.0, y: 126.0, size: 13.5, weight: DashFontWeight.bold, color: withAlpha(accent, 0.88), align: DashTextAlign.left)
        var heroLeft = clockStr
        if hasLiveWeather {
            if let tc = s.weather.temperatureC {
                heroLeft = "\(roundInt(tc))°C  \(s.weather.conditionText)"
            } else if strLen(s.weather.conditionText) > 0 {
                heroLeft = s.weather.conditionText
            }
        }
        canvas.drawText(text: heroLeft, x: 58.0, y: 178.0, size: 42.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.left, monoDigits: true)
        let pwrLabel = isRegen ? "能量回收  \(roundInt(dAbs(pwrW))) W" : "实时输出  \(fmt1(pwrW / 1000.0)) kW"
        canvas.drawText(text: pwrLabel, x: 58.0, y: 226.0, size: 18.0, weight: DashFontWeight.semibold, color: isRegen ? rgba(52.0, 211.0, 153.0) : rgba(255.0, 255.0, 255.0, 0.78), align: DashTextAlign.left, monoDigits: true)

        let mBg = DashPath()
        mBg.addRoundedRect(DashRect(x: 58.0, y: 262.0, width: 424.0, height: 10.0), 5.0)
        canvas.fillPath(path: mBg, color: rgba(255.0, 255.0, 255.0, 0.16))
        let pFrac = isRegen ? regenFrac : dClamp(pwrW / 5500.0, 0.0, 1.0)
        if pFrac > 0.01 {
            let mFg = DashPath()
            mFg.addRoundedRect(DashRect(x: 58.0, y: 262.0, width: dMax(10.0, 424.0 * pFrac), height: 10.0), 5.0)
            canvas.fillPath(path: mFg, color: isRegen ? rgba(52.0, 211.0, 153.0) : accent)
        }
    }

    // RIGHT-ANCHORED SCULPTURAL SPEED (Always on the RIGHT!)
    let spdX = musicActive ? 812.0 : 788.0
    let spdSize = musicActive ? 164.0 : 184.0
    let spdText = (mode == -2 || mode == 0 || mode == 5) && spd < 0.5 ? (mode == -2 ? "P" : (mode == 0 ? "H" : "N")) : "\(roundInt(spd))"
    let spdCol = spd >= 62.0 ? rgba(255.0, 224.0, 230.0) : rgba(255.0, 255.0, 255.0, 0.98)
    let spdGlow = isRegen ? rgba(52.0, 211.0, 153.0, 0.52) : withAlpha(accent, spd >= 55.0 ? 0.58 : 0.30)
    canvas.drawText(text: spdText, x: spdX, y: 204.0, size: spdSize, weight: DashFontWeight.heavy, color: spdCol, align: DashTextAlign.center, monoDigits: true, glowColor: spdGlow)
    canvas.drawText(text: isRegen ? "KM/H · REGEN" : "KM/H", x: spdX, y: 298.0, size: 20.0, weight: DashFontWeight.heavy, color: isRegen ? rgba(52.0, 211.0, 153.0) : accent, align: DashTextAlign.center)
    canvas.restore()

    // 9. BOTTOM 5-CELL LIQUID GLASS TELEMETRY DOCK (flush to bottom on both 480 & 600!)
    canvas.save()
    canvas.translate(dx: 0.0, dy: extraY)
    awGlassPanel(canvas: canvas, 26.0, 366.0, 972.0, 90.0, 24.0, 1.05, 0.28)
    let bat = ctx.battery
    let socStr = bat.percentText
    var voltStr = "--"
    if let v = bat.voltageVolts {
        voltStr = "\(fmt1(v)) V"
    }
    var rngStr = "--"
    if let r = s.vehicleRangeKm {
        rngStr = "\(roundInt(r)) km"
    }
    let tripStr = "\(fmt1(s.displayedTripDistanceKm)) km"
    let pwrCell = isRegen ? "-\(fmt1(dAbs(pwrW) / 1000.0)) kW" : "\(fmt1(dMax(0.0, pwrW) / 1000.0)) kW"

    let cellW = 972.0 / 5.0
    var di = 1
    while di < 5 {
        canvas.fillRect(rect: DashRect(x: 26.0 + toDouble(di) * cellW, y: 384.0, width: 1.0, height: 54.0), color: rgba(255.0, 255.0, 255.0, 0.12))
        di = di + 1
    }
    let c0 = 26.0 + cellW * 0.5
    let c1 = 26.0 + cellW * 1.5
    let c2 = 26.0 + cellW * 2.5
    let c3 = 26.0 + cellW * 3.5
    let c4 = 26.0 + cellW * 4.5
    let lblCol = rgba(255.0, 255.0, 255.0, 0.54)
    canvas.drawText(text: "POWER", x: c0, y: 392.0, size: 12.5, weight: DashFontWeight.bold, color: lblCol, align: DashTextAlign.center)
    canvas.drawText(text: pwrCell, x: c0, y: 428.0, size: 25.0, weight: DashFontWeight.heavy, color: isRegen ? rgba(52.0, 211.0, 153.0) : accent, align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "SOC", x: c1, y: 392.0, size: 12.5, weight: DashFontWeight.bold, color: lblCol, align: DashTextAlign.center)
    canvas.drawText(text: socStr, x: c1, y: 428.0, size: 25.0, weight: DashFontWeight.heavy, color: rgba(52.0, 211.0, 153.0), align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "VOLTS", x: c2, y: 392.0, size: 12.5, weight: DashFontWeight.bold, color: lblCol, align: DashTextAlign.center)
    canvas.drawText(text: voltStr, x: c2, y: 428.0, size: 25.0, weight: DashFontWeight.heavy, color: rgba(241.0, 245.0, 249.0), align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "RANGE", x: c3, y: 392.0, size: 12.5, weight: DashFontWeight.bold, color: lblCol, align: DashTextAlign.center)
    canvas.drawText(text: rngStr, x: c3, y: 428.0, size: 25.0, weight: DashFontWeight.heavy, color: rgba(56.0, 232.0, 255.0), align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "TRIP", x: c4, y: 392.0, size: 12.5, weight: DashFontWeight.bold, color: lblCol, align: DashTextAlign.center)
    canvas.drawText(text: tripStr, x: c4, y: 428.0, size: 25.0, weight: DashFontWeight.heavy, color: rgba(241.0, 245.0, 249.0), align: DashTextAlign.center, monoDigits: true)
    canvas.restore()

    // 10. SPORT Entry Atmospheric Flash Cinema (1.05s)
    if mode == 4 && ctx.fx.gearShiftElapsedSec < 1.05 {
        let p = dClamp(ctx.fx.gearShiftElapsedSec / 1.05, 0.0, 1.0)
        let fade = (1.0 - p) * (1.0 - p)
        canvas.drawRadialGlow(cx: 512.0, cy: vh * 0.5, radius: 520.0, innerColor: rgba(255.0, 77.0, 109.0, 0.24 * fade), outerColor: rgba(0.0, 0.0, 0.0, 0.0))
        canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: vh * 0.5, size: 58.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, 0.85 * fade), align: DashTextAlign.center, glowColor: rgba(255.0, 77.0, 109.0, 0.72 * fade))
    }

    canvas.restore()
}

public func drawAeroWeatherNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }
    let w = canvas.screen.width
    let h = canvas.screen.height
    canvas.save()
    canvas.clipOutKeepouts()
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: w, height: h * 0.22),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: h * 0.22,
        colors: [rgba(56.0, 232.0, 255.0, 0.30 * mix), rgba(56.0, 232.0, 255.0, 0.0)]
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: h * 0.78, width: w, height: h * 0.22),
        x1: 0.0, y1: h, x2: 0.0, y2: h * 0.78,
        colors: [rgba(168.0, 85.0, 247.0, 0.30 * mix), rgba(168.0, 85.0, 247.0, 0.0)]
    )
    canvas.restore()
}
