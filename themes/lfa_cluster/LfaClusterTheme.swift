// Copyright (c) 2026 RideSafe Wayne & ZEE5Dash Contributors
// LFA 机械滑环 v2.0 — CNC Brushed-Metal Sliding Bezel for ZEEHO AE5i (1024x480)
// Per-Gear Metallic Finishes (ECO Ice-Titanium / STREET Champagne-Gold / ZEEHO SPORT Forged Black-Titanium & Crimson)
// + Sport Entry Cinema + Sliding-Bezel Large-Cover Lyrics + Full Regen & 5-Tier Luminous Arc + Non-Pillar Nitro

import Foundation

// @ninebot-theme
// id: lfa_cluster
// name: LFA 机械滑环
// shortTag: LFA METAL
// subtitle: CNC 拉丝金属滑环 · 分档金属质感 · Sport 进场动画 · 滑环大封面歌词
// author: RideSafe Wayne & ZEE5Dash
// appearance: dark
// brands: all
// screens: all
// tags: mechanical, racing, gear
// entry: drawLfaClusterTheme
// nitroEntry: drawLfaClusterNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let lmDegToRad: Double = 0.017453292519943295
private let lmZeroDeg: Double = 180.0
private let lmRegenMinDeg: Double = 135.0
private let lmMaxMainDeg: Double = 375.0
private let lmMaxOutDeg: Double = 405.0
private let lmRegenMinKW: Double = -1.5
private let lmMaxOutKW: Double = 7.2

private let lmPalette = DashThemePalette(
    isDark: true,
    bgPrimary: rgba(5.0, 6.0, 8.0),
    surfaceFill: rgba(13.0, 16.0, 22.0),
    surfaceStroke: rgba(164.0, 178.0, 198.0, 0.30),
    trackFill: rgba(28.0, 34.0, 46.0),
    textPrimary: rgba(246.0, 249.0, 255.0),
    textSecondary: rgba(192.0, 204.0, 220.0),
    textMuted: rgba(124.0, 138.0, 158.0),
    accentPrimary: rgba(34.0, 232.0, 188.0),
    accentSecondary: rgba(255.0, 176.0, 34.0),
    accentWarn: rgba(255.0, 118.0, 28.0),
    accentDanger: rgba(255.0, 32.0, 62.0),
    accentRegen: rgba(36.0, 226.0, 146.0)
)

// MARK: - Gear Resolution (1 = quiet walk ASSIST, 2 = ECO, 3 = STREET, 4 = ZEEHO SPORT)

private func lmResolveMode(_ ctx: DashThemeContext) -> Int {
    if !ctx.effectiveGear.hasData { return 3 }
    if let raw = ctx.effectiveGear.rawValue {
        if raw == -3 { return -2 } // P / PARK
        if raw == -2 { return 0 }  // H / HILL HOLD
        if raw == -1 { return -1 } // R / REVERSE
        if raw == 0 { return 0 }
        if raw == 1 { return 1 }
        if raw == 2 { return 2 }
        if raw == 3 { return 3 }
        return 4
    }
    let lbl = ctx.effectiveGear.label
    if lbl == "P" { return -2 }
    if lbl == "R" { return -1 }
    if lbl == "H" || lbl == "N" { return 0 }
    if lbl == "1" { return 1 }
    if lbl == "2" { return 2 }
    if lbl == "3" { return 3 }
    if lbl == "4" || lbl == "S" || lbl == "S+" { return 4 }
    return 0
}

private func lmModeAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) } // P / PARK: Forged Slate-Blue
    if mode == 0 { return rgba(56.0, 178.0, 255.0) }   // H / HOLD: Electric Ice-Azure
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }   // ECO: Glacier Ice-Jade
    if mode == 3 { return rgba(255.0, 182.0, 48.0) }   // STREET: Champagne Solar-Amber
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }    // ZEEHO SPORT: Anodized Crimson
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }  // R / REVERSE: Safety Copper-Orange
    return rgba(154.0, 166.0, 182.0)                   // ASSIST (1): Quiet Raw Titanium
}

// Per-gear CNC brushed-metal bezel colors:
// [body, primarySpec, secondarySpec, darkCounter, innerRim, notchColor]
private func lmBezelBody(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(88.0, 102.0, 122.0) }  // P / PARK: Forged Graphite-Titanium
    if mode == 0 { return rgba(98.0, 124.0, 156.0) }   // H / HOLD: Gunmetal Steel-Blue Titanium
    if mode == -1 { return rgba(164.0, 96.0, 52.0) }   // R / REVERSE: Anodized Copper-Titanium
    if mode == 2 { return rgba(118.0, 152.0, 166.0) }  // ECO: Anodized Ice-Titanium Silver
    if mode == 3 { return rgba(160.0, 144.0, 114.0) }  // STREET: Brushed Champagne Titanium Gold
    if mode == 4 { return rgba(82.0, 86.0, 96.0) }     // SPORT: Forged Obsidian Black-Titanium
    return rgba(122.0, 130.0, 144.0)                   // ASSIST: Raw Matte Titanium
}

private func lmBezelSpecPrimary(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(206.0, 222.0, 240.0, 0.86) }
    if mode == 0 { return rgba(218.0, 238.0, 255.0, 0.90) }
    if mode == -1 { return rgba(255.0, 224.0, 182.0, 0.90) }
    if mode == 2 { return rgba(224.0, 248.0, 252.0, 0.90) }
    if mode == 3 { return rgba(252.0, 238.0, 206.0, 0.90) }
    if mode == 4 { return rgba(242.0, 246.0, 254.0, 0.88) }
    return rgba(210.0, 218.0, 230.0, 0.72)
}

private func lmBezelSpecSecondary(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(146.0, 168.0, 196.0, 0.58) }
    if mode == 0 { return rgba(156.0, 194.0, 236.0, 0.62) }
    if mode == -1 { return rgba(232.0, 166.0, 108.0, 0.62) }
    if mode == 2 { return rgba(178.0, 230.0, 236.0, 0.62) }
    if mode == 3 { return rgba(232.0, 206.0, 156.0, 0.62) }
    if mode == 4 { return rgba(188.0, 196.0, 212.0, 0.56) }
    return rgba(174.0, 184.0, 198.0, 0.50)
}

private func lmBezelDarkBand(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(28.0, 34.0, 46.0, 0.88) }
    if mode == 0 { return rgba(30.0, 42.0, 60.0, 0.88) }
    if mode == -1 { return rgba(64.0, 34.0, 16.0, 0.86) }
    if mode == 2 { return rgba(40.0, 62.0, 74.0, 0.82) }
    if mode == 3 { return rgba(68.0, 56.0, 38.0, 0.82) }
    if mode == 4 { return rgba(24.0, 26.0, 34.0, 0.88) }
    return rgba(56.0, 62.0, 74.0, 0.72)
}

private func lmBezelInnerTrim(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0, 0.88) }
    if mode == 0 { return rgba(56.0, 178.0, 255.0, 0.92) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0, 0.94) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0, 0.72) }
    if mode == 3 { return rgba(255.0, 186.0, 56.0, 0.72) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0, 0.94) }
    return rgba(32.0, 38.0, 48.0, 0.90)
}

// MARK: - 5-Tier Progressive Luminous Power Color Engine (-1.5 .. 7.2 kW)

private func lmPowerColor(_ watts: Double, _ mode: Int) -> DashColor {
    if watts < -40.0 {
        let rt = dClamp((-watts) / 1500.0, 0.0, 1.0)
        return mixColor(rgba(28.0, 212.0, 136.0), rgba(62.0, 250.0, 180.0), rt)
    }
    let kw = dMax(0.0, watts / 1000.0)
    if mode == -1 {
        return mixColor(rgba(255.0, 122.0, 28.0), rgba(255.0, 210.0, 112.0), dClamp(kw / 2.2, 0.0, 1.0))
    }
    if mode == 0 {
        return mixColor(rgba(56.0, 178.0, 255.0), rgba(164.0, 224.0, 255.0), dClamp(kw / 2.0, 0.0, 1.0))
    }
    if mode == 1 {
        return mixColor(rgba(154.0, 166.0, 182.0), rgba(210.0, 220.0, 234.0), dClamp(kw / 3.0, 0.0, 1.0))
    }
    if mode == 2 {
        if kw <= 1.2 { return mixColor(rgba(34.0, 232.0, 188.0), rgba(38.0, 212.0, 246.0), kw / 1.2) }
        if kw <= 2.5 { return mixColor(rgba(38.0, 212.0, 246.0), rgba(56.0, 152.0, 255.0), (kw - 1.2) / 1.3) }
        if kw <= 3.8 { return mixColor(rgba(56.0, 152.0, 255.0), rgba(255.0, 188.0, 48.0), (kw - 2.5) / 1.3) }
        if kw <= 5.0 { return mixColor(rgba(255.0, 188.0, 48.0), rgba(255.0, 92.0, 34.0), (kw - 3.8) / 1.2) }
        return mixColor(rgba(255.0, 92.0, 34.0), rgba(255.0, 32.0, 62.0), dClamp((kw - 5.0) / 2.2, 0.0, 1.0))
    }
    if mode == 4 {
        if kw <= 1.2 { return mixColor(rgba(220.0, 230.0, 244.0), rgba(255.0, 214.0, 62.0), kw / 1.2) }
        if kw <= 2.5 { return mixColor(rgba(255.0, 214.0, 62.0), rgba(255.0, 118.0, 26.0), (kw - 1.2) / 1.3) }
        if kw <= 3.8 { return mixColor(rgba(255.0, 118.0, 26.0), rgba(255.0, 32.0, 62.0), (kw - 2.5) / 1.3) }
        if kw <= 5.4 { return mixColor(rgba(255.0, 32.0, 62.0), rgba(255.0, 14.0, 46.0), (kw - 3.8) / 1.6) }
        return mixColor(rgba(255.0, 14.0, 46.0), rgba(255.0, 240.0, 244.0), dClamp((kw - 5.4) / 1.8, 0.0, 1.0))
    }
    // STREET: Classic LFA Luminous 5-Tier (Ice Titanium -> Aurora Cyan -> Amber Gold -> Race Orange -> Crimson)
    if kw <= 1.0 { return mixColor(rgba(164.0, 216.0, 255.0), rgba(56.0, 189.0, 248.0), kw) }
    if kw <= 2.2 { return mixColor(rgba(56.0, 189.0, 248.0), rgba(255.0, 212.0, 62.0), (kw - 1.0) / 1.2) }
    if kw <= 3.4 { return mixColor(rgba(255.0, 212.0, 62.0), rgba(255.0, 162.0, 26.0), (kw - 2.2) / 1.2) }
    if kw <= 4.4 { return mixColor(rgba(255.0, 162.0, 26.0), rgba(255.0, 82.0, 28.0), (kw - 3.4) / 1.0) }
    return mixColor(rgba(255.0, 82.0, 28.0), rgba(255.0, 28.0, 62.0), dClamp((kw - 4.4) / 2.8, 0.0, 1.0))
}

