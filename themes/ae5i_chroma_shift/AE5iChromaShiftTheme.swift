// Copyright (c) 2027 Waynedotapk & ZEE5Dash Contributors (GPL-3.0-only)
// AE5i Chroma Shift v1.1.0 — Wayne feat. Gemini Neon (Native Dual-Res 1024x480 & 1024x600)
// Single .nd package natively adapting 1:1 isotropic geometry & WebP plates across both 1024x480 and 1024x600:
//   0 km/h (Park / Hold / Red Light) -> Cyber V-Face breathing white V-DRL (keeps active gear paint!)
//   Moving in 1/2/3                  -> Rolling Profile side chase with 60 FPS spinning front & rear wheels
//   Moving in S (SU7 Ultra Yellow)   -> Midnight Tail night chase with live 6.2" mini-TFT recursion & brake flare
//   Reverse R (Flowing Gold Pink)    -> Midnight Tail rear-view camera
// Right-locked hero speed across all 7 gears, all 3 cameras, both resolutions, and normal/lyric modes.

import Foundation

// @ninebot-theme
// id: ae5i_chroma_shift
// name: AE5i Chroma Shift
// shortTag: CHROMA
// subtitle: Wayne feat. Gemini Neon · 原生 480/600 双分辨率 · 速度×档位切机位 · 7 档小米车漆 · 60 FPS 双轮真转
// author: Waynedotapk & Gemini Neon
// appearance: dark
// brands: all
// screens: all
// tags: ae5i, xiaomi, gear, wheels, weather, music, custom, dualres
// entry: drawAE5iChromaShiftTheme
// nitroEntry: drawAE5iChromaShiftNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: true
// usesGear: true
// customWallpaper: false

private let acsPi: Double = 3.141592653589793

private func acsModeFromGear(_ gear: VehicleGearReading) -> Int {
    if !gear.hasData { return 3 }
    if let raw = gear.rawValue {
        if raw == -3 { return -2 }
        if raw == -2 { return 0 }
        if raw == -1 { return -1 }
        if raw == 0 { return -2 }
        if raw == 1 { return 1 }
        if raw == 2 { return 2 }
        if raw == 3 { return 3 }
        if raw == 4 { return 4 }
        return 3
    }
    let lbl = gear.label
    if lbl == "P" || lbl == "N" { return -2 }
    if lbl == "H" { return 0 }
    if lbl == "R" { return -1 }
    if lbl == "1" { return 1 }
    if lbl == "2" { return 2 }
    if lbl == "3" { return 3 }
    if lbl == "4" || lbl == "S" || lbl == "S+" { return 4 }
    return 3
}

private func acsAccentColor(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(192.0, 132.0, 252.0) }
    if mode == 0  { return rgba(96.0, 165.0, 250.0) }
    if mode == -1 { return rgba(249.0, 168.0, 212.0) }
    if mode == 1  { return rgba(255.0, 46.0, 120.0) }
    if mode == 2  { return rgba(34.0, 217.0, 147.0) }
    if mode == 4  { return rgba(250.0, 204.0, 21.0) }
    return rgba(30.0, 200.0, 255.0)
}

private func acsGearCode(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0  { return "H" }
    if mode == -1 { return "R" }
    if mode == 1  { return "1" }
    if mode == 2  { return "2" }
    if mode == 4  { return "S" }
    return "3"
}

private func acsGearTag(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0  { return "HOLD" }
    if mode == -1 { return "REVERSE" }
    if mode == 1  { return "ASSIST" }
    if mode == 2  { return "ECO" }
    if mode == 4  { return "SPORT" }
    return "STREET"
}

private func acsPaintLabel(_ mode: Int) -> String {
    if mode == -2 { return "霞光紫 · RADIANT PURPLE" }
    if mode == 0  { return "流星蓝 · METEOR BLUE" }
    if mode == -1 { return "流金粉 · FLOWING PINK" }
    if mode == 1  { return "璀璨洋红 · MAGENTA" }
    if mode == 2  { return "宝石绿 · EMERALD GREEN" }
    if mode == 4  { return "闪电黄 · ULTRA YELLOW" }
    return "海湾蓝 · AQUA BLUE"
}

private func acsFrac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

private func acsFmtMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let mins = sec / 60
    let rem = sec - mins * 60
    return "\(fmtInt2(mins)):\(fmtInt2(rem))"
}

private func acsDrawSpinningWheel(
    canvas: DashCanvas,
    cx: Double,
    cy: Double,
    rRim: Double,
    rTire: Double,
    angleRad: Double,
    spd: Double,
    accent: DashColor,
    isRear: Bool
) {
    if spd <= 0.5 { return }
    let spdNorm = dClamp(spd / 72.0, 0.0, 1.0)
    let blurBlend = dClamp((spd - 16.0) / 40.0, 0.0, 1.0)
    let spokeAlpha = (0.36 - 0.14 * blurBlend) * dClamp(spd / 8.0, 0.25, 1.0)

    var i = 0
    while i < 6 {
        let a = angleRad + toDouble(i) * (acsPi / 3.0)
        let ca = dCos(a)
        let sa = dSin(a)
        let occluded = isRear && (ca < -0.22 && sa > -0.34 && sa < 0.28)
        if !occluded {
            canvas.drawLine(
                x1: cx + ca * 13.0, y1: cy + sa * 13.0,
                x2: cx + ca * (rRim - 3.0), y2: cy + sa * (rRim - 3.0),
                color: rgba(218.0, 232.0, 250.0, spokeAlpha),
                width: 2.2 + blurBlend * 3.4,
                cap: DashLineCap.round
            )
            let deg = a * 180.0 / acsPi
            canvas.drawArc(
                cx: cx, cy: cy, radius: rRim * 0.56,
                startDeg: deg - 9.0, endDeg: deg + 9.0,
                color: rgba(235.0, 244.0, 255.0, 0.30 * (1.0 - 0.32 * blurBlend)),
                lineWidth: 1.8, cap: DashLineCap.round
            )
            canvas.drawArc(
                cx: cx, cy: cy, radius: rRim + (rTire - rRim) * 0.52,
                startDeg: deg - (7.0 + blurBlend * 12.0), endDeg: deg + (7.0 + blurBlend * 12.0),
                color: rgba(182.0, 198.0, 224.0, 0.14 + 0.14 * spdNorm),
                lineWidth: 2.0, cap: DashLineCap.round
            )
        }
        i = i + 1
    }

    if spdNorm > 0.14 {
        if isRear {
            canvas.drawArc(cx: cx, cy: cy, radius: rRim * 0.58, startDeg: -156.0, endDeg: 162.0, color: rgba(220.0, 236.0, 255.0, 0.20 * spdNorm), lineWidth: 2.2 + 2.2 * blurBlend, cap: DashLineCap.round)
            canvas.drawArc(cx: cx, cy: cy, radius: rRim - 1.0, startDeg: -158.0, endDeg: 164.0, color: withAlpha(accent, 0.30 * spdNorm), lineWidth: 2.0 + 1.4 * blurBlend, cap: DashLineCap.round)
        } else {
            canvas.drawArc(cx: cx, cy: cy, radius: rRim * 0.58, startDeg: 0.0, endDeg: 359.5, color: rgba(220.0, 236.0, 255.0, 0.22 * spdNorm), lineWidth: 2.2 + 2.4 * blurBlend, cap: DashLineCap.butt)
            canvas.drawArc(cx: cx, cy: cy, radius: rRim - 1.0, startDeg: 0.0, endDeg: 359.5, color: withAlpha(accent, 0.32 * spdNorm), lineWidth: 2.0 + 1.5 * blurBlend, cap: DashLineCap.butt)
        }
    }
}

