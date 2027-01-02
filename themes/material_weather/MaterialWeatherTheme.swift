// Copyright (c) 2026 Waynedotapk & ZEE5Dash Contributors (GPL-3.0-only)
// Material Weather v1.0.0 — Wayne feat. Gemini Neon · Google Material 3 Expressive Dynamic Tonal Weather Cluster (1024x480)
// Zero hard borders, 12-petal rotating scallop sun, organic cloud/raindrop geometry, right-anchored speed, zero time-phase labels.

import Foundation

// @ninebot-theme
// id: material_weather
// name: Material Weather
// shortTag: M3
// subtitle: Wayne feat. Gemini Neon · Material 3 Expressive 动态色调 · 花瓣太阳与胶囊雨滴 · 右置车速
// author: Waynedotapk & Gemini Neon
// appearance: dark
// brands: all
// screens: all
// tags: weather, material, minimal, gear, music
// entry: drawMaterialWeatherTheme
// nitroEntry: drawMaterialWeatherNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: true
// usesGear: true
// customWallpaper: false

private let mwPi: Double = 3.141592653589793

private struct MwTonalPalette {
    let bg: DashColor
    let surf: DashColor
    let surfHi: DashColor
    let primary: DashColor
    let onPrimary: DashColor
    let secondary: DashColor
    let shapeA: DashColor
    let text: DashColor
    let muted: DashColor
}

private func mwModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func mwGearFill(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(203.0, 213.0, 225.0) }
    if mode == 0 || mode == 5 { return rgba(125.0, 211.0, 252.0) }
    if mode == -1 { return rgba(253.0, 186.0, 116.0) }
    if mode == 1 { return rgba(190.0, 242.0, 100.0) }
    if mode == 2 { return rgba(110.0, 231.0, 183.0) }
    if mode == 4 { return rgba(255.0, 92.0, 124.0) }
    return rgba(103.0, 232.0, 249.0)
}

private func mwGearText(_ mode: Int) -> String {
    if mode == -2 { return "P · PARK" }
    if mode == 0 { return "H · HOLD" }
    if mode == 5 { return "N · NEUT" }
    if mode == -1 { return "R · REVERSE" }
    if mode == 1 { return "1 · ECO" }
    if mode == 2 { return "2 · TOUR" }
    if mode == 4 { return "S · SPORT" }
    return "3 · STREET"
}