private func lmWattsToDeg(_ watts: Double) -> Double {
    let kw = dClamp(watts / 1000.0, lmRegenMinKW, lmMaxOutKW)
    if kw < 0.0 {
        if kw <= -1.0 { return lmRegenMinDeg + (kw + 1.5) * 36.0 }
        if kw <= -0.5 { return lmRegenMinDeg + 18.0 + (kw + 1.0) * 30.0 }
        return lmRegenMinDeg + 33.0 + (kw + 0.5) * 24.0
    }
    if kw <= 1.0 { return lmZeroDeg + kw * 36.0 }
    if kw <= 2.0 { return lmZeroDeg + 36.0 + (kw - 1.0) * 35.0 }
    if kw <= 3.0 { return lmZeroDeg + 71.0 + (kw - 2.0) * 34.0 }
    if kw <= 4.0 { return lmZeroDeg + 105.0 + (kw - 3.0) * 33.0 }
    if kw <= 5.0 { return lmZeroDeg + 138.0 + (kw - 4.0) * 30.0 }
    if kw <= 6.0 { return lmZeroDeg + 168.0 + (kw - 5.0) * 27.0 }
    return lmZeroDeg + 195.0 + (kw - 6.0) * 25.0
}

private func lmDegToKW(_ deg: Double) -> Double {
    if deg <= lmZeroDeg + 36.0 { return (deg - lmZeroDeg) / 36.0 }
    if deg <= lmZeroDeg + 71.0 { return 1.0 + (deg - lmZeroDeg - 36.0) / 35.0 }
    if deg <= lmZeroDeg + 105.0 { return 2.0 + (deg - lmZeroDeg - 71.0) / 34.0 }
    if deg <= lmZeroDeg + 138.0 { return 3.0 + (deg - lmZeroDeg - 105.0) / 33.0 }
    if deg <= lmZeroDeg + 168.0 { return 4.0 + (deg - lmZeroDeg - 138.0) / 30.0 }
    if deg <= lmMaxMainDeg { return 5.0 + (deg - lmZeroDeg - 168.0) / 27.0 }
    return 6.0 + (deg - lmMaxMainDeg) / 25.0
}

private func lmGToDeg(_ gVal: Double) -> Double {
    let g = dClamp(gVal, -1.0, 1.0)
    if g < 0.0 { return lmZeroDeg + g * 45.0 }
    return lmZeroDeg + g * 225.0
}

private func lmAngleX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos(deg * lmDegToRad)
}

private func lmAngleY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin(deg * lmDegToRad)
}

private func lmNitroColor(_ scheme: NitroColorScheme, _ phase: Double) -> DashColor {
    if scheme.isPrism {
        return nitroPrismColor(hueTurn: dRem(phase * 0.28, 1.0), sat: 0.90, bri: 1.0)
    }
    return scheme.speedGlow
}

private func lmFormatClockMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let mins = sec / 60
    let rem = sec - mins * 60
    return "\(mins):\(fmtInt2(rem))"
}

// MARK: - Main Theme Entry

public func drawLfaClusterTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "lfa_cluster",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let m = ctx.metrics
    let sp = ctx.screen
    let work = stage.workRect

    let mode = lmResolveMode(ctx)
    let isSport = mode == 4
    let modeAccent = lmModeAccent(mode)

    let shiftElapsed = ctx.fx.gearShiftElapsedSec
    let isSportCinema = isSport && ctx.effectiveGear.hasData && shiftElapsed >= 0.0 && shiftElapsed < 1.15
    let isNormalShift = !isSport && mode != 1 && ctx.effectiveGear.hasData && shiftElapsed >= 0.0 && shiftElapsed < 0.40

    let hasPower = ctx.signals.hasPower
    let rawWatts = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let activeWatts = hasPower ? rawWatts : 0.0
    let rawG = dClamp(s.longitudinalG, -1.2, 1.2)
    let smoothWatts = hasPower
        ? ctx.fx.powerDialWattsSmooth + (activeWatts - ctx.fx.powerDialWattsSmooth) * 0.4
        : 0.0
    let smoothG = dClamp(ctx.fx.powerDialGSmooth + (rawG - ctx.fx.powerDialGSmooth) * 0.35, -1.2, 1.2)
    let needleDeg = hasPower ? lmWattsToDeg(smoothWatts) : lmGToDeg(smoothG)
    let livePowerColor = hasPower ? lmPowerColor(smoothWatts, mode) : modeAccent

    // Staggered LFA Awakening (0 km/h parked = pure metallic dial; REVERSE wakes immediately for low-speed backing)
    let easedSpeedKmh = ctx.fx.speedFrac * dMax(25.0, s.maxScaleKmh)
    var awakeMix = dClamp(easedSpeedKmh / 2.5, 0.0, 1.0)
    if mode == -1 { awakeMix = 1.0 }
    awakeMix = dMax(awakeMix, dClamp((ctx.fx.loadOutFrac + ctx.fx.loadRegenFrac) * 3.0, 0.0, 1.0))
    awakeMix = dMax(awakeMix, dClamp(ctx.fx.nitroMix, 0.0, 1.0))
    awakeMix = dMax(awakeMix, dClamp(stage.navMixEase, 0.0, 1.0))
    let awakeDial = smoothstep(dClamp(awakeMix / 0.45, 0.0, 1.0))
    let awakeLeft = smoothstep(dClamp((awakeMix - 0.10) / 0.55, 0.0, 1.0))
    let awakeGuides = smoothstep(dClamp((awakeMix - 0.20) / 0.50, 0.0, 1.0))
    let awakeRight = smoothstep(dClamp((awakeMix - 0.30) / 0.55, 0.0, 1.0))

    // Pure pitch-black #050608 obsidian backdrop (zero cheap fog)
    canvas.fillRect(
        rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height),
        color: lmPalette.bgPrimary
    )

    // Geometry: Real Lexus LFA sliding bezel (+58px right when music is playing)
    let navEase = smoothstep(stage.navMixEase)
    let musicEase = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0)) * (1.0 - navEase)
    let hasTPMS = hasPriorityTirePressure(ctx)
    let tpmsReserveH = hasTPMS ? mHy(m, 26.0) : 0.0
    let availH = work.height - tpmsReserveH
    let baseR = dMin(availH * 0.460, work.width * 0.230)
    let navR = baseR * 0.90
    let dialR = dLerp(baseR, navR, navEase) * dLerp(0.955, 1.0, awakeDial)
    let shiftedCx = work.minX + work.width * 0.605
    let musicShiftedCx = work.midX + mWx(m, 48.0)
    let baseDialCx = dLerp(work.midX, musicShiftedCx, musicEase)
    let dialCx = dLerp(baseDialCx, shiftedCx, navEase)
    let dialCy = work.minY + availH * 0.50 + mHy(m, 4.0)

    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.clipOutKeepouts()

    let peakPowerW = dMax(s.peakPowerWatts, powerFX.holdWatts)

    if isSportCinema {
        drawLmSportCinema(
            canvas: canvas, work: work, sp: sp, m: m, ctx: ctx,
            dialCx: dialCx, dialCy: dialCy, dialR: dialR,
            navEase: navEase, musicEase: musicEase,
            hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
            peakPowerW: peakPowerW, needleDeg: needleDeg,
            livePowerColor: livePowerColor, elapsed: shiftElapsed,
            awakeLeft: awakeLeft, awakeGuides: awakeGuides, awakeRight: awakeRight,
            tpmsReserveH: tpmsReserveH
        )
    } else {
        let shiftScale = isNormalShift ? dLerp(0.95, 1.0, smoothstep(dClamp(shiftElapsed / 0.40, 0.0, 1.0))) : 1.0
        let wingShiftMul = isNormalShift ? smoothstep(dClamp(shiftElapsed / 0.34, 0.0, 1.0)) : 1.0

        drawLmWings(
            canvas: canvas, work: work, m: m, ctx: ctx,
            dialCx: dialCx, dialCy: dialCy, dialR: dialR,
            mode: mode, modeAccent: modeAccent, livePowerColor: livePowerColor,
            hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
            navEase: navEase, musicEase: musicEase,
            leftAlpha: awakeLeft * wingShiftMul,
            guidesAlpha: awakeGuides * wingShiftMul,
            rightAlpha: awakeRight * wingShiftMul,
            tpmsReserveH: tpmsReserveH
        )

        drawLmMetallicDial(
            canvas: canvas, m: m, ctx: ctx,
            cx: dialCx, cy: dialCy, r: dialR * shiftScale,
            mode: mode, modeAccent: modeAccent,
            hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
            peakPowerW: peakPowerW, needleDeg: needleDeg,
            livePowerColor: livePowerColor, alpha: 1.0
        )
    }

    if hasTPMS {
        let tpW = dMin(work.width - mWx(m, 32.0), mWx(m, 440.0))
        let tpRect = DashRect(
            x: work.midX - tpW * 0.5,
            y: work.maxY - mHy(m, 25.0),
            width: tpW, height: mHy(m, 24.0)
        )
        drawTirePressureWidget(canvas: canvas, rect: tpRect, ctx: ctx, pal: lmPalette, showFrame: false)
    }

    canvas.restore()
}