private func acsDrawCompactLyricBanner(
    canvas: DashCanvas,
    x: Double,
    y: Double,
    w: Double,
    h: Double,
    accent: DashColor,
    s: TelemetrySnapshot,
    t: Double
) {
    let cardP = DashPath()
    cardP.addRoundedRect(DashRect(x: x, y: y, width: w, height: h), 18.0)
    canvas.fillPath(path: cardP, color: rgba(6.0, 10.0, 18.0, 0.64))
    canvas.fillLinearGradient(
        rect: DashRect(x: x + 2.0, y: y + 1.0, width: w - 4.0, height: 42.0),
        x1: x, y1: y, x2: x, y2: y + 42.0,
        colors: [rgba(255.0, 255.0, 255.0, 0.09), rgba(255.0, 255.0, 255.0, 0.0)]
    )
    canvas.strokePath(path: cardP, color: withAlpha(accent, 0.34), lineWidth: 1.15, cap: DashLineCap.butt, join: DashLineJoin.round)

    let ax = x + 16.0
    let ay = y + 18.0
    let asz = 56.0
    if s.media.hasAlbumArt {
        canvas.drawImage(name: "__media_album_art", cx: ax + asz * 0.5, cy: ay + asz * 0.5, width: asz, height: asz, anchorX: 0.5, anchorY: 0.5, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: 0.96, additive: false)
    } else {
        let cp = DashPath()
        cp.addRoundedRect(DashRect(x: ax, y: ay, width: asz, height: asz), 11.0)
        canvas.fillPath(path: cp, color: rgba(24.0, 28.0, 44.0, 0.94))
        canvas.drawRadialGlow(cx: ax + asz * 0.5, cy: ay + asz * 0.45, radius: 22.0, innerColor: withAlpha(accent, 0.78), outerColor: withAlpha(accent, 0.0))
        canvas.drawText(text: "♫", x: ax + asz * 0.5, y: ay + asz * 0.5, size: 22.0, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.95), align: DashTextAlign.center)
    }

    let tx = ax + asz + 14.0
    let topSong = strLen(s.media.album) > 0 ? s.media.album : (strLen(s.media.artist) > 0 ? s.media.artist : "Now Playing")
    canvas.drawText(text: topSong, x: tx, y: ay + 14.0, size: 13.5, weight: DashFontWeight.semibold, color: rgba(186.0, 204.0, 228.0, 0.88), align: DashTextAlign.left)

    let lyricLine = s.media.title
    let lyricSz = strLen(lyricLine) > 15 ? 19.5 : 23.0
    canvas.drawText(text: lyricLine, x: tx, y: ay + 45.0, size: lyricSz, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.98), align: DashTextAlign.left, glowColor: withAlpha(accent, 0.42))

    let progY = y + h - 20.0
    let progW = w - 32.0
    let progBg = DashPath()
    progBg.addRoundedRect(DashRect(x: x + 16.0, y: progY, width: progW, height: 3.5), 1.8)
    canvas.fillPath(path: progBg, color: rgba(130.0, 152.0, 180.0, 0.28))
    let prog = dClamp(s.media.progress, 0.0, 1.0)
    let fillW = dMax(6.0, progW * prog)
    let progFg = DashPath()
    progFg.addRoundedRect(DashRect(x: x + 16.0, y: progY, width: fillW, height: 3.5), 1.8)
    canvas.fillPath(path: progFg, color: accent)

    var bi = 0
    while bi < 5 {
        let bh = 4.0 + 12.0 * (0.5 + 0.5 * dSin(t * 5.6 + toDouble(bi) * 1.15))
        let bp = DashPath()
        bp.addRoundedRect(DashRect(x: x + w - 46.0 + toDouble(bi) * 6.2, y: ay + 14.0 - bh * 0.5, width: 3.0, height: bh), 1.5)
        canvas.fillPath(path: bp, color: withAlpha(accent, 0.92))
        bi = bi + 1
    }
}