private func mwDigit(_ ch: String) -> Int {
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

private func mwClockHours(_ clockStr: String) -> Double {
    if strLen(clockStr) < 5 { return 17.65 }
    let h = mwDigit(strCharAt(clockStr, 0)) * 10 + mwDigit(strCharAt(clockStr, 1))
    let m = mwDigit(strCharAt(clockStr, 3)) * 10 + mwDigit(strCharAt(clockStr, 4))
    return dClamp(toDouble(h) + toDouble(m) / 60.0, 0.0, 23.99)
}

private func mwFrac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

private func mwSkyMode(_ hr: Double, _ shift: Double) -> Int {
    let dawnStart = 5.6 - shift * 0.75
    let dawnEnd = dawnStart + 3.1
    let sunsetStart = 16.2 + shift * 0.85
    let sunsetEnd = sunsetStart + 3.1
    if hr >= dawnStart && hr < dawnEnd { return 0 }
    if hr >= dawnEnd && hr < sunsetStart { return 1 }
    if hr >= sunsetStart && hr <= sunsetEnd { return 2 }
    return 3
}

private func mwResolvePalette(_ sky: Int, _ effKind: Int, _ isRegen: Bool) -> MwTonalPalette {
    if isRegen {
        return MwTonalPalette(
            bg: rgba(14.0, 26.0, 24.0), surf: rgba(22.0, 41.0, 37.0), surfHi: rgba(31.0, 58.0, 52.0),
            primary: rgba(116.0, 242.0, 206.0), onPrimary: rgba(0.0, 56.0, 43.0),
            secondary: rgba(165.0, 243.0, 252.0), shapeA: rgba(45.0, 212.0, 191.0),
            text: rgba(233.0, 249.0, 244.0), muted: rgba(143.0, 184.0, 174.0)
        )
    }
    if effKind == 5 {
        return MwTonalPalette(
            bg: rgba(18.0, 19.0, 28.0), surf: rgba(29.0, 31.0, 46.0), surfHi: rgba(42.0, 45.0, 68.0),
            primary: rgba(196.0, 181.0, 253.0), onPrimary: rgba(36.0, 20.0, 74.0),
            secondary: rgba(253.0, 224.0, 71.0), shapeA: rgba(91.0, 33.0, 182.0),
            text: rgba(241.0, 240.0, 255.0), muted: rgba(152.0, 150.0, 184.0)
        )
    }
    if effKind == 4 || effKind == 3 {
        return MwTonalPalette(
            bg: rgba(16.0, 23.0, 32.0), surf: rgba(26.0, 37.0, 51.0), surfHi: rgba(36.0, 52.0, 71.0),
            primary: rgba(147.0, 197.0, 253.0), onPrimary: rgba(8.0, 37.0, 77.0),
            secondary: rgba(186.0, 230.0, 253.0), shapeA: rgba(37.0, 99.0, 235.0),
            text: rgba(237.0, 245.0, 255.0), muted: rgba(142.0, 164.0, 189.0)
        )
    }
    if sky == 0 {
        return MwTonalPalette(
            bg: rgba(28.0, 20.0, 22.0), surf: rgba(43.0, 31.0, 34.0), surfHi: rgba(61.0, 44.0, 48.0),
            primary: rgba(255.0, 180.0, 154.0), onPrimary: rgba(70.0, 23.0, 8.0),
            secondary: rgba(255.0, 215.0, 170.0), shapeA: rgba(251.0, 113.0, 133.0),
            text: rgba(255.0, 242.0, 238.0), muted: rgba(199.0, 163.0, 155.0)
        )
    }
    if sky == 1 {
        return MwTonalPalette(
            bg: rgba(16.0, 25.0, 35.0), surf: rgba(25.0, 40.0, 56.0), surfHi: rgba(36.0, 58.0, 82.0),
            primary: rgba(140.0, 212.0, 255.0), onPrimary: rgba(0.0, 48.0, 73.0),
            secondary: rgba(253.0, 230.0, 138.0), shapeA: rgba(56.0, 189.0, 248.0),
            text: rgba(238.0, 248.0, 255.0), muted: rgba(142.0, 176.0, 201.0)
        )
    }
    if sky == 2 {
        return MwTonalPalette(
            bg: rgba(29.0, 19.0, 27.0), surf: rgba(44.0, 29.0, 42.0), surfHi: rgba(63.0, 42.0, 60.0),
            primary: rgba(255.0, 158.0, 188.0), onPrimary: rgba(74.0, 15.0, 38.0),
            secondary: rgba(255.0, 183.0, 124.0), shapeA: rgba(249.0, 115.0, 22.0),
            text: rgba(255.0, 241.0, 246.0), muted: rgba(196.0, 157.0, 178.0)
        )
    }
    return MwTonalPalette(
        bg: rgba(17.0, 19.0, 33.0), surf: rgba(27.0, 31.0, 52.0), surfHi: rgba(38.0, 44.0, 74.0),
        primary: rgba(186.0, 195.0, 255.0), onPrimary: rgba(24.0, 33.0, 87.0),
        secondary: rgba(224.0, 231.0, 255.0), shapeA: rgba(67.0, 56.0, 202.0),
        text: rgba(238.0, 240.0, 255.0), muted: rgba(148.0, 153.0, 191.0)
    )
}

private func mwFillRounded(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ col: DashColor) {
    let p = DashPath()
    p.addRoundedRect(DashRect(x: x, y: y, width: w, height: h), r)
    canvas.fillPath(path: p, color: col)
}

private func mwDrawScallop(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ outerR: Double, _ petals: Double, _ rot: Double, _ col: DashColor) {
    let p = DashPath()
    let steps = 48
    var i = 0
    while i <= steps {
        let a = (toDouble(i) / toDouble(steps)) * mwPi * 2.0
        let r = outerR * (0.87 + 0.13 * dCos(a * petals))
        let px = cx + dCos(a + rot) * r
        let py = cy + dSin(a + rot) * r
        if i == 0 { p.moveTo(px, py) } else { p.lineTo(px, py) }
        i = i + 1
    }
    p.close()
    canvas.fillPath(path: p, color: col)
}

private func mwFmtMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let mins = sec / 60
    let rem = sec - mins * 60
    return "\(fmtInt2(mins)):\(fmtInt2(rem))"
}