// MARK: - 3-Act Sport Mechanical Entry Cinema (0.00s .. 1.15s)

private func drawLmSportCinema(
    canvas: DashCanvas,
    work: DashRect,
    sp: DashScreenProfile,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    dialCx: Double,
    dialCy: Double,
    dialR: Double,
    navEase: Double,
    musicEase: Double,
    hasPower: Bool,
    smoothWatts: Double,
    smoothG: Double,
    peakPowerW: Double,
    needleDeg: Double,
    livePowerColor: DashColor,
    elapsed: Double,
    awakeLeft: Double,
    awakeGuides: Double,
    awakeRight: Double,
    tpmsReserveH: Double
) {
    if elapsed < 0.30 {
        let p = smoothstep(dClamp(elapsed / 0.28, 0.0, 1.0))
        let shrink = dLerp(1.0, 0.28, p * p)
        let oldA = dClamp(1.0 - p * 1.25, 0.0, 1.0)
        if oldA > 0.02 {
            drawLmMetallicDial(
                canvas: canvas, m: m, ctx: ctx,
                cx: dialCx, cy: dialCy, r: dialR * shrink,
                mode: 3, modeAccent: lmModeAccent(3),
                hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
                peakPowerW: peakPowerW, needleDeg: needleDeg,
                livePowerColor: lmPowerColor(smoothWatts, 3), alpha: oldA
            )
        }
        let lAlpha = dSin(dClamp(elapsed / 0.30, 0.0, 1.0) * 3.14159265)
        for i in 0..<14 {
            let deg = toDouble(i) * 25.714
            let r0 = dLerp(dialR * 2.2, dialR * 0.24, p)
            let r1 = dMax(0.0, r0 - dialR * 0.50)
            canvas.drawLine(
                x1: lmAngleX(dialCx, r0, deg), y1: lmAngleY(dialCy, r0, deg),
                x2: lmAngleX(dialCx, r1, deg), y2: lmAngleY(dialCy, r1, deg),
                color: rgba(252.0, 224.0, 164.0, 0.56 * lAlpha),
                width: mLine(m, 1.6), cap: DashLineCap.butt
            )
        }
        if elapsed > 0.10 {
            let zt = smoothstep(dClamp((elapsed - 0.10) / 0.18, 0.0, 1.0))
            drawLmSportWordmark(canvas: canvas, m: m, cx: dialCx, cy: dialCy, scale: dLerp(1.80, 1.48, zt), sportReveal: 0.0, alpha: zt)
        }
    } else if elapsed < 0.74 {
        let p = dClamp((elapsed - 0.30) / 0.44, 0.0, 1.0)
        if p < 0.46 {
            let lt = p / 0.46
            let lw = sp.width * smoothstep(lt)
            canvas.drawLine(
                x1: dialCx - lw * 0.5, y1: dialCy, x2: dialCx + lw * 0.5, y2: dialCy,
                color: rgba(255.0, 32.0, 62.0, (1.0 - lt) * 0.96),
                width: mLine(m, 3.2), cap: DashLineCap.butt
            )
            canvas.drawLine(
                x1: dialCx - lw * 0.34, y1: dialCy, x2: dialCx + lw * 0.34, y2: dialCy,
                color: rgba(255.0, 255.0, 255.0, (1.0 - lt) * 0.92),
                width: mLine(m, 1.2), cap: DashLineCap.butt
            )
        }
        let sr = smoothstep(dClamp(p / 0.50, 0.0, 1.0))
        drawLmSportWordmark(canvas: canvas, m: m, cx: dialCx, cy: dialCy, scale: 1.48, sportReveal: sr, alpha: 1.0)
        if p > 0.38 {
            let wt = (p - 0.38) / 0.62
            canvas.drawArc(
                cx: dialCx, cy: dialCy, radius: dialR * (0.26 + wt * 2.05),
                startDeg: 0.0, endDeg: 360.0,
                color: rgba(255.0, 32.0, 62.0, (1.0 - wt) * 0.85),
                lineWidth: mLine(m, 2.6), cap: DashLineCap.butt
            )
        }
    } else {
        let p = smoothstep(dClamp((elapsed - 0.74) / 0.40, 0.0, 1.0))
        drawLmWings(
            canvas: canvas, work: work, m: m, ctx: ctx,
            dialCx: dialCx, dialCy: dialCy, dialR: dialR,
            mode: 4, modeAccent: lmModeAccent(4), livePowerColor: livePowerColor,
            hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
            navEase: navEase, musicEase: musicEase,
            leftAlpha: p * awakeLeft,
            guidesAlpha: p * awakeGuides,
            rightAlpha: p * awakeRight,
            tpmsReserveH: tpmsReserveH
        )
        drawLmMetallicDial(
            canvas: canvas, m: m, ctx: ctx,
            cx: dialCx, cy: dialCy, r: dialR * dLerp(0.84, 1.0, p),
            mode: 4, modeAccent: lmModeAccent(4),
            hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
            peakPowerW: peakPowerW, needleDeg: needleDeg,
            livePowerColor: livePowerColor, alpha: p
        )
        if p < 0.70 {
            let gt = smoothstep(p / 0.70)
            drawLmSportWordmark(
                canvas: canvas, m: m,
                cx: dialCx, cy: dLerp(dialCy, dialCy + dialR * 0.80, gt),
                scale: dLerp(1.48, 0.74, gt), sportReveal: 1.0, alpha: 1.0 - gt
            )
        }
    }
}

private func drawLmSportWordmark(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    cx: Double,
    cy: Double,
    scale: Double,
    sportReveal: Double,
    alpha: Double
) {
    if alpha <= 0.01 { return }
    let sr = smoothstep(dClamp(sportReveal, 0.0, 1.0))
    let pt = mSp(m, 24.0) * scale
    let shiftLeft = dLerp(0.0, -mWx(m, 56.0) * scale, sr)

    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawGradientText(
        text: "ZEEHO",
        x: cx + shiftLeft, y: cy, size: pt,
        colors: [rgba(255.0, 255.0, 255.0, alpha), rgba(226.0, 234.0, 246.0, alpha), rgba(148.0, 160.0, 180.0, alpha)],
        glowColor: rgba(0.0, 0.0, 0.0, 0.0),
        skew: 0.14, align: DashTextAlign.center, kern: 2.4 * scale, horizontal: false
    )
    if sr > 0.02 {
        let sx = dLerp(mWx(m, 108.0) * scale, mWx(m, 58.0) * scale, sr)
        let sa = alpha * sr
        canvas.drawGradientText(
            text: "SPORT",
            x: cx + sx, y: cy, size: pt,
            colors: [rgba(255.0, 92.0, 112.0, sa), rgba(255.0, 32.0, 62.0, sa), rgba(210.0, 14.0, 44.0, sa)],
            glowColor: rgba(0.0, 0.0, 0.0, 0.0),
            skew: 0.14, align: DashTextAlign.center, kern: 2.4 * scale, horizontal: false
        )
        let ulW = mWx(m, 206.0) * scale * sr
        canvas.fillRect(
            rect: DashRect(x: cx - ulW * 0.5, y: cy + pt * 0.62, width: ulW, height: mLine(m, 1.8)),
            color: rgba(255.0, 32.0, 62.0, sa)
        )
    }
    canvas.setFontDesign(design: DashFontDesign.standard)
}

// MARK: - 6-Layer CNC Brushed-Metal LFA Sliding Bezel (Per-Gear Real Metallurgy!)