public func drawAE5iChromaShiftTheme(canvas: DashCanvas, powerFX: PowerFXState, reactiveFX: ReactiveThemeState, s: TelemetrySnapshot) {
    let ctx = beginReactiveThemeFrame(themeKey: "ae5i_chroma_shift", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let w = canvas.screen.width
    let h = canvas.screen.height
    let is600 = (h / dMax(1.0, w)) > 0.52
    let vh = is600 ? 600.0 : 480.0
    let extraY = vh - 480.0

    canvas.save()
    canvas.clipOutKeepouts()
    // Isotropic 1:1 logical coordinate space on both 1024x480 and 1024x600 (zero vertical stretching!)
    canvas.scale(sx: w / 1024.0, sy: h / vh)

    let mode = acsModeFromGear(ctx.effectiveGear)
    let accent = acsAccentColor(mode)
    let mint = rgba(52.0, 245.0, 184.0)
    let spd = dMax(0.0, s.speedKmh)
    let maxScale = dMax(40.0, s.maxScaleKmh)
    let spdFrac = dClamp(spd / maxScale, 0.0, 1.0)
    let pwrW = s.vehiclePowerWatts ?? 0.0
    let isRegen = pwrW < -40.0
    let regenFrac = isRegen ? dClamp(dAbs(pwrW) / 2800.0, 0.0, 1.0) : 0.0
    let uiCol = isRegen ? mint : accent
    let t = ctx.now
    let gridP = ctx.fx.neonGridPhase
    let clockStr = snapshotClockText(s)
    let wk = s.weather.weatherKind

    // 1. SPEED x GEAR DUAL-DRIVEN 3-CAMERA SELECTION
    var cam = 2
    if mode == -1 {
        cam = 1
    } else if mode == -2 || mode == 0 {
        cam = 2
    } else if spd >= 1.5 {
        cam = (mode == 4) ? 1 : 0
    } else {
        cam = 2
    }

    var bgBase = "vf_3"
    if cam == 2 {
        if mode == -2 { bgBase = "vf_p" }
        else if mode == 0 { bgBase = "vf_h" }
        else if mode == 1 { bgBase = "vf_1" }
        else if mode == 2 { bgBase = "vf_2" }
        else if mode == 4 { bgBase = "vf_s" }
        else { bgBase = "vf_3" }
    } else if cam == 0 {
        if mode == 1 { bgBase = "rp_1" }
        else if mode == 2 { bgBase = "rp_2" }
        else { bgBase = "rp_3" }
    } else {
        bgBase = (mode == -1) ? "mt_r" : "mt_s"
    }
    let bgName = is600 ? "\(bgBase)_600" : bgBase

    let vibY = (spd > 4.0 && cam != 2) ? (dSin(t * 46.0) * dMin(0.85, spd / 95.0)) : 0.0

    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: vh), color: rgba(3.0, 5.0, 9.0))
    canvas.drawImage(name: bgName, cx: 512.0, cy: vh * 0.5 + vibY, width: 1024.0, height: vh, anchorX: 0.5, anchorY: 0.5, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: 1.0, additive: false)

    // 2. CAMERA-SPECIFIC 60 FPS REAL-BIKE DYNAMICS (exact native 480 & 600 coordinates!)
    if cam == 0 {
        let spdNorm = dClamp(spd / 72.0, 0.0, 1.0)
        let roadBaseY = is600 ? 524.0 : 446.0
        var li = 0
        while li < 16 {
            let laneY = roadBaseY + toDouble(li % 6) * (is600 ? 11.0 : 7.6)
            let segW = 62.0 + toDouble((li * 37) % 120) + spdNorm * 88.0
            let u = acsFrac(gridP * (1.0 + toDouble(li % 3) * 0.25) + toDouble(li) * 0.173)
            let lx = -140.0 + u * 1280.0
            let lCol = (li % 3 == 0) ? withAlpha(accent, 0.26 * spdNorm) : rgba(210.0, 226.0, 246.0, 0.18 * spdNorm)
            canvas.drawLine(x1: lx, y1: laneY, x2: lx + segW, y2: laneY, color: lCol, width: (li % 2 == 0) ? 1.8 : 1.1, cap: DashLineCap.round)
            li = li + 1
        }
        if spd > 26.0 {
            let wA = dClamp((spd - 26.0) / 46.0, 0.0, 1.0) * 0.24
            var wi = 0
            while wi < 3 {
                let wy = (is600 ? 56.0 : 0.0) + ((wi == 0) ? 186.0 : ((wi == 1) ? 236.0 : 288.0))
                let bx = (wi == 0) ? 120.0 : ((wi == 1) ? 550.0 : 510.0)
                let sx = bx + acsFrac(gridP * 1.4 + toDouble(wi) * 0.37) * 320.0
                canvas.drawLine(x1: sx, y1: wy, x2: sx + 145.0, y2: wy, color: withAlpha(accent, wA), width: 1.4, cap: DashLineCap.round)
                wi = wi + 1
            }
        }
        let wheelAngleRad = -gridP * 4.0 * acsPi
        let rearX = is600 ? 588.0 : 585.0
        let frontX = is600 ? 128.0 : 143.0
        let wheelY = is600 ? 459.0 : 393.0
        let rRim = is600 ? 52.0 : 50.0
        let rTire = is600 ? 77.0 : 74.0
        acsDrawSpinningWheel(canvas: canvas, cx: rearX, cy: wheelY + vibY, rRim: rRim, rTire: rTire, angleRad: wheelAngleRad, spd: spd, accent: accent, isRear: true)
        acsDrawSpinningWheel(canvas: canvas, cx: frontX, cy: wheelY + vibY, rRim: rRim, rTire: rTire, angleRad: wheelAngleRad, spd: spd, accent: accent, isRear: false)

        canvas.drawRadialGlow(cx: is600 ? 106.0 : 122.0, cy: is600 ? 300.0 + vibY : 244.0 + vibY, radius: 74.0, innerColor: rgba(235.0, 248.0, 255.0, 0.28), outerColor: rgba(235.0, 248.0, 255.0, 0.0))
        let tailR = isRegen ? 86.0 : 34.0
        let tailA = isRegen ? dClamp(0.68 + regenFrac * 0.30, 0.0, 0.96) : 0.26
        canvas.drawRadialGlow(cx: is600 ? 608.0 : 604.0, cy: is600 ? 294.0 + vibY : 234.0 + vibY, radius: tailR, innerColor: rgba(255.0, 36.0, 62.0, tailA), outerColor: rgba(255.0, 12.0, 36.0, 0.0))
    } else if cam == 1 {
        let spdNorm = dClamp(spd / 72.0, 0.0, 1.0)
        let vx = is600 ? 853.0 : 839.0
        let vy = is600 ? 283.0 : 228.0
        if spd > 1.0 {
            var hi = 0
            while hi < 18 {
                let u = acsFrac(gridP + toDouble(hi) * 0.143)
                let z = u * u * (is600 ? 295.0 : 235.0)
                let laneAng = -((toDouble(hi % 5) - 2.0) * 0.24 + 0.14)
                let x1 = vx + dSin(laneAng) * z * 2.1
                let y1 = vy + z * 0.95
                let x2 = vx + dSin(laneAng) * (z + 24.0 + u * 54.0) * 2.1
                let y2 = vy + (z + 24.0 + u * 54.0) * 0.95
                if y1 > (vy + 8.0) && x1 > 480.0 {
                    let hCol = (hi % 3 == 0) ? withAlpha(accent, 0.30 * u * spdNorm) : rgba(224.0, 238.0, 255.0, 0.24 * u * spdNorm)
                    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: hCol, width: 1.2 + u * 2.2, cap: DashLineCap.round)
                }
                hi = hi + 1
            }
            let rotA = -gridP * 4.0 * acsPi
            let rotX = is600 ? 254.0 : 262.0
            let rotY = is600 ? 483.0 : 420.0
            var ki = 0
            while ki < 5 {
                let deg = (rotA + toDouble(ki) * (2.0 * acsPi / 5.0)) * 180.0 / acsPi
                canvas.drawArc(cx: rotX, cy: rotY + vibY, radius: is600 ? 27.5 : 26.0, startDeg: deg - 12.0, endDeg: deg + 12.0, color: rgba(220.0, 236.0, 255.0, 0.28 * spdNorm), lineWidth: 2.0, cap: DashLineCap.round)
                ki = ki + 1
            }
            var ti = 0
            while ti < 5 {
                let ty = (is600 ? 434.0 : 376.0) + acsFrac(gridP * 2.0 + toDouble(ti) * 0.2) * (is600 ? 104.0 : 92.0) + vibY
                canvas.drawLine(x1: is600 ? 194.0 : 204.0, y1: ty, x2: is600 ? 268.0 : 274.0, y2: ty + 4.0, color: rgba(196.0, 214.0, 238.0, 0.14 * spdNorm), width: 1.8, cap: DashLineCap.round)
                ti = ti + 1
            }
        }

        // LIVE SYNCED 6.2-INCH MINI TFT DASHBOARD RECURSION
        let mX = is600 ? 386.0 : 392.0
        let mY = (is600 ? 114.5 : 66.0) + vibY
        let mW = is600 ? 44.0 : 42.0
        let mH = is600 ? 22.0 : 21.0
        let mCx = mX + mW * 0.5
        let mCy = mY + mH * 0.5
        canvas.drawRadialGlow(cx: mCx, cy: mCy, radius: 36.0, innerColor: withAlpha(accent, 0.48), outerColor: withAlpha(accent, 0.0))
        let miniBox = DashPath()
        miniBox.addRoundedRect(DashRect(x: mX, y: mY, width: mW, height: mH), 3.0)
        canvas.fillPath(path: miniBox, color: rgba(6.0, 10.0, 18.0, 0.86))
        canvas.strokePath(path: miniBox, color: withAlpha(accent, 0.88), lineWidth: 1.0, cap: DashLineCap.butt, join: DashLineJoin.round)
        canvas.fillRect(rect: DashRect(x: mX + 4.0, y: mY + mH - 5.5, width: mW - 8.0, height: 2.2), color: rgba(255.0, 255.0, 255.0, 0.16))
        canvas.fillRect(rect: DashRect(x: mX + 4.0, y: mY + mH - 5.5, width: dMax(2.0, (mW - 8.0) * spdFrac), height: 2.2), color: uiCol)
        canvas.drawText(text: "\(roundInt(spd))", x: mCx, y: mY + mH * 0.42, size: is600 ? 11.0 : 10.5, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.center, monoDigits: true)

        // BRAKE / REGEN / REVERSE CRIMSON TAILLIGHT BLAST
        let tlX = is600 ? 219.0 : 230.0
        let tlY = (is600 ? 237.5 : 184.0) + vibY
        let brakeHot = isRegen || mode == -1
        let tRad = brakeHot ? 156.0 : 68.0
        let tAlpha = brakeHot ? (mode == -1 ? 0.78 : dClamp(0.70 + regenFrac * 0.28, 0.0, 0.96)) : 0.28
        canvas.drawRadialGlow(cx: tlX, cy: tlY, radius: tRad, innerColor: rgba(255.0, 42.0, 68.0, tAlpha), outerColor: rgba(220.0, 0.0, 32.0, 0.0))
        if brakeHot {
            canvas.drawLine(x1: tlX - 45.0, y1: tlY - 3.0, x2: tlX + 45.0, y2: tlY - 1.0, color: rgba(255.0, 232.0, 238.0, 0.94), width: 3.8, cap: DashLineCap.round)
            canvas.drawRadialGlow(cx: is600 ? 290.0 : 298.0, cy: vh - 36.0, radius: 120.0, innerColor: rgba(255.0, 24.0, 52.0, 0.36 * tAlpha), outerColor: rgba(255.0, 10.0, 32.0, 0.0))
        }
    } else {
        // CYBER V-FACE (0 km/h / Park / Hold / Red-Light Standby: Breathing V-DRL + Chin Projector + Underglow)
        let pulse = 0.36 + 0.64 * (0.5 + 0.5 * dSin(t * 2.4))
        let vPath = DashPath()
        if is600 {
            vPath.moveTo(437.0, 183.0)
            vPath.lineTo(466.0, 244.0)
            vPath.lineTo(512.0, 265.0)
            vPath.lineTo(558.0, 244.0)
            vPath.lineTo(587.0, 183.0)
        } else {
            vPath.moveTo(440.0, 128.0)
            vPath.lineTo(468.0, 186.0)
            vPath.lineTo(512.0, 206.0)
            vPath.lineTo(556.0, 186.0)
            vPath.lineTo(584.0, 128.0)
        }
        canvas.strokePath(path: vPath, color: rgba(220.0, 246.0, 255.0, 0.32 * pulse), lineWidth: 8.5 * pulse + 3.0, cap: DashLineCap.round, join: DashLineJoin.round)
        canvas.drawRadialGlow(cx: 512.0, cy: is600 ? 308.0 : 248.0, radius: 60.0 + 16.0 * pulse, innerColor: rgba(240.0, 250.0, 255.0, 0.44 * pulse), outerColor: withAlpha(accent, 0.0))
        canvas.drawRadialGlow(cx: 512.0, cy: is600 ? 520.0 : 444.0, radius: 155.0, innerColor: withAlpha(accent, 0.22 * pulse), outerColor: withAlpha(accent, 0.0))
    }

    // 3. LIVE WEATHER OVERLAY
    if wk == 4 || wk == 5 {
        var ri = 0
        while ri < 74 {
            let rx = acsFrac(toDouble(ri) * 0.3278 - t * (0.20 + spd * 0.004)) * 1080.0 - 28.0
            let ry = acsFrac(toDouble(ri) * 0.1744 + t * (0.86 + toDouble(ri % 5) * 0.06)) * (vh + 16.0) - 16.0
            canvas.drawLine(x1: rx, y1: ry, x2: rx - 7.5, y2: ry + 16.0, color: rgba(196.0, 226.0, 255.0, 0.36), width: 0.95, cap: DashLineCap.round)
            ri = ri + 1
        }
        if wk == 5 {
            let p = dMax(0.0, dCos(t * 1.45))
            let fl = p * p * p * p * p * p * p * p
            if fl > 0.05 {
                canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: vh), color: rgba(180.0, 210.0, 255.0, 0.20 * fl))
            }
        }
    }

    // 4. RIGHT CONTRAST SCRIM
    if cam != 2 {
        canvas.fillLinearGradient(
            rect: DashRect(x: 600.0, y: 0.0, width: 424.0, height: vh),
            x1: 600.0, y1: 0.0, x2: 1024.0, y2: 0.0,
            colors: [rgba(4.0, 7.0, 13.0, 0.0), rgba(4.0, 7.0, 13.0, 0.42), rgba(4.0, 7.0, 13.0, 0.84)]
        )
    }

    // 5. TOP STATUS BAR (anchored to top edge)
    let topY = is600 ? 34.0 : 30.0
    canvas.drawText(text: "ZEEHO", x: 30.0, y: topY, size: 19.5, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, 0.95), align: DashTextAlign.left, skew: 0.18, kern: 1.5)
    canvas.drawText(text: "AE5i", x: 108.0, y: topY, size: 19.5, weight: DashFontWeight.heavy, color: accent, align: DashTextAlign.left, skew: 0.18, kern: 1.0)

    let chipP = DashPath()
    chipP.addRoundedRect(DashRect(x: 164.0, y: topY - 13.0, width: 206.0, height: 26.0), 13.0)
    canvas.fillPath(path: chipP, color: withAlpha(accent, 0.15))
    canvas.strokePath(path: chipP, color: withAlpha(accent, 0.56), lineWidth: 1.0, cap: DashLineCap.butt, join: DashLineJoin.round)
    canvas.fillCircle(cx: 179.0, cy: topY, radius: 5.0, color: accent)
    canvas.drawText(text: acsPaintLabel(mode), x: 191.0, y: topY + 0.5, size: 11.5, weight: DashFontWeight.semibold, color: rgba(235.0, 244.0, 255.0, 0.94), align: DashTextAlign.left)

    var topMeta = clockStr
    if s.weather.hasData {
        if let tc = s.weather.temperatureC {
            topMeta = "\(clockStr)  ·  \(roundInt(tc))°C"
        }
    }
    canvas.drawText(text: topMeta, x: 930.0, y: topY - 1.0, size: 17.5, weight: DashFontWeight.bold, color: rgba(238.0, 245.0, 255.0, 0.94), align: DashTextAlign.right, monoDigits: true)
    canvas.fillCircle(cx: 950.0, cy: topY - 1.0, radius: 3.4, color: s.bleConnected ? mint : rgba(120.0, 136.0, 158.0, 0.48))
    canvas.fillCircle(cx: 966.0, cy: topY - 1.0, radius: 3.4, color: s.dashboardConnected ? rgba(91.0, 198.0, 255.0) : rgba(120.0, 136.0, 158.0, 0.48))
    canvas.fillCircle(cx: 982.0, cy: topY - 1.0, radius: 3.4, color: s.hasGPSFix ? rgba(250.0, 204.0, 21.0) : rgba(120.0, 136.0, 158.0, 0.48))

    canvas.drawText(text: "Wayne feat. Gemini Neon", x: 986.0, y: topY + 23.0, size: 12.5, weight: DashFontWeight.semibold, color: withAlpha(uiCol, 0.84), align: DashTextAlign.right)

    // 6. LEFT ZONE: LYRIC CARD OR V-FACE STUDIO TELEMETRY
    let musicActive = (s.media.isPlaying && strLen(s.media.title) > 0) || (ctx.fx.mediaMix > 0.12 && strLen(s.media.title) > 0)
    let bat = ctx.battery
    var voltStr = "-- V"
    if let vv = bat.voltageVolts { voltStr = "\(fmt1(vv)) V" }
    var rangeStr = "-- km"
    if let rk = s.vehicleRangeKm { rangeStr = "\(roundInt(rk)) km" }
    let kwVal = isRegen ? "-\(fmt1(dAbs(pwrW) / 1000.0)) kW" : "+\(fmt1(dMax(0.0, pwrW) / 1000.0)) kW"

    if musicActive {
        if cam == 2 {
            let lyrY = is600 ? 116.0 : 82.0
            let lyrH = is600 ? 364.0 : 308.0
            let lp = DashPath()
            lp.addRoundedRect(DashRect(x: 26.0, y: lyrY, width: 308.0, height: lyrH), 20.0)
            canvas.fillPath(path: lp, color: rgba(8.0, 12.0, 22.0, 0.66))
            canvas.strokePath(path: lp, color: withAlpha(uiCol, 0.34), lineWidth: 1.2, cap: DashLineCap.butt, join: DashLineJoin.round)

            if s.media.hasAlbumArt {
                canvas.drawImage(name: "__media_album_art", cx: 76.0, cy: lyrY + 50.0, width: 64.0, height: 64.0, anchorX: 0.5, anchorY: 0.5, rotationDeg: 0.0, scaleX: 1.0, scaleY: 1.0, alpha: 0.96, additive: false)
            } else {
                let ap = DashPath()
                ap.addRoundedRect(DashRect(x: 44.0, y: lyrY + 18.0, width: 64.0, height: 64.0), 12.0)
                canvas.fillPath(path: ap, color: rgba(24.0, 30.0, 46.0, 0.92))
                canvas.drawRadialGlow(cx: 76.0, cy: lyrY + 48.0, radius: 22.0, innerColor: withAlpha(uiCol, 0.80), outerColor: withAlpha(uiCol, 0.0))
                canvas.drawText(text: "♫", x: 76.0, y: lyrY + 50.0, size: 24.0, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.95), align: DashTextAlign.center)
            }

            let songHdr = strLen(s.media.album) > 0 ? s.media.album : "Now Playing"
            let artSub = strLen(s.media.artist) > 0 ? s.media.artist : "AVRCP LYRICS"
            canvas.drawText(text: songHdr, x: 122.0, y: lyrY + 36.0, size: 17.5, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.95), align: DashTextAlign.left)
            canvas.drawText(text: artSub, x: 122.0, y: lyrY + 64.0, size: 12.5, weight: DashFontWeight.semibold, color: withAlpha(uiCol, 0.90), align: DashTextAlign.left)

            let lyr = s.media.title
            let lyrSz = strLen(lyr) > 13 ? 21.5 : 26.0
            canvas.drawText(text: lyr, x: 44.0, y: lyrY + (is600 ? 168.0 : 144.0), size: lyrSz, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.98), align: DashTextAlign.left, glowColor: withAlpha(uiCol, 0.45))

            let eqBase = lyrY + lyrH - 56.0
            var ei = 0
            while ei < 14 {
                let eh = 6.0 + 28.0 * (0.5 + 0.5 * dSin(t * 6.0 + toDouble(ei) * 0.72)) * (0.45 + 0.55 * dCos(toDouble(ei) * 0.35))
                let ep = DashPath()
                ep.addRoundedRect(DashRect(x: 44.0 + toDouble(ei) * 19.2, y: eqBase - eh, width: 12.0, height: eh), 3.0)
                canvas.fillPath(path: ep, color: withAlpha(uiCol, 0.42 + toDouble(ei) * 0.038))
                ei = ei + 1
            }

            let pbY = lyrY + lyrH - 36.0
            let pb = DashPath()
            pb.addRoundedRect(DashRect(x: 44.0, y: pbY, width: 272.0, height: 4.0), 2.0)
            canvas.fillPath(path: pb, color: rgba(130.0, 152.0, 180.0, 0.30))
            let pr = dClamp(s.media.progress, 0.0, 1.0)
            let pf = DashPath()
            pf.addRoundedRect(DashRect(x: 44.0, y: pbY, width: dMax(8.0, 272.0 * pr), height: 4.0), 2.0)
            canvas.fillPath(path: pf, color: uiCol)
            if s.media.durationSec > 1.0 {
                canvas.drawText(text: acsFmtMMSS(s.media.durationSec * pr), x: 44.0, y: pbY + 20.0, size: 12.0, weight: DashFontWeight.semibold, color: rgba(215.0, 228.0, 245.0, 0.85), align: DashTextAlign.left, monoDigits: true)
                canvas.drawText(text: acsFmtMMSS(s.media.durationSec), x: 316.0, y: pbY + 20.0, size: 12.0, weight: DashFontWeight.semibold, color: rgba(155.0, 174.0, 200.0, 0.78), align: DashTextAlign.right, monoDigits: true)
            }
        } else if cam == 0 {
            acsDrawCompactLyricBanner(canvas: canvas, x: 24.0, y: is600 ? 74.0 : 66.0, w: 432.0, h: is600 ? 124.0 : 112.0, accent: uiCol, s: s, t: t)
        } else {
            acsDrawCompactLyricBanner(canvas: canvas, x: 24.0, y: vh - (is600 ? 142.0 : 132.0), w: 460.0, h: is600 ? 122.0 : 112.0, accent: uiCol, s: s, t: t)
        }
    } else if cam == 2 {
        let cardX = 28.0
        let cardW = 294.0
        let cardH = is600 ? 112.0 : 92.0
        let cardGap = is600 ? 22.0 : 16.0
        let y1 = is600 ? 116.0 : 94.0
        let y2 = y1 + cardH + cardGap
        let y3 = y2 + cardH + cardGap

        let c1 = DashPath()
        c1.addRoundedRect(DashRect(x: cardX, y: y1, width: cardW, height: cardH), 16.0)
        canvas.fillPath(path: c1, color: rgba(255.0, 255.0, 255.0, 0.045))
        canvas.strokePath(path: c1, color: rgba(255.0, 255.0, 255.0, 0.10), lineWidth: 1.0, cap: DashLineCap.butt, join: DashLineJoin.round)
        canvas.drawText(text: isRegen ? "动能回收 REGEN" : "实时功率 · 峰值", x: cardX + 18.0, y: y1 + 24.0, size: 12.5, weight: DashFontWeight.semibold, color: rgba(142.0, 158.0, 184.0, 0.90), align: DashTextAlign.left)
        canvas.drawText(text: "\(kwVal)  ·  MAX \(fmt1(dMax(0.0, s.peakPowerWatts) / 1000.0))k", x: cardX + 18.0, y: y1 + cardH * 0.58, size: is600 ? 21.5 : 20.0, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.left, monoDigits: true)
        let pBarBg = DashPath()
        pBarBg.addRoundedRect(DashRect(x: cardX + 18.0, y: y1 + cardH - 18.0, width: cardW - 36.0, height: 5.5), 2.8)
        canvas.fillPath(path: pBarBg, color: rgba(255.0, 255.0, 255.0, 0.10))
        let pRatio = isRegen ? regenFrac : dClamp(dMax(0.0, pwrW) / 9000.0, 0.0, 1.0)
        if pRatio > 0.01 {
            let pBarFg = DashPath()
            pBarFg.addRoundedRect(DashRect(x: cardX + 18.0, y: y1 + cardH - 18.0, width: dMax(8.0, (cardW - 36.0) * pRatio), height: 5.5), 2.8)
            canvas.fillPath(path: pBarFg, color: uiCol)
        }

        let c2 = DashPath()
        c2.addRoundedRect(DashRect(x: cardX, y: y2, width: cardW, height: cardH), 16.0)
        canvas.fillPath(path: c2, color: rgba(255.0, 255.0, 255.0, 0.045))
        canvas.strokePath(path: c2, color: rgba(255.0, 255.0, 255.0, 0.10), lineWidth: 1.0, cap: DashLineCap.butt, join: DashLineJoin.round)
        canvas.drawText(text: "电池状态 · BMS", x: cardX + 18.0, y: y2 + 24.0, size: 12.5, weight: DashFontWeight.semibold, color: rgba(142.0, 158.0, 184.0, 0.90), align: DashTextAlign.left)
        canvas.drawText(text: "\(bat.percentText)  ·  \(voltStr)", x: cardX + 18.0, y: y2 + cardH * 0.58, size: is600 ? 23.5 : 22.0, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.left, monoDigits: true)
        let sBarBg = DashPath()
        sBarBg.addRoundedRect(DashRect(x: cardX + 18.0, y: y2 + cardH - 18.0, width: cardW - 36.0, height: 5.5), 2.8)
        canvas.fillPath(path: sBarBg, color: rgba(255.0, 255.0, 255.0, 0.10))
        let socRatio = dClamp(toDouble(bat.percent ?? 80) / 100.0, 0.0, 1.0)
        let sBarFg = DashPath()
        sBarFg.addRoundedRect(DashRect(x: cardX + 18.0, y: y2 + cardH - 18.0, width: dMax(8.0, (cardW - 36.0) * socRatio), height: 5.5), 2.8)
        canvas.fillPath(path: sBarFg, color: (bat.percent ?? 80) < 20 ? rgba(255.0, 77.0, 109.0) : mint)

        let c3 = DashPath()
        c3.addRoundedRect(DashRect(x: cardX, y: y3, width: cardW, height: cardH), 16.0)
        canvas.fillPath(path: c3, color: rgba(255.0, 255.0, 255.0, 0.045))
        canvas.strokePath(path: c3, color: withAlpha(accent, 0.44), lineWidth: 1.1, cap: DashLineCap.butt, join: DashLineJoin.round)
        canvas.drawText(text: "V-FACE STANDBY · 0 KM/H", x: cardX + 18.0, y: y3 + 24.0, size: 12.0, weight: DashFontWeight.bold, color: withAlpha(accent, 0.92), align: DashTextAlign.left, kern: 1.2)
        canvas.drawText(text: acsPaintLabel(mode), x: cardX + 18.0, y: y3 + cardH * 0.56, size: is600 ? 19.5 : 18.5, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.96), align: DashTextAlign.left)
        canvas.drawText(text: "极速 \(roundInt(s.maxSpeedKmh)) km/h  ·  单次 \(fmt1(s.displayedTripDistanceKm)) km", x: cardX + 18.0, y: y3 + cardH - 18.0, size: 12.5, weight: DashFontWeight.medium, color: rgba(168.0, 186.0, 210.0, 0.84), align: DashTextAlign.left, monoDigits: true)
    }

    // 7. RIGHT-LOCKED GIANT HERO SPEED & TELEMETRY (adapts naturally across 480 & 600!)
    let rightX = 988.0
    let barW = 296.0
    let barX0 = rightX - barW
    let spdInt = roundInt(spd)
    let spdSize = is600 ? (spdInt >= 100 ? 128.0 : 152.0) : (spdInt >= 100 ? 116.0 : 138.0)
    let spdY = 158.0 + extraY * 0.36
    canvas.drawText(
        text: "\(spdInt)",
        x: rightX - 6.0,
        y: spdY,
        size: spdSize,
        weight: DashFontWeight.heavy,
        color: rgba(255.0, 255.0, 255.0, 0.98),
        align: DashTextAlign.right,
        monoDigits: true,
        glowColor: withAlpha(uiCol, spd >= 40.0 ? 0.62 : 0.36),
        skew: 0.16
    )

    let pillY = spdY + (is600 ? 74.0 : 64.0)
    let gearPill = DashPath()
    gearPill.addRoundedRect(DashRect(x: rightX - 208.0, y: pillY, width: 132.0, height: 30.0), 15.0)
    canvas.fillPath(path: gearPill, color: withAlpha(uiCol, 0.22))
    canvas.strokePath(path: gearPill, color: uiCol, lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.round)
    canvas.drawText(text: "\(acsGearCode(mode)) · \(acsGearTag(mode))", x: rightX - 142.0, y: pillY + 15.5, size: 14.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, 0.98), align: DashTextAlign.center)
    canvas.drawText(text: "KM/H", x: rightX - 4.0, y: pillY + 16.0, size: 16.5, weight: DashFontWeight.bold, color: rgba(184.0, 200.0, 224.0, 0.88), align: DashTextAlign.right, skew: 0.12)

    let by = pillY + (is600 ? 54.0 : 50.0)
    let bgBar = DashPath()
    bgBar.addRoundedRect(DashRect(x: barX0, y: by, width: barW, height: 10.0), 5.0)
    canvas.fillPath(path: bgBar, color: rgba(255.0, 255.0, 255.0, 0.12))
    if spdFrac > 0.005 {
        let fw = dMax(10.0, barW * spdFrac)
        canvas.fillLinearGradient(
            rect: DashRect(x: barX0, y: by, width: fw, height: 10.0),
            x1: barX0, y1: by, x2: barX0 + fw, y2: by,
            colors: [withAlpha(uiCol, 0.70), rgba(255.0, 255.0, 255.0, 0.96)]
        )
        canvas.drawRadialGlow(cx: barX0 + fw, cy: by + 5.0, radius: 14.0, innerColor: rgba(255.0, 255.0, 255.0, 0.88), outerColor: withAlpha(uiCol, 0.0))
    }
    canvas.drawText(text: "0", x: barX0, y: by + 23.0, size: 11.5, weight: DashFontWeight.semibold, color: rgba(158.0, 174.0, 198.0, 0.82), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: "\(roundInt(maxScale * 0.5))", x: barX0 + barW * 0.5, y: by + 23.0, size: 11.5, weight: DashFontWeight.semibold, color: rgba(158.0, 174.0, 198.0, 0.82), align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: "\(roundInt(maxScale))", x: rightX, y: by + 23.0, size: 11.5, weight: DashFontWeight.semibold, color: rgba(158.0, 174.0, 198.0, 0.82), align: DashTextAlign.right, monoDigits: true)

    let py = by + (is600 ? 48.0 : 42.0)
    let pBg = DashPath()
    pBg.addRoundedRect(DashRect(x: barX0, y: py, width: barW, height: 6.0), 3.0)
    canvas.fillPath(path: pBg, color: rgba(255.0, 255.0, 255.0, 0.09))
    let pBarFrac = isRegen ? regenFrac : dClamp(dMax(0.0, pwrW) / 9000.0, 0.0, 1.0)
    if pBarFrac > 0.01 {
        let pFg = DashPath()
        pFg.addRoundedRect(DashRect(x: barX0, y: py, width: dMax(6.0, barW * pBarFrac), height: 6.0), 3.0)
        canvas.fillPath(path: pFg, color: uiCol)
    }
    canvas.drawText(text: isRegen ? "REGEN \(kwVal)" : "POWER \(kwVal)", x: barX0, y: py + 20.0, size: 12.5, weight: DashFontWeight.bold, color: isRegen ? mint : rgba(206.0, 218.0, 236.0, 0.88), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: "单次 \(fmt1(s.displayedTripDistanceKm)) km", x: rightX, y: py + 20.0, size: 12.5, weight: DashFontWeight.semibold, color: rgba(164.0, 180.0, 204.0, 0.84), align: DashTextAlign.right, monoDigits: true)

    // Bottom-anchored 2x2 Frosted Telemetry Capsule
    let dockH = is600 ? 122.0 : 108.0
    let dockY = vh - dockH - (is600 ? 22.0 : 18.0)
    let dockP = DashPath()
    dockP.addRoundedRect(DashRect(x: barX0, y: dockY, width: barW, height: dockH), 16.0)
    canvas.fillPath(path: dockP, color: rgba(9.0, 14.0, 24.0, 0.68))
    canvas.strokePath(path: dockP, color: rgba(255.0, 255.0, 255.0, 0.12), lineWidth: 1.0, cap: DashLineCap.butt, join: DashLineJoin.round)
    canvas.drawLine(x1: barX0 + 14.0, y1: dockY + dockH * 0.5, x2: rightX - 14.0, y2: dockY + dockH * 0.5, color: rgba(255.0, 255.0, 255.0, 0.08), width: 1.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: barX0 + barW * 0.5, y1: dockY + 12.0, x2: barX0 + barW * 0.5, y2: dockY + dockH - 12.0, color: rgba(255.0, 255.0, 255.0, 0.08), width: 1.0, cap: DashLineCap.butt)

    let colL = barX0 + 16.0
    let colR = barX0 + barW * 0.5 + 16.0
    let socCol = (bat.percent ?? 80) < 20 ? rgba(255.0, 82.0, 114.0) : mint
    let row1LblY = dockY + (is600 ? 20.0 : 17.0)
    let row1ValY = dockY + (is600 ? 44.0 : 39.0)
    let row2LblY = dockY + dockH * 0.5 + (is600 ? 19.0 : 16.0)
    let row2ValY = dockY + dockH * 0.5 + (is600 ? 43.0 : 38.0)

    canvas.drawText(text: "电量 SOC", x: colL, y: row1LblY, size: 11.5, weight: DashFontWeight.semibold, color: rgba(142.0, 158.0, 184.0, 0.90), align: DashTextAlign.left)
    canvas.drawText(text: bat.percentText, x: colL, y: row1ValY, size: is600 ? 24.0 : 22.0, weight: DashFontWeight.bold, color: socCol, align: DashTextAlign.left, monoDigits: true)

    canvas.drawText(text: "电压 VOLT", x: colR, y: row1LblY, size: 11.5, weight: DashFontWeight.semibold, color: rgba(142.0, 158.0, 184.0, 0.90), align: DashTextAlign.left)
    canvas.drawText(text: voltStr, x: colR, y: row1ValY, size: is600 ? 24.0 : 22.0, weight: DashFontWeight.bold, color: rgba(242.0, 248.0, 255.0, 0.96), align: DashTextAlign.left, monoDigits: true)

    canvas.drawText(text: "剩余续航", x: colL, y: row2LblY, size: 11.5, weight: DashFontWeight.semibold, color: rgba(142.0, 158.0, 184.0, 0.90), align: DashTextAlign.left)
    canvas.drawText(text: rangeStr, x: colL, y: row2ValY, size: is600 ? 24.0 : 22.0, weight: DashFontWeight.bold, color: rgba(242.0, 248.0, 255.0, 0.96), align: DashTextAlign.left, monoDigits: true)

    canvas.drawText(text: "本趟极速", x: colR, y: row2LblY, size: 11.5, weight: DashFontWeight.semibold, color: rgba(142.0, 158.0, 184.0, 0.90), align: DashTextAlign.left)
    canvas.drawText(text: "\(roundInt(s.maxSpeedKmh)) km/h", x: colR, y: row2ValY, size: is600 ? 22.5 : 21.0, weight: DashFontWeight.bold, color: accent, align: DashTextAlign.left, monoDigits: true)

    // 8. SPORT-ONLY SU7 ULTRA LIGHTNING YELLOW ENTRY CINEMA (1.10s)
    if mode == 4 && ctx.fx.gearShiftElapsedSec < 1.10 {
        let p = dClamp(ctx.fx.gearShiftElapsedSec / 1.10, 0.0, 1.0)
        let fade = (1.0 - p) * (1.0 - p)
        canvas.drawRadialGlow(cx: 512.0, cy: vh * 0.5, radius: 280.0 + p * 260.0, innerColor: rgba(250.0, 204.0, 21.0, 0.40 * fade), outerColor: rgba(250.0, 204.0, 21.0, 0.0))
        canvas.drawText(text: "ULTRA SPORT", x: 512.0, y: vh * 0.47, size: is600 ? 64.0 : 58.0, weight: DashFontWeight.heavy, color: rgba(255.0, 252.0, 224.0, 0.94 * fade), align: DashTextAlign.center, glowColor: rgba(250.0, 204.0, 21.0, 0.88 * fade), skew: 0.16)
    }

    canvas.restore()
}

public func drawAE5iChromaShiftNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }
    let w = canvas.screen.width
    let h = canvas.screen.height
    canvas.save()
    canvas.clipOutKeepouts()
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: 0.0, width: w, height: h * 0.18),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: h * 0.18,
        colors: [rgba(250.0, 204.0, 21.0, 0.28 * mix), rgba(250.0, 204.0, 21.0, 0.0)]
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: h * 0.82, width: w, height: h * 0.18),
        x1: 0.0, y1: h, x2: 0.0, y2: h * 0.82,
        colors: [rgba(30.0, 200.0, 255.0, 0.24 * mix), rgba(30.0, 200.0, 255.0, 0.0)]
    )
    canvas.restore()
}