public func drawMaterialWeatherTheme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, s: TelemetrySnapshot) {
    let ctx = beginReactiveThemeFrame(themeKey: "material_weather", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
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

    let mode = mwModeFromGear(ctx.effectiveGear)
    let gearCol = mwGearFill(mode)
    let spd = dMax(0.0, s.speedKmh)
    let spdFrac = dClamp(spd / 72.0, 0.0, 1.0)
    let pwrW = s.vehiclePowerWatts ?? 0.0
    let isRegen = pwrW < -50.0
    let regenFrac = isRegen ? dClamp(dAbs(pwrW) / 1500.0, 0.0, 1.0) : 0.0
    let clockStr = snapshotClockText(s)
    let hr = mwClockHours(clockStr)
    let sky = mwSkyMode(hr, ctx.fx.seasonSunShiftHours)
    let wKind = s.weather.weatherKind
    let hasLiveWeather = wKind > 0
    let effKind = hasLiveWeather ? wKind : 1
    let pal = mwResolvePalette(sky, effKind, isRegen)
    let t = ctx.now
    let gPh = ctx.fx.neonGridPhase
    // Seamless symmetry-locked rotation: 1.0 wrap of gPh equals exact 2 petals (pi/3) -> zero snap!
    let rot12 = t * 0.22 + gPh * (mwPi / 3.0)
    let rot4 = t * 0.28 + gPh * (mwPi * 0.5)
    let rot8 = t * 0.30 + gPh * (mwPi * 0.5)

    // 1. Matte Tonal Background + Soft Background Tone Circle (native 480 & 600!)
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: vh), color: pal.bg)
    canvas.fillCircle(cx: 820.0, cy: 205.0 + extraY * 0.45, radius: is600 ? 320.0 : 280.0, color: pal.surf)

    // 2. Expressive Geometric Weather Sculpture
    if effKind == 1 {
        if sky == 3 {
            canvas.fillCircle(cx: 626.0, cy: 144.0, radius: 86.0, color: withAlpha(pal.primary, 0.22))
            canvas.fillCircle(cx: 662.0, cy: 120.0, radius: 74.0, color: pal.bg)
            mwDrawScallop(canvas: canvas, 514.0, 108.0, 16.0, 4.0, rot4, withAlpha(pal.secondary, 0.55))
            mwDrawScallop(canvas: canvas, 686.0, 214.0, 11.0, 4.0, -rot4, withAlpha(pal.primary, 0.42))
        } else {
            mwDrawScallop(canvas: canvas, 616.0, 140.0, 108.0, 12.0, rot12, withAlpha(pal.shapeA, 0.26))
            mwDrawScallop(canvas: canvas, 616.0, 140.0, 64.0, 12.0, -rot12, withAlpha(pal.secondary, 0.42))
        }
    } else if effKind == 2 || effKind == 3 {
        let sway = dSin(t * 0.65) * 26.0
        let sway2 = dCos(t * 0.52) * 22.0
        mwFillRounded(canvas: canvas, 464.0 + sway, 76.0, 232.0, 72.0, 36.0, pal.surfHi)
        mwFillRounded(canvas: canvas, 532.0 + sway2, 118.0, 206.0, 62.0, 31.0, withAlpha(pal.primary, 0.22))
        if effKind == 3 {
            var fi = 0
            while fi < 3 {
                let fx = mwFrac(toDouble(fi) * 0.33 + t * 0.025 + gPh) * 1240.0 - 180.0
                mwFillRounded(canvas: canvas, fx, 186.0 + toDouble(fi) * 48.0, 260.0, 20.0, 10.0, withAlpha(pal.secondary, 0.14))
                fi = fi + 1
            }
        }
    } else {
        // Tactile Capsule Raindrops (seamless integer-period gPh + monotonic ctx.now!)
        let rCount = effKind == 5 ? 28 : 20
        let shear = 6.0 + spdFrac * 18.0
        var ri = 0
        while ri < rCount {
            let rSeedX = mwFrac(toDouble(ri) * 0.089 + toDouble(ri % 4) * 0.17)
            let rSeedY = mwFrac(toDouble(ri) * 0.143)
            let layer = (ri % 2 == 0) ? 1.0 : 2.0
            let ry = mwFrac(rSeedY + t * (0.62 + toDouble(ri % 3) * 0.15) + gPh * layer) * (vh + 60.0) - 30.0
            let rx = mwFrac(rSeedX + 2.0 - (ry / (vh + 60.0)) * (0.08 + spdFrac * 0.20)) * 1120.0 - 48.0
            let dropA = (ri % 3 == 0) ? 0.34 : 0.18
            canvas.drawLine(x1: rx, y1: ry, x2: rx - shear, y2: ry + 22.0 + spdFrac * 10.0, color: withAlpha(pal.primary, dropA), width: 5.5, cap: DashLineCap.round)
            ri = ri + 1
        }
        if effKind == 5 {
            let pulse = dSin(t * 1.45) * dSin(t * 3.85)
            if pulse > 0.87 {
                let fl = dClamp((pulse - 0.87) / 0.13, 0.0, 1.0)
                canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: vh), color: withAlpha(pal.secondary, 0.18 * fl))
                let bolt = DashPath()
                bolt.moveTo(612.0, 56.0)
                bolt.lineTo(572.0, 146.0)
                bolt.lineTo(606.0, 146.0)
                bolt.lineTo(578.0, 232.0)
                bolt.lineTo(650.0, 124.0)
                bolt.lineTo(614.0, 124.0)
                bolt.close()
                canvas.fillPath(path: bolt, color: withAlpha(pal.secondary, 0.90 * fl))
            }
        }
    }

    // 3. TOP BAR: Pure Tonal Pills (ZERO phase text!)
    mwFillRounded(canvas: canvas, 26.0, 20.0, 248.0, 38.0, 19.0, pal.surf)
    canvas.drawText(text: "Wayne feat. Gemini Neon", x: 150.0, y: 39.0, size: 15.0, weight: DashFontWeight.heavy, color: pal.primary, align: DashTextAlign.center)

    var centerText = clockStr
    if hasLiveWeather {
        if let tc = s.weather.temperatureC {
            let tInt = roundInt(tc)
            centerText = strLen(s.weather.conditionText) > 0 ? "\(tInt)° · \(s.weather.conditionText) · \(clockStr)" : "\(tInt)° · \(clockStr)"
        } else if strLen(s.weather.conditionText) > 0 {
            centerText = "\(s.weather.conditionText) · \(clockStr)"
        }
    }
    let pillW = hasLiveWeather ? 212.0 : 110.0
    mwFillRounded(canvas: canvas, 512.0 - pillW * 0.5, 20.0, pillW, 38.0, 19.0, pal.surfHi)
    canvas.drawText(text: centerText, x: 512.0, y: 39.0, size: 15.5, weight: DashFontWeight.bold, color: pal.text, align: DashTextAlign.center, monoDigits: true)

    mwFillRounded(canvas: canvas, 872.0, 20.0, 126.0, 38.0, 19.0, gearCol)
    canvas.drawText(text: mwGearText(mode), x: 935.0, y: 39.0, size: 15.5, weight: DashFontWeight.heavy, color: rgba(14.0, 18.0, 26.0), align: DashTextAlign.center, monoDigits: true)

    // 4. MAIN STAGE — LEFT: Super-rounded M3 Tonal Container | RIGHT: PIXEL-STYLE GIANT SPEED!
    let musicActive = s.media.isPlaying && strLen(s.media.title) > 0
    canvas.save()
    canvas.translate(dx: 0.0, dy: extraY * 0.42)
    if musicActive {
        mwFillRounded(canvas: canvas, 26.0, 82.0, 566.0, 250.0, 36.0, pal.surf)
        if s.media.hasAlbumArt {
            canvas.drawImage(name: "__media_album_art", cx: 106.0, cy: 164.0, width: 106.0, height: 106.0, anchorX: 0.5, anchorY: 0.5, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: 0.96, additive: false)
        } else {
            mwFillRounded(canvas: canvas, 52.0, 110.0, 108.0, 108.0, 30.0, pal.surfHi)
            mwDrawScallop(canvas: canvas, 106.0, 164.0, 34.0, 8.0, rot8, pal.primary)
            canvas.drawText(text: "♫", x: 106.0, y: 165.0, size: 26.0, weight: DashFontWeight.heavy, color: pal.onPrimary, align: DashTextAlign.center)
        }
        canvas.drawText(text: "NOW PLAYING", x: 182.0, y: 128.0, size: 13.0, weight: DashFontWeight.heavy, color: pal.primary, align: DashTextAlign.left)
        canvas.drawText(text: s.media.title, x: 182.0, y: 170.0, size: 29.0, weight: DashFontWeight.heavy, color: pal.text, align: DashTextAlign.left)
        let artistStr = strLen(s.media.artist) > 0 ? s.media.artist : "ZEEHO Audio"
        canvas.drawText(text: artistStr, x: 182.0, y: 206.0, size: 17.5, weight: DashFontWeight.semibold, color: pal.muted, align: DashTextAlign.left)

        // Thick M3 Expressive capsule progress + vertical thumb handle
        mwFillRounded(canvas: canvas, 52.0, 256.0, 514.0, 14.0, 7.0, pal.surfHi)
        let prog = dClamp(s.media.progress, 0.0, 1.0)
        let fillW = dMax(14.0, 514.0 * prog)
        mwFillRounded(canvas: canvas, 52.0, 256.0, fillW, 14.0, 7.0, pal.primary)
        mwFillRounded(canvas: canvas, 52.0 + fillW - 3.0, 249.0, 6.0, 28.0, 3.0, pal.text)

        if s.media.durationSec > 1.0 {
            canvas.drawText(text: mwFmtMMSS(s.media.durationSec * prog), x: 52.0, y: 298.0, size: 13.0, weight: DashFontWeight.bold, color: pal.muted, align: DashTextAlign.left, monoDigits: true)
            canvas.drawText(text: mwFmtMMSS(s.media.durationSec), x: 566.0, y: 298.0, size: 13.0, weight: DashFontWeight.bold, color: pal.muted, align: DashTextAlign.right, monoDigits: true)
        }
    } else {
        // Asymmetric Expressive Tonal Bento (Left)
        mwFillRounded(canvas: canvas, 26.0, 86.0, 480.0, 144.0, 34.0, pal.surf)
        canvas.drawText(text: isRegen ? "REGEN RECOVERY" : "LIVE OUTPUT", x: 56.0, y: 118.0, size: 13.5, weight: DashFontWeight.heavy, color: pal.primary, align: DashTextAlign.left)
        let pBig = isRegen ? "-\(roundInt(dAbs(pwrW))) W" : "\(fmt1(dMax(0.0, pwrW) / 1000.0)) kW"
        canvas.drawText(text: pBig, x: 56.0, y: 164.0, size: 46.0, weight: DashFontWeight.heavy, color: pal.text, align: DashTextAlign.left, monoDigits: true)
        mwFillRounded(canvas: canvas, 56.0, 198.0, 420.0, 14.0, 7.0, pal.surfHi)
        let pf = isRegen ? regenFrac : dClamp(pwrW / 5500.0, 0.0, 1.0)
        if pf > 0.01 {
            mwFillRounded(canvas: canvas, 56.0, 198.0, dMax(14.0, 420.0 * pf), 14.0, 7.0, pal.primary)
        }

        // Second stacked tonal pill
        mwFillRounded(canvas: canvas, 26.0, 246.0, 480.0, 86.0, 32.0, pal.surfHi)
        var rngTag = "-- km"
        if let r = s.vehicleRangeKm {
            rngTag = "\(roundInt(r)) km"
        }
        var pillLine = "\(rngTag)  ·  \(ctx.battery.percentText)"
        if hasLiveWeather {
            if let tc = s.weather.temperatureC {
                pillLine = "\(roundInt(tc))°C \(s.weather.conditionText)  ·  \(rngTag)"
            }
        }
        canvas.drawText(text: pillLine, x: 56.0, y: 289.0, size: 28.0, weight: DashFontWeight.heavy, color: pal.text, align: DashTextAlign.left, monoDigits: true)
    }

    // RIGHT-ANCHORED SCULPTURAL SPEED (Always on the RIGHT!)
    let sxSpd = musicActive ? 810.0 : 782.0
    let spdSz = musicActive ? 176.0 : 196.0
    let spdTxt = (mode == -2 || mode == 0 || mode == 5) && spd < 0.5 ? (mode == -2 ? "P" : (mode == 0 ? "H" : "N")) : "\(roundInt(spd))"
    canvas.drawText(text: spdTxt, x: sxSpd, y: 196.0, size: spdSz, weight: DashFontWeight.heavy, color: pal.text, align: DashTextAlign.center, monoDigits: true)
    mwFillRounded(canvas: canvas, sxSpd - 64.0, 282.0, 128.0, 34.0, 17.0, pal.surfHi)
    canvas.drawText(text: isRegen ? "REGEN" : "KM/H", x: sxSpd, y: 299.0, size: 15.5, weight: DashFontWeight.heavy, color: pal.primary, align: DashTextAlign.center)
    canvas.restore()

    // 5. BOTTOM 5 SEPARATE TONAL PILL CAPSULES (anchored flush to bottom on both 480 & 600!)
    canvas.save()
    canvas.translate(dx: 0.0, dy: extraY)
    let bat = ctx.battery
    let pwrCell = isRegen ? "-\(fmt1(dAbs(pwrW) / 1000.0)) kW" : "\(fmt1(dMax(0.0, pwrW) / 1000.0)) kW"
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

    let gap = 12.0
    let cw = (972.0 - gap * 4.0) / 5.0
    let x0 = 26.0
    let x1 = x0 + cw + gap
    let x2 = x1 + cw + gap
    let x3 = x2 + cw + gap
    let x4 = x3 + cw + gap

    mwFillRounded(canvas: canvas, x0, 358.0, cw, 98.0, 28.0, pal.surfHi)
    mwFillRounded(canvas: canvas, x1, 358.0, cw, 98.0, 28.0, pal.surf)
    mwFillRounded(canvas: canvas, x2, 358.0, cw, 98.0, 28.0, pal.surf)
    mwFillRounded(canvas: canvas, x3, 358.0, cw, 98.0, 28.0, pal.surf)
    mwFillRounded(canvas: canvas, x4, 358.0, cw, 98.0, 28.0, pal.surf)

    canvas.drawText(text: "POWER", x: x0 + cw * 0.5, y: 388.0, size: 12.0, weight: DashFontWeight.bold, color: pal.muted, align: DashTextAlign.center)
    canvas.drawText(text: pwrCell, x: x0 + cw * 0.5, y: 428.0, size: 24.0, weight: DashFontWeight.heavy, color: pal.primary, align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "SOC", x: x1 + cw * 0.5, y: 388.0, size: 12.0, weight: DashFontWeight.bold, color: pal.muted, align: DashTextAlign.center)
    canvas.drawText(text: socStr, x: x1 + cw * 0.5, y: 428.0, size: 24.0, weight: DashFontWeight.heavy, color: rgba(110.0, 231.0, 183.0), align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "VOLTS", x: x2 + cw * 0.5, y: 388.0, size: 12.0, weight: DashFontWeight.bold, color: pal.muted, align: DashTextAlign.center)
    canvas.drawText(text: voltStr, x: x2 + cw * 0.5, y: 428.0, size: 24.0, weight: DashFontWeight.heavy, color: pal.text, align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "RANGE", x: x3 + cw * 0.5, y: 388.0, size: 12.0, weight: DashFontWeight.bold, color: pal.muted, align: DashTextAlign.center)
    canvas.drawText(text: rngStr, x: x3 + cw * 0.5, y: 428.0, size: 24.0, weight: DashFontWeight.heavy, color: pal.secondary, align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "TRIP", x: x4 + cw * 0.5, y: 388.0, size: 12.0, weight: DashFontWeight.bold, color: pal.muted, align: DashTextAlign.center)
    canvas.drawText(text: tripStr, x: x4 + cw * 0.5, y: 428.0, size: 24.0, weight: DashFontWeight.heavy, color: pal.text, align: DashTextAlign.center, monoDigits: true)
    canvas.restore()

    // 6. SPORT Entry Tonal Burst (1.0s)
    if mode == 4 && ctx.fx.gearShiftElapsedSec < 1.0 {
        let p = dClamp(ctx.fx.gearShiftElapsedSec / 1.0, 0.0, 1.0)
        let fade = (1.0 - p) * (1.0 - p)
        mwDrawScallop(canvas: canvas, 512.0, vh * 0.5, 140.0 + p * 220.0, 12.0, p * 1.4, withAlpha(gearCol, 0.24 * fade))
        canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: vh * 0.5, size: 56.0, weight: DashFontWeight.heavy, color: withAlpha(pal.text, 0.90 * fade), align: DashTextAlign.center)
    }

    canvas.restore()
}

private func awM3Mod(_ v: Double, _ m: Double) -> Double {
    return v - toDouble(floorInt(v / m)) * m
}

public func drawMaterialWeatherNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }
    let w = canvas.screen.width
    let h = canvas.screen.height
    canvas.save()
    canvas.clipOutKeepouts()
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: w, height: h * 0.20),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: h * 0.20,
        colors: [rgba(186.0, 195.0, 255.0, 0.34 * mix), rgba(186.0, 195.0, 255.0, 0.0)]
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: h * 0.80, width: w, height: h * 0.20),
        x1: 0.0, y1: h, x2: 0.0, y2: h * 0.80,
        colors: [rgba(255.0, 158.0, 188.0, 0.34 * mix), rgba(255.0, 158.0, 188.0, 0.0)]
    )
    canvas.restore()
}