private func drawLmMetallicDial(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    cx: Double,
    cy: Double,
    r: Double,
    mode: Int,
    modeAccent: DashColor,
    hasPower: Bool,
    smoothWatts: Double,
    smoothG: Double,
    peakPowerW: Double,
    needleDeg: Double,
    livePowerColor: DashColor,
    alpha: Double
) {
    if alpha <= 0.01 { return }
    let s = ctx.s
    let isSport = mode == 4
    let isReverse = mode == -1
    let isPark = mode == -2
    let isHold = mode == 0 || isPark
    let innerR = r * 0.565
    let bezelW = dMax(6.0, r * 0.058)

    // 1. Deep carbon-obsidian dial well
    canvas.fillCircle(cx: cx, cy: cy, radius: r * 0.985, color: rgba(8.0, 10.0, 14.0, 0.98 * alpha))

    // 2. Signature Lexus LFA Sliding Track Ears (left & right metallic rail brackets)
    let earCol = isReverse
        ? rgba(255.0, 122.0, 28.0, 0.90 * alpha)
        : (isHold ? rgba(56.0, 178.0, 255.0, 0.88 * alpha) : withAlpha(lmBezelBody(mode), 0.72 * alpha))
    canvas.drawArc(cx: cx, cy: cy, radius: r * 1.075, startDeg: 158.0, endDeg: 202.0, color: earCol, lineWidth: mLine(m, isReverse || isHold ? 3.6 : 3.0), cap: DashLineCap.round)
    canvas.drawArc(cx: cx, cy: cy, radius: r * 1.075, startDeg: 338.0, endDeg: 382.0, color: earCol, lineWidth: mLine(m, isReverse || isHold ? 3.6 : 3.0), cap: DashLineCap.round)

    // 2b. R-Gear Dual Reverse Guide Chevrons (<<<  [RING]  >>>)
    if isReverse {
        let wave = dRem(ctx.fx.ambientPhase * 1.6, 1.0)
        for ci in 0..<3 {
            let offset = r * (1.14 + toDouble(ci) * 0.062)
            let phaseDist = dAbs(dRem(wave + toDouble(2 - ci) * 0.33, 1.0) - 0.5)
            let chevA = (0.32 + 0.68 * (1.0 - dClamp(phaseDist * 2.0, 0.0, 1.0))) * alpha
            let chevCol = rgba(255.0, 122.0, 28.0, chevA)
            let chevH = r * 0.115
            let chevDepth = r * 0.044
            // Left pointing inward/rearward chevron
            let lx = cx - offset
            canvas.drawLine(x1: lx, y1: cy - chevH, x2: lx - chevDepth, y2: cy, color: chevCol, width: mLine(m, 2.8), cap: DashLineCap.round)
            canvas.drawLine(x1: lx - chevDepth, y1: cy, x2: lx, y2: cy + chevH, color: chevCol, width: mLine(m, 2.8), cap: DashLineCap.round)
            // Right pointing inward/rearward chevron
            let rx = cx + offset
            canvas.drawLine(x1: rx, y1: cy - chevH, x2: rx + chevDepth, y2: cy, color: chevCol, width: mLine(m, 2.8), cap: DashLineCap.round)
            canvas.drawLine(x1: rx + chevDepth, y1: cy, x2: rx, y2: cy + chevH, color: chevCol, width: mLine(m, 2.8), cap: DashLineCap.round)
        }
    }

    // 3. 6-Layer CNC Brushed-Metal Ring (Changes Metallurgy Per Gear!)
    // Layer 1: Outer dark shadow bevel
    canvas.drawArc(cx: cx, cy: cy, radius: r + bezelW * 0.55, startDeg: 0.0, endDeg: 360.0, color: rgba(4.0, 5.0, 8.0, 0.95 * alpha), lineWidth: mLine(m, 3.0), cap: DashLineCap.butt)
    // Layer 2: Main brushed-metal body
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: withAlpha(lmBezelBody(mode), alpha), lineWidth: bezelW, cap: DashLineCap.butt)
    // Layer 3: Dual diagonal brushed-metal specular highlights (top-left & bottom-right)
    let sp1 = lmBezelSpecPrimary(mode)
    let sp2 = lmBezelSpecSecondary(mode)
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 196.0, endDeg: 292.0, color: withAlpha(sp1, sp1.a * alpha), lineWidth: bezelW * 0.72, cap: DashLineCap.round)
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 24.0, endDeg: 112.0, color: withAlpha(sp2, sp2.a * alpha), lineWidth: bezelW * 0.66, cap: DashLineCap.round)
    // Layer 4: Dual dark specular counter-bands (true brushed-metal depth!)
    let db = lmBezelDarkBand(mode)
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 122.0, endDeg: 186.0, color: withAlpha(db, db.a * alpha), lineWidth: bezelW * 0.70, cap: DashLineCap.butt)
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 302.0, endDeg: 366.0, color: withAlpha(db, db.a * alpha), lineWidth: bezelW * 0.70, cap: DashLineCap.butt)
    // Layer 5: Inner machined anodized bevel rim
    let rimCol = lmBezelInnerTrim(mode)
    canvas.drawArc(cx: cx, cy: cy, radius: r - bezelW * 0.56, startDeg: 0.0, endDeg: 360.0, color: withAlpha(rimCol, rimCol.a * alpha), lineWidth: mLine(m, isSport || isReverse || isHold ? 2.8 : 2.2), cap: DashLineCap.butt)
    // Layer 6: Precision 4-point bezel index notches (12/3/6/9 o'clock)
    let notchCol = isSport
        ? rgba(255.0, 32.0, 62.0, 0.90 * alpha)
        : (isReverse
            ? rgba(255.0, 122.0, 28.0, 0.92 * alpha)
            : (isHold ? rgba(56.0, 178.0, 255.0, 0.90 * alpha) : rgba(20.0, 24.0, 32.0, 0.92 * alpha)))
    for nIdx in 0..<4 {
        let nd = toDouble(nIdx) * 90.0
        canvas.drawLine(
            x1: lmAngleX(cx, r - bezelW * 0.52, nd), y1: lmAngleY(cy, r - bezelW * 0.52, nd),
            x2: lmAngleX(cx, r + bezelW * 0.52, nd), y2: lmAngleY(cy, r + bezelW * 0.52, nd),
            color: notchCol, width: mLine(m, 2.2), cap: DashLineCap.butt
        )
    }

    // 4. Recessed Scale Track + Full Regen Rim (-1.5 .. 0 kW) + Redline Rim
    let trackR = r * 0.848
    let trackW = dMax(8.5, r * 0.086)
    canvas.drawArc(cx: cx, cy: cy, radius: trackR, startDeg: lmRegenMinDeg, endDeg: lmMaxOutDeg, color: rgba(24.0, 30.0, 40.0, 0.85 * alpha), lineWidth: trackW, cap: DashLineCap.butt)
    canvas.drawArc(cx: cx, cy: cy, radius: trackR + trackW * 0.46, startDeg: lmRegenMinDeg, endDeg: lmZeroDeg, color: rgba(34.0, 224.0, 142.0, 0.86 * alpha), lineWidth: mLine(m, 2.6), cap: DashLineCap.butt)
    let redStartDeg = hasPower ? lmWattsToDeg(4400.0) : 326.25
    canvas.drawArc(cx: cx, cy: cy, radius: trackR + trackW * 0.46, startDeg: redStartDeg, endDeg: lmMaxOutDeg, color: rgba(255.0, 42.0, 64.0, 0.92 * alpha), lineWidth: mLine(m, 2.8), cap: DashLineCap.butt)

    // 5. Segmented Luminous Power/Regen Sweep Arc (signature LFA soft inner sweep + crisp bright outer core)
    if needleDeg > lmZeroDeg + 0.8 {
        let span = needleDeg - lmZeroDeg
        let steps = iClamp(roundInt(span / 4.8), 4, 48)
        let stepDeg = span / toDouble(steps)
        for i in 0..<steps {
            let a0 = lmZeroDeg + toDouble(i) * stepDeg
            let a1 = a0 + stepDeg + 0.4
            let midDeg = (a0 + a1) * 0.5
            let segCol = hasPower ? lmPowerColor(lmDegToKW(midDeg) * 1000.0, mode) : modeAccent
            let tail = 0.42 + 0.58 * (toDouble(i + 1) / toDouble(steps))
            canvas.drawArc(cx: cx, cy: cy, radius: trackR - trackW * 0.05, startDeg: a0, endDeg: a1, color: withAlpha(segCol, 0.44 * tail * alpha), lineWidth: trackW * 0.92, cap: DashLineCap.butt)
            canvas.drawArc(cx: cx, cy: cy, radius: trackR + trackW * 0.30, startDeg: a0, endDeg: a1, color: withAlpha(lightenColor(segCol, 0.25), 0.95 * tail * alpha), lineWidth: mLine(m, 3.2), cap: DashLineCap.butt)
        }
    } else if needleDeg < lmZeroDeg - 0.8 {
        let span = lmZeroDeg - needleDeg
        let steps = iClamp(roundInt(span / 4.5), 3, 14)
        let stepDeg = span / toDouble(steps)
        for i in 0..<steps {
            let a1 = lmZeroDeg - toDouble(i) * stepDeg
            let a0 = a1 - stepDeg - 0.4
            let tail = 0.45 + 0.55 * (toDouble(i + 1) / toDouble(steps))
            let regenCol = rgba(36.0, 232.0, 152.0)
            canvas.drawArc(cx: cx, cy: cy, radius: trackR - trackW * 0.05, startDeg: a0, endDeg: a1, color: withAlpha(regenCol, 0.46 * tail * alpha), lineWidth: trackW * 0.92, cap: DashLineCap.butt)
            canvas.drawArc(cx: cx, cy: cy, radius: trackR + trackW * 0.30, startDeg: a0, endDeg: a1, color: withAlpha(lightenColor(regenCol, 0.28), 0.96 * tail * alpha), lineWidth: mLine(m, 3.2), cap: DashLineCap.butt)
        }
    }

    // 6. Ticks & Enlarged Numerals (-1.5, 0..6)
    let outerTickR = trackR + trackW * 0.48
    let minorInnerR = trackR - trackW * 0.18
    let majorInnerR = trackR - trackW * 0.56
    let labelR = r * 0.688
    let labelPt = dClamp(r * 0.098, 13.0, 20.5)

    if hasPower {
        for ri in 0..<3 {
            let stepIdx = ri + 1
            let rd = lmWattsToDeg(-toDouble(stepIdx) * 500.0)
            let isEnd = stepIdx == 3
            canvas.drawLine(
                x1: lmAngleX(cx, isEnd ? majorInnerR : minorInnerR, rd), y1: lmAngleY(cy, isEnd ? majorInnerR : minorInnerR, rd),
                x2: lmAngleX(cx, outerTickR, rd), y2: lmAngleY(cy, outerTickR, rd),
                color: rgba(46.0, 238.0, 168.0, (isEnd ? 0.96 : 0.68) * alpha),
                width: mLine(m, isEnd ? 2.4 : 1.4), cap: DashLineCap.butt
            )
        }
        canvas.drawText(
            text: "-1.5",
            x: lmAngleX(cx, labelR * 1.03, lmRegenMinDeg + 4.5),
            y: lmAngleY(cy, labelR * 1.03, lmRegenMinDeg + 4.5) + labelPt * 0.08,
            size: labelPt * 0.84, weight: DashFontWeight.bold,
            color: rgba(48.0, 238.0, 168.0, alpha),
            align: DashTextAlign.center, monoDigits: true
        )
        for step in 0..<37 {
            let kwVal = toDouble(step) * 0.2
            let deg = lmWattsToDeg(kwVal * 1000.0)
            let isMajor = step % 5 == 0
            let isLong = isMajor || step == 36
            let tickCol = kwVal >= 4.4
                ? rgba(255.0, 46.0, 68.0, (isLong ? 0.96 : 0.52) * alpha)
                : rgba(224.0, 232.0, 244.0, (isLong ? 0.92 : 0.28) * alpha)
            canvas.drawLine(
                x1: lmAngleX(cx, isLong ? majorInnerR : minorInnerR, deg), y1: lmAngleY(cy, isLong ? majorInnerR : minorInnerR, deg),
                x2: lmAngleX(cx, outerTickR, deg), y2: lmAngleY(cy, outerTickR, deg),
                color: tickCol, width: mLine(m, isLong ? 2.2 : 1.1), cap: DashLineCap.butt
            )
            if isMajor {
                let n = step / 5
                canvas.drawText(
                    text: "\(n)",
                    x: lmAngleX(cx, labelR, deg), y: lmAngleY(cy, labelR, deg),
                    size: labelPt, weight: DashFontWeight.bold,
                    color: n >= 5 ? rgba(255.0, 52.0, 74.0, alpha) : rgba(236.0, 242.0, 250.0, alpha),
                    align: DashTextAlign.center, monoDigits: true
                )
            }
        }
    }

    // 7. Peak Marker & Blade Needle
    if hasPower && peakPowerW > 220.0 {
        let pDeg = lmWattsToDeg(peakPowerW)
        let tipR = outerTickR - 1.5
        let baseR = outerTickR + 6.5
        let p = DashPath()
        p.moveTo(lmAngleX(cx, tipR, pDeg), lmAngleY(cy, tipR, pDeg))
        p.lineTo(lmAngleX(cx, baseR, pDeg - 2.6), lmAngleY(cy, baseR, pDeg - 2.6))
        p.lineTo(lmAngleX(cx, baseR, pDeg + 2.6), lmAngleY(cy, baseR, pDeg + 2.6))
        p.close()
        canvas.fillPath(path: p, color: lightenColor(lmPowerColor(peakPowerW, mode), 0.22))
    }
    canvas.drawLine(
        x1: lmAngleX(cx, trackR - trackW * 0.85, needleDeg), y1: lmAngleY(cy, trackR - trackW * 0.85, needleDeg),
        x2: lmAngleX(cx, trackR + trackW * 0.80, needleDeg), y2: lmAngleY(cy, trackR + trackW * 0.80, needleDeg),
        color: withAlpha(livePowerColor, 0.94 * alpha), width: mLine(m, 5.2), cap: DashLineCap.round
    )
    canvas.drawLine(
        x1: lmAngleX(cx, trackR - trackW * 0.78, needleDeg), y1: lmAngleY(cy, trackR - trackW * 0.78, needleDeg),
        x2: lmAngleX(cx, trackR + trackW * 0.80, needleDeg), y2: lmAngleY(cy, trackR + trackW * 0.80, needleDeg),
        color: rgba(255.0, 255.0, 255.0, alpha), width: mLine(m, 2.2), cap: DashLineCap.round
    )

    // 8. Inner Precision Ring + Mechanical Caliper Clamp (H) / Caution Ring (R) + Center Block
    canvas.drawArc(cx: cx, cy: cy, radius: innerR, startDeg: 0.0, endDeg: 360.0, color: withAlpha(modeAccent, (isHold || isReverse ? 0.80 : 0.56) * alpha), lineWidth: mLine(m, isSport || isHold || isReverse ? 2.2 : 1.6), cap: DashLineCap.butt)
    if isHold {
        // Twin CNC brake-caliper jaws clamping the inner ring (Hill Hold / Park Engaged)
        let jawR = innerR * 1.075
        let jawCol = rgba(56.0, 178.0, 255.0, 0.92 * alpha)
        let jawSub = rgba(164.0, 214.0, 255.0, 0.52 * alpha)
        canvas.drawArc(cx: cx, cy: cy, radius: jawR, startDeg: 146.0, endDeg: 214.0, color: jawCol, lineWidth: mLine(m, 5.2), cap: DashLineCap.butt)
        canvas.drawArc(cx: cx, cy: cy, radius: jawR, startDeg: 326.0, endDeg: 394.0, color: jawCol, lineWidth: mLine(m, 5.2), cap: DashLineCap.butt)
        canvas.drawArc(cx: cx, cy: cy, radius: innerR * 1.135, startDeg: 156.0, endDeg: 204.0, color: jawSub, lineWidth: mLine(m, 1.8), cap: DashLineCap.butt)
        canvas.drawArc(cx: cx, cy: cy, radius: innerR * 1.135, startDeg: 336.0, endDeg: 384.0, color: jawSub, lineWidth: mLine(m, 1.8), cap: DashLineCap.butt)
        // Lock pins at 9 o'clock and 3 o'clock
        canvas.fillCircle(cx: cx - jawR, cy: cy, radius: mPx(m, 3.6), color: rgba(235.0, 246.0, 255.0, alpha))
        canvas.fillCircle(cx: cx + jawR, cy: cy, radius: mPx(m, 3.6), color: rgba(235.0, 246.0, 255.0, alpha))
    } else if isReverse {
        // Segmented inner caution arcs for Reverse
        let cR = innerR * 1.065
        let cCol = rgba(255.0, 122.0, 28.0, 0.65 * alpha)
        for ci in 0..<8 {
            let a0 = toDouble(ci) * 45.0 + 10.0
            canvas.drawArc(cx: cx, cy: cy, radius: cR, startDeg: a0, endDeg: a0 + 25.0, color: cCol, lineWidth: mLine(m, 2.2), cap: DashLineCap.butt)
        }
    }

    let labelOff = innerR * 0.70
    let isHoldParked = isHold && s.speedKmh < 1.0
    let centerText = isHoldParked ? (isPark ? "P" : "H") : dashboardSpeedText(s)
    let digitCount = strLen(centerText)
    let speedPt = isHoldParked
        ? dClamp(r * 0.72, mSp(m, 88.0), mSp(m, 150.0))
        : dClamp(digitCount >= 3 ? r * 0.56 : r * 0.74, mSp(m, 72.0), mSp(m, 154.0))

    let topCenterLabel = isPark
        ? "PARK"
        : (isHold
            ? "HILL HOLD"
            : (isReverse ? "REVERSE · R" : (hasPower ? "POWER · kW" : "ACCEL · G")))
    let topLabelCol = isHold || isReverse ? withAlpha(modeAccent, 0.94 * alpha) : rgba(154.0, 168.0, 188.0, alpha)
    canvas.drawText(
        text: topCenterLabel,
        x: cx, y: cy - labelOff,
        size: dClamp(r * 0.074, 12.5, 16.5), weight: DashFontWeight.bold,
        color: topLabelCol,
        align: DashTextAlign.center, kern: 1.8
    )

    if isHoldParked {
        canvas.setFontDesign(design: DashFontDesign.mecha)
        canvas.drawGradientText(
            text: isPark ? "P" : "H",
            x: cx, y: cy, size: speedPt,
            colors: isPark
                ? [rgba(240.0, 246.0, 255.0, alpha), rgba(180.0, 204.0, 232.0, alpha), rgba(124.0, 158.0, 198.0, alpha)]
                : [rgba(240.0, 248.0, 255.0, alpha), rgba(142.0, 212.0, 255.0, alpha), rgba(56.0, 178.0, 255.0, alpha)],
            glowColor: rgba(0.0, 0.0, 0.0, 0.0),
            skew: 0.0, align: DashTextAlign.center, kern: 0.0, horizontal: false
        )
        canvas.setFontDesign(design: DashFontDesign.standard)
    } else {
        canvas.drawGradientText(
            text: centerText,
            x: cx, y: cy, size: speedPt,
            colors: isReverse
                ? [rgba(255.0, 250.0, 242.0, alpha), rgba(255.0, 214.0, 168.0, alpha), rgba(224.0, 134.0, 68.0, alpha)]
                : [rgba(255.0, 255.0, 255.0, alpha), rgba(238.0, 244.0, 252.0, alpha), rgba(168.0, 182.0, 200.0, alpha)],
            glowColor: rgba(0.0, 0.0, 0.0, 0.0),
            skew: isSport ? 0.12 : (isReverse ? 0.06 : 0.0),
            align: DashTextAlign.center, kern: 0.0, horizontal: false
        )
    }
    canvas.drawText(
        text: isHoldParked ? "LOCKED" : "KM/H",
        x: cx, y: cy + labelOff,
        size: dClamp(r * 0.090, 14.0, 20.0), weight: DashFontWeight.bold,
        color: withAlpha(modeAccent, alpha),
        align: DashTextAlign.center, kern: 2.2
    )

    // 9. 6 O'Clock Frameless Mode Label
    if isSport {
        drawLmSportWordmark(canvas: canvas, m: m, cx: cx, cy: cy + r * 0.80, scale: 0.72, sportReveal: 1.0, alpha: alpha)
    } else {
        let modeText = mode == 2
            ? "ECO"
            : (mode == 3
                ? "STREET"
                : (mode == 1
                    ? "ASSIST"
                    : (mode == -1 ? "R · REVERSE" : (mode == -2 ? "P · PARK" : "H · HOLD"))))
        canvas.drawText(
            text: modeText,
            x: cx, y: cy + r * 0.80,
            size: mode == 1 ? dClamp(r * 0.088, 13.5, 19.0) : dClamp(r * 0.110, 16.0, 24.0),
            weight: DashFontWeight.heavy,
            color: withAlpha(modeAccent, alpha),
            align: DashTextAlign.center,
            skew: mode == 3 ? 0.08 : (isReverse ? 0.10 : 0.0),
            kern: mode == 1 ? 2.2 : 3.2
        )
    }
}

// MARK: - Enlarged 1024x480 Wings + Sliding-Bezel Large-Cover Music Stage

private func drawLmWings(
    canvas: DashCanvas,
    work: DashRect,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    dialCx: Double,
    dialCy: Double,
    dialR: Double,
    mode: Int,
    modeAccent: DashColor,
    livePowerColor: DashColor,
    hasPower: Bool,
    smoothWatts: Double,
    smoothG: Double,
    navEase: Double,
    musicEase: Double,
    leftAlpha: Double,
    guidesAlpha: Double,
    rightAlpha: Double,
    tpmsReserveH: Double
) {
    if leftAlpha <= 0.02 && guidesAlpha <= 0.02 && rightAlpha <= 0.02 && musicEase <= 0.02 { return }
    let s = ctx.s
    let isSport = mode == 4
    let normalMix = 1.0 - musicEase
    let leftDx = (1.0 - leftAlpha) * mWx(m, 34.0)
    let rightDx = (1.0 - rightAlpha) * mWx(m, 34.0)

    // Precision architectural horizontal guides
    let topRy = dialCy - dialR * 0.43
    let botRy = dialCy + dialR * 0.55
    let railCol = withAlpha(lmBezelBody(mode), 0.34 * guidesAlpha * normalMix)
    if guidesAlpha * normalMix > 0.02 {
        if (1.0 - navEase) > 0.02 {
            let lxStart = work.minX + mWx(m, 26.0)
            let lxEnd = dialCx - dialR * 1.14
            if lxEnd > lxStart + 20.0 {
                canvas.drawLine(x1: lxStart, y1: topRy, x2: lxEnd, y2: topRy, color: railCol, width: mLine(m, 1.3), cap: DashLineCap.butt)
                canvas.drawLine(x1: lxStart, y1: botRy, x2: lxEnd, y2: botRy, color: railCol, width: mLine(m, 1.3), cap: DashLineCap.butt)
            }
        }
        let rxStart = dialCx + dialR * 1.14
        let rxEnd = work.maxX - mWx(m, 26.0)
        if rxEnd > rxStart + 20.0 {
            canvas.drawLine(x1: rxStart, y1: topRy, x2: rxEnd, y2: topRy, color: railCol, width: mLine(m, 1.3), cap: DashLineCap.butt)
            canvas.drawLine(x1: rxStart, y1: botRy, x2: rxEnd, y2: botRy, color: railCol, width: mLine(m, 1.3), cap: DashLineCap.butt)
        }
    }

    // ---- LEFT NORMAL TELEMETRY WING ----
    let leftWingAlpha = leftAlpha * (1.0 - navEase) * normalMix
    if leftWingAlpha > 0.02 {
        let xLeft = work.minX + mWx(m, 28.0) + leftDx
        let maxRight = dialCx - dialR * 1.15
        let colW = dMax(mWx(m, 148.0), maxRight - xLeft)

        let topY = work.minY + mHy(m, 28.0)
        let src = sourceIndicator(s: s, darkStyle: true)
        let srcLabel = s.telemetrySource == TelemetrySource.externalController && s.batterySourceKind == BatterySourceKind.smartBMS
            ? "CTRL · BMS"
            : (s.telemetrySource == TelemetrySource.externalController ? "CTRL LIVE" : src.label)
        canvas.fillRect(
            rect: DashRect(x: xLeft, y: topY - mPx(m, 3.0), width: mPx(m, 6.0), height: mPx(m, 6.0)),
            color: withAlpha(modeAccent, leftWingAlpha)
        )
        canvas.drawText(
            text: srcLabel,
            x: xLeft + mPx(m, 14.0), y: topY,
            size: mSp(m, 14.5), weight: DashFontWeight.bold,
            color: withAlpha(lmPalette.textSecondary, leftWingAlpha),
            align: DashTextAlign.left, kern: 1.0
        )

        let blockMidY = dialCy - mHy(m, 6.0)
        if ctx.battery.hasData {
            let pct = ctx.battery.percent ?? 0
            canvas.drawText(
                text: "BATTERY",
                x: xLeft, y: blockMidY - mHy(m, 62.0),
                size: mSp(m, 14.0), weight: DashFontWeight.bold,
                color: withAlpha(lmPalette.textMuted, leftWingAlpha),
                align: DashTextAlign.left, kern: 1.5
            )
            canvas.drawGradientText(
                text: ctx.battery.percentText,
                x: xLeft, y: blockMidY - mHy(m, 14.0),
                size: mSp(m, 56.0),
                colors: [rgba(255.0, 255.0, 255.0, leftWingAlpha), rgba(230.0, 237.0, 247.0, leftWingAlpha), rgba(154.0, 167.0, 184.0, leftWingAlpha)],
                glowColor: rgba(0.0, 0.0, 0.0, 0.0),
                skew: 0.0, align: DashTextAlign.left, kern: 0.0, horizontal: false
            )
            let barW = dMin(colW, mWx(m, 198.0))
            let barH = mHy(m, 11.0)
            let barY = blockMidY + mHy(m, 22.0)
            canvas.fillRect(rect: DashRect(x: xLeft, y: barY, width: barW, height: barH), color: rgba(30.0, 36.0, 46.0, leftWingAlpha))
            canvas.fillRect(
                rect: DashRect(x: xLeft, y: barY, width: barW * dClamp(toDouble(pct) / 100.0, 0.0, 1.0), height: barH),
                color: withAlpha(pct <= 20 ? lmPalette.accentDanger : modeAccent, leftWingAlpha)
            )
            if let vt = ctx.battery.voltageText {
                canvas.drawText(
                    text: vt,
                    x: xLeft, y: barY + barH + mHy(m, 38.0),
                    size: mSp(m, 34.0), weight: DashFontWeight.bold,
                    color: withAlpha(isSport ? rgba(232.0, 238.0, 248.0) : rgba(242.0, 198.0, 102.0), leftWingAlpha),
                    align: DashTextAlign.left, monoDigits: true
                )
            }
        }
        let footY = work.maxY - tpmsReserveH - mHy(m, 20.0)
        let footText = s.vehicleRangeKm != nil
            ? "RNG \(fmt0(s.vehicleRangeKm ?? 0.0))KM  ·  AVG \(fmt1(s.avgSpeedKmh))"
            : "AVG  \(fmt1(s.avgSpeedKmh)) KM/H"
        canvas.drawText(
            text: footText,
            x: xLeft, y: footY,
            size: mSp(m, 18.0), weight: DashFontWeight.bold,
            color: withAlpha(lmPalette.textSecondary, leftWingAlpha),
            align: DashTextAlign.left, monoDigits: true
        )
    }

    // ---- LEFT LARGE-COVER MUSIC STAGE (Stays visible when parked if music plays!) ----
    if musicEase > 0.02 {
        let slideX = (1.0 - musicEase) * -mWx(m, 22.0)
        let x0 = work.minX + mWx(m, 28.0) + slideX
        let availW = dMax(mWx(m, 190.0), (dialCx - dialR * 1.14) - (work.minX + mWx(m, 28.0)))
        let y0 = dialCy - mHy(m, 134.0)
        let coverSize = mPx(m, 108.0)

        if s.mediaHasArt {
            canvas.drawImage(name: "__media_album_art", cx: x0 + coverSize * 0.5, cy: y0 + coverSize * 0.5, width: coverSize, height: coverSize, alpha: musicEase)
        } else {
            canvas.drawSolidCard(
                rect: DashRect(x: x0, y: y0, width: coverSize, height: coverSize),
                fill: rgba(16.0, 20.0, 27.0, musicEase),
                stroke: withAlpha(lmBezelBody(mode), 0.65 * musicEase),
                radius: mPx(m, 14.0)
            )
            let dcx = x0 + coverSize * 0.54
            let dcy = y0 + coverSize * 0.54
            canvas.drawArc(cx: dcx, cy: dcy, radius: coverSize * 0.32, startDeg: 0.0, endDeg: 360.0, color: withAlpha(modeAccent, 0.58 * musicEase), lineWidth: mLine(m, 1.8), cap: DashLineCap.butt)
            canvas.fillCircle(cx: dcx, cy: dcy, radius: mPx(m, 6.0), color: withAlpha(modeAccent, 0.90 * musicEase))
        }

        let metaX = x0 + coverSize + mWx(m, 16.0)
        let metaMaxUnits = iMax(10, roundInt((availW - coverSize - mWx(m, 16.0)) / mSp(m, 8.6)))
        canvas.drawText(
            text: "NOW PLAYING",
            x: metaX, y: y0 + mHy(m, 14.0),
            size: mSp(m, 12.0), weight: DashFontWeight.bold,
            color: withAlpha(modeAccent, 0.90 * musicEase),
            align: DashTextAlign.left, kern: 1.6
        )
        let topTitle = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaArtist) > 0 ? s.mediaArtist : "ZEEHO AUDIO")
        let subArtist = strLen(s.mediaAlbum) > 0 && strLen(s.mediaArtist) > 0 ? s.mediaArtist : ""
        canvas.drawText(
            text: strWrapLine(topTitle, metaMaxUnits, 0),
            x: metaX, y: y0 + mHy(m, 48.0),
            size: mSp(m, 22.0), weight: DashFontWeight.bold,
            color: rgba(246.0, 249.0, 255.0, musicEase),
            align: DashTextAlign.left
        )
        if strLen(subArtist) > 0 {
            canvas.drawText(
                text: strWrapLine(subArtist, metaMaxUnits + 2, 0),
                x: metaX, y: y0 + mHy(m, 82.0),
                size: mSp(m, 16.5), weight: DashFontWeight.medium,
                color: rgba(190.0, 202.0, 218.0, 0.84 * musicEase),
                align: DashTextAlign.left
            )
        }

        let lyricText = strLen(s.mediaTitle) > 0 ? s.mediaTitle : topTitle
        let lyricFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.28, 0.0, 1.0))
        let lyricA = musicEase * dLerp(0.25, 1.0, lyricFade)
        let lyricUnits = iClamp(roundInt(availW / mSp(m, 15.0)), 12, 22)
        let line0 = strWrapLine(lyricText, lyricUnits, 0)
        let line1 = strWrapLine(lyricText, lyricUnits, 1)
        let lyricBaseY = y0 + coverSize + mHy(m, 42.0) + (1.0 - lyricFade) * mHy(m, 6.0)
        if strLen(line0) > 0 {
            canvas.drawText(text: line0, x: x0, y: lyricBaseY, size: mSp(m, 28.0), weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, lyricA), align: DashTextAlign.left)
        }
        if strLen(line1) > 0 {
            canvas.drawText(text: line1, x: x0, y: lyricBaseY + mHy(m, 38.0), size: mSp(m, 28.0), weight: DashFontWeight.bold, color: rgba(240.0, 244.0, 250.0, lyricA * 0.94), align: DashTextAlign.left)
        }

        let progY = y0 + mHy(m, 244.0)
        let prog = dClamp(s.mediaProgress, 0.0, 1.0)
        canvas.fillRect(rect: DashRect(x: x0, y: progY, width: availW, height: mLine(m, 2.5)), color: rgba(255.0, 255.0, 255.0, 0.16 * musicEase))
        if prog > 0.005 {
            canvas.fillRect(rect: DashRect(x: x0, y: progY, width: availW * prog, height: mLine(m, 2.5)), color: withAlpha(modeAccent, musicEase))
        }
        if s.mediaDurationSec > 1.0 {
            canvas.drawText(text: lmFormatClockMMSS(s.mediaDurationSec * prog), x: x0, y: progY + mHy(m, 18.0), size: mSp(m, 13.5), weight: DashFontWeight.bold, color: rgba(188.0, 200.0, 216.0, 0.72 * musicEase), align: DashTextAlign.left, monoDigits: true)
            canvas.drawText(text: lmFormatClockMMSS(s.mediaDurationSec), x: x0 + availW, y: progY + mHy(m, 18.0), size: mSp(m, 13.5), weight: DashFontWeight.bold, color: rgba(188.0, 200.0, 216.0, 0.72 * musicEase), align: DashTextAlign.right, monoDigits: true)
        }
    }

    // ---- RIGHT WING ----
    if rightAlpha <= 0.02 { return }
    let xRight = work.maxX - mWx(m, 28.0) - rightDx
    let minLeft = dialCx + dialR * 1.13
    let colW = dMax(mWx(m, 122.0), xRight - minLeft)

    var hasCurrent = false
    var currentAmps = 0.0
    if hasPower {
        if let volts = ctx.battery.voltageVolts {
            if volts >= 10.0 {
                hasCurrent = true
                currentAmps = smoothWatts / volts
            }
        }
    }

    // Music Mode Combined Right Column (Battery upper + Power lower)
    let rightMusicA = rightAlpha * musicEase
    if rightMusicA > 0.02 {
        if ctx.battery.hasData {
            let pct = ctx.battery.percent ?? 0
            canvas.drawText(text: "BATTERY", x: xRight, y: dialCy - mHy(m, 114.0), size: mSp(m, 13.5), weight: DashFontWeight.bold, color: withAlpha(lmPalette.textMuted, rightMusicA), align: DashTextAlign.right, kern: 1.5)
            canvas.drawGradientText(
                text: ctx.battery.percentText, x: xRight, y: dialCy - mHy(m, 68.0), size: mSp(m, 48.0),
                colors: [rgba(255.0, 255.0, 255.0, rightMusicA), rgba(230.0, 237.0, 247.0, rightMusicA), rgba(154.0, 167.0, 184.0, rightMusicA)],
                glowColor: rgba(0.0, 0.0, 0.0, 0.0), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false
            )
            let vr = ctx.battery.voltageText != nil && s.vehicleRangeKm != nil
                ? "\(ctx.battery.voltageText ?? "") · \(fmt0(s.vehicleRangeKm ?? 0.0))KM"
                : (ctx.battery.voltageText ?? "")
            if strLen(vr) > 0 {
                canvas.drawText(text: vr, x: xRight, y: dialCy - mHy(m, 22.0), size: mSp(m, 15.5), weight: DashFontWeight.bold, color: withAlpha(lmPalette.textSecondary, rightMusicA), align: DashTextAlign.right, monoDigits: true)
            }
            let bw = dMin(colW, mWx(m, 156.0))
            canvas.fillRect(rect: DashRect(x: xRight - bw, y: dialCy - mHy(m, 1.0), width: bw, height: mLine(m, 2.6)), color: rgba(255.0, 255.0, 255.0, 0.14 * rightMusicA))
            canvas.fillRect(rect: DashRect(x: xRight - bw * dClamp(toDouble(pct) / 100.0, 0.0, 1.0), y: dialCy - mHy(m, 1.0), width: bw * dClamp(toDouble(pct) / 100.0, 0.0, 1.0), height: mLine(m, 2.6)), color: withAlpha(pct <= 20 ? lmPalette.accentDanger : modeAccent, rightMusicA))
        }
        let hdr = !hasPower ? "LONG-G" : (smoothWatts < -40.0 ? "REGEN" : "OUTPUT")
        canvas.drawText(text: hdr, x: xRight, y: dialCy + mHy(m, 32.0), size: mSp(m, 13.5), weight: DashFontWeight.bold, color: withAlpha(lmPalette.textMuted, rightMusicA), align: DashTextAlign.right, kern: 1.5)
        canvas.drawGradientText(
            text: hasPower ? "\(roundInt(smoothWatts)) W" : "\(fmtSigned2(smoothG)) G",
            x: xRight, y: dialCy + mHy(m, 74.0), size: mSp(m, 40.0),
            colors: [rgba(255.0, 255.0, 255.0, rightMusicA), withAlpha(livePowerColor, rightMusicA), withAlpha(mixColor(livePowerColor, rgba(180.0, 180.0, 180.0), 0.18), rightMusicA)],
            glowColor: rgba(0.0, 0.0, 0.0, 0.0), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false
        )
        if hasCurrent {
            canvas.drawText(text: "\(fmt1(currentAmps)) A", x: xRight, y: dialCy + mHy(m, 118.0), size: mSp(m, 24.0), weight: DashFontWeight.bold, color: withAlpha(modeAccent, rightMusicA), align: DashTextAlign.right, monoDigits: true)
        }
    }

    // Normal Right Telemetry Wing
    let rightNormA = rightAlpha * normalMix
    if rightNormA <= 0.02 { return }
    let topY = work.minY + mHy(m, 30.0)
    canvas.drawText(text: snapshotClockText(s), x: xRight, y: topY, size: mSp(m, 32.0), weight: DashFontWeight.heavy, color: withAlpha(lmPalette.textPrimary, rightNormA), align: DashTextAlign.right, monoDigits: true, kern: 1.2)
    canvas.drawText(text: "TRIP \(fmt1(s.displayedTripDistanceKm)) KM", x: xRight, y: topY + mHy(m, 30.0), size: mSp(m, 16.5), weight: DashFontWeight.bold, color: withAlpha(lmPalette.textMuted, rightNormA), align: DashTextAlign.right, monoDigits: true, kern: 0.8)

    let midY = dialCy - mHy(m, 4.0)
    let hdr = !hasPower ? "LONG-G" : (smoothWatts < -40.0 ? "REGEN" : "OUTPUT")
    let pwrY = hasCurrent ? (midY - mHy(m, 14.0)) : (midY + mHy(m, 10.0))
    canvas.drawText(text: hdr, x: xRight, y: pwrY - mHy(m, 46.0), size: mSp(m, 14.0), weight: DashFontWeight.bold, color: withAlpha(lmPalette.textMuted, rightNormA), align: DashTextAlign.right, kern: 1.6)
    canvas.drawGradientText(
        text: hasPower ? "\(roundInt(smoothWatts)) W" : "\(fmtSigned2(smoothG)) G",
        x: xRight, y: pwrY, size: mSp(m, 46.0),
        colors: [rgba(255.0, 255.0, 255.0, rightNormA), withAlpha(livePowerColor, rightNormA), withAlpha(mixColor(livePowerColor, rgba(180.0, 180.0, 180.0), 0.18), rightNormA)],
        glowColor: rgba(0.0, 0.0, 0.0, 0.0), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false
    )
    if hasCurrent {
        let divY = midY + mHy(m, 16.0)
        let divW = dMin(colW, mWx(m, 178.0))
        canvas.fillRect(rect: DashRect(x: xRight - divW, y: divY, width: divW, height: mLine(m, 1.8)), color: withAlpha(livePowerColor, 0.72 * rightNormA))
        canvas.drawText(text: "\(fmt1(currentAmps)) A", x: xRight, y: divY + mHy(m, 38.0), size: mSp(m, 32.0), weight: DashFontWeight.bold, color: withAlpha(lmPalette.textSecondary, rightNormA), align: DashTextAlign.right, monoDigits: true)
    }
    let footY = work.maxY - tpmsReserveH - mHy(m, 20.0)
    let footText = hasPower ? "PK \(roundInt(s.peakPowerWatts))W  ·  MAX \(roundInt(s.maxSpeedKmh))" : "AVG \(fmt1(s.avgSpeedKmh))  ·  MAX \(roundInt(s.maxSpeedKmh))"
    canvas.drawText(text: footText, x: xRight, y: footY, size: mSp(m, 18.0), weight: DashFontWeight.bold, color: withAlpha(lmPalette.textSecondary, rightNormA), align: DashTextAlign.right, monoDigits: true)
}

// MARK: - Tasteful Noticeable Non-Pillar Nitro for LFA Metal

public func drawLfaClusterNitro(
    canvas: DashCanvas,
    ctx: NitroEffectContext
) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }

    let sp = ctx.screen
    let m = ctx.metrics
    let s = ctx.s
    let col = lmNitroColor(ctx.scheme, ctx.fx.effectTime)
    let hi = lightenColor(col, 0.65)

    let navEase = smoothstep(ctx.reactiveFX.navMix)
    let musicEase = smoothstep(dClamp(ctx.reactiveFX.mediaMix, 0.0, 1.0)) * (1.0 - navEase)
    let workW = sp.width - sp.leftInset - sp.rightInset
    let workH = sp.height - sp.topInset - sp.bottomInset
    let tpmsReserveH = s.tirePressure.hasSamples ? mHy(m, 26.0) : 0.0
    let baseR = dMin((workH - tpmsReserveH) * 0.460, workW * 0.230)
    let dialR = dLerp(baseR, baseR * 0.90, navEase)
    let baseCx = dLerp(sp.leftInset + workW * 0.5, sp.leftInset + workW * 0.5 + mWx(m, 48.0), musicEase)
    let dialCx = dLerp(baseCx, sp.leftInset + workW * 0.605, navEase)
    let dialCy = sp.topInset + (workH - tpmsReserveH) * 0.50 + mHy(m, 4.0)

    canvas.save()
    canvas.clipOutKeepouts()

    let pulse = 0.72 + 0.28 * dSin(ctx.fx.effectTime * 10.0)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: dialR * 1.04, startDeg: 0.0, endDeg: 360.0, color: withAlpha(col, 0.80 * pulse * mix), lineWidth: mLine(m, 3.8), cap: DashLineCap.butt)

    let rot1 = dRem(ctx.fx.effectTime * 225.0, 360.0)
    let rot2 = 360.0 - dRem(ctx.fx.effectTime * 165.0, 360.0)
    for i in 0..<4 {
        let a = rot1 + toDouble(i) * 90.0
        canvas.drawArc(cx: dialCx, cy: dialCy, radius: dialR * 1.11, startDeg: a, endDeg: a + 46.0, color: withAlpha(col, 0.96 * mix), lineWidth: mLine(m, 4.6), cap: DashLineCap.butt)
        canvas.drawArc(cx: dialCx, cy: dialCy, radius: dialR * 1.11, startDeg: a + 8.0, endDeg: a + 38.0, color: rgba(255.0, 255.0, 255.0, 0.88 * mix), lineWidth: mLine(m, 1.8), cap: DashLineCap.butt)
    }
    for i in 0..<6 {
        let a = rot2 + toDouble(i) * 60.0
        canvas.drawArc(cx: dialCx, cy: dialCy, radius: dialR * 1.18, startDeg: a, endDeg: a + 24.0, color: withAlpha(hi, 0.90 * mix), lineWidth: mLine(m, 2.4), cap: DashLineCap.butt)
    }

    let spanW = sp.width + 280.0
    for i in 0..<14 {
        let y = sp.topInset + 28.0 + dRem(toDouble(i) * 32.0, dMax(60.0, workH - 56.0))
        let spd = 860.0 + toDouble(i % 4) * 280.0
        let xHead = dRem(ctx.fx.effectTime * spd + toDouble(i) * 197.0, spanW) - 140.0
        let len = 70.0 + toDouble(i % 3) * 42.0
        let hitsCenter = dAbs(y - dialCy) < dialR * 0.62 && xHead > dialCx - dialR * 0.78 && (xHead - len) < dialCx + dialR * 0.78
        if !hitsCenter {
            canvas.drawLine(x1: xHead - len, y1: y, x2: xHead, y2: y, color: i % 3 == 0 ? rgba(255.0, 255.0, 255.0, 0.70 * mix) : withAlpha(col, 0.76 * mix), width: mLine(m, 2.2), cap: DashLineCap.butt)
        }
    }

    canvas.drawText(
        text: "NITRO",
        x: dialCx, y: dMax(sp.topInset + mHy(m, 14.0), dialCy - dialR * 1.24),
        size: mSp(m, 14.0), weight: DashFontWeight.heavy,
        color: withAlpha(hi, 0.96 * pulse * mix),
        align: DashTextAlign.center, kern: 3.4
    )
    let tankFrac = dClamp(s.nitro.levelPercent / 100.0, 0.0, 1.0)
    let tankR = dialR * 0.945
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: tankR, startDeg: 56.0, endDeg: 124.0, color: rgba(27.0, 34.0, 44.0, 0.90 * mix), lineWidth: mLine(m, 6.0), cap: DashLineCap.round)
    if tankFrac > 0.01 {
        let halfSpan = 34.0 * tankFrac
        canvas.drawArc(cx: dialCx, cy: dialCy, radius: tankR, startDeg: 90.0 - halfSpan, endDeg: 90.0 + halfSpan, color: withAlpha(hi, 0.98 * mix), lineWidth: mLine(m, 6.0), cap: DashLineCap.round)
    }

    canvas.restore()
}
