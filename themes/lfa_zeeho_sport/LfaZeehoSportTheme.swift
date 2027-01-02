// Copyright (c) 2026 RideSafe Wayne & ZEE5Dash Contributors
// ZEEHO GEAR v3.0 — Zero-Fog Obsidian-Titanium LFA Cluster for ZEEHO AE5i (1024x480)
// Modes: ECO / STREET / ZEEHO SPORT (Split-Armor Circular Dial) + Per-Mode 5-Tier Power Spectrum + Non-Pillar Nitro

import Foundation

// @ninebot-theme
// id: lfa_zeeho_sport
// name: ZEEHO GEAR
// shortTag: ZEEHO GEAR
// subtitle: ECO / STREET / ZEEHO SPORT · 纯黑零泛光 · 五阶功率色域 · 无边柱氮气
// author: RideSafe Wayne & ZEE5Dash
// appearance: dark
// brands: all
// screens: all
// tags: mechanical, racing, gear
// entry: drawLfaZeehoSportTheme
// nitroEntry: drawLfaZeehoSportNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: true
// mapBackdrop: true
// continuousDynamic: false
// usesGear: true
// customWallpaper: true

// MARK: - Constants & Obsidian Palette

private let zgDegToRad: Double = 0.017453292519943295
private let zgZeroDeg: Double = 180.0
private let zgRegenMinDeg: Double = 135.0
private let zgMaxMainDeg: Double = 375.0
private let zgMaxOutDeg: Double = 405.0
private let zgRegenMinKW: Double = -1.5
private let zgMaxOutKW: Double = 7.2

private let zgPalette = DashThemePalette(
    isDark: true,
    bgPrimary: rgba(5.0, 6.0, 8.0),
    surfaceFill: rgba(11.0, 14.0, 20.0),
    surfaceStroke: rgba(148.0, 168.0, 194.0, 0.28),
    trackFill: rgba(23.0, 28.0, 36.0),
    textPrimary: rgba(246.0, 249.0, 255.0),
    textSecondary: rgba(188.0, 199.0, 214.0),
    textMuted: rgba(126.0, 138.0, 156.0),
    accentPrimary: rgba(24.0, 230.0, 184.0),
    accentSecondary: rgba(255.0, 176.0, 24.0),
    accentWarn: rgba(255.0, 108.0, 24.0),
    accentDanger: rgba(255.0, 30.0, 60.0),
    accentRegen: rgba(28.0, 232.0, 158.0)
)

// MARK: - 4-Mode Resolution (1 = ASSISTANT / 2 = ECO / 3 = STREET / 4 = ZEEHO SPORT)

private func zgResolveMode(_ ctx: DashThemeContext) -> Int {
    if !ctx.effectiveGear.hasData {
        return 3 // Default clean STREET presentation when no gear sensor connected
    }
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

private func zgModeAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) } // P / PARK: Forged Slate-Blue
    if mode == 0 { return rgba(56.0, 178.0, 255.0) }   // H / HOLD: Electric Ice-Azure
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }  // 1 = ASSIST (walk gear): Quiet Neutral Titanium
    if mode == 2 { return rgba(24.0, 230.0, 184.0) }   // 2 = ECO: Ice-Jade
    if mode == 3 { return rgba(255.0, 176.0, 24.0) }   // 3 = STREET: Solar Amber
    if mode == 4 { return rgba(255.0, 30.0, 60.0) }    // 4 = ZEEHO SPORT: F-Sport Crimson
    if mode == -1 { return rgba(255.0, 112.0, 24.0) }  // REVERSE: Warning Orange
    return rgba(154.0, 166.0, 182.0)
}

// MARK: - Per-Mode 5-Tier Progressive Power Color Engine (-1.5 .. 7.2 kW)

private func zgModePowerColor(_ watts: Double, _ mode: Int) -> DashColor {
    if watts < -40.0 {
        let rt = dClamp((-watts) / 1500.0, 0.0, 1.0)
        return mixColor(rgba(24.0, 218.0, 152.0), rgba(68.0, 250.0, 188.0), rt)
    }
    let kw = dMax(0.0, watts / 1000.0)
    if mode == 1 || mode == 0 {
        // Walk / Neutral utility gear: quiet brushed titanium without custom theme styling
        return mixColor(rgba(156.0, 168.0, 184.0), rgba(212.0, 222.0, 236.0), dClamp(kw / 3.0, 0.0, 1.0))
    }
    if mode == 2 {
        // ECO: Glacier Mint -> Electric Cyan -> Deep Cobalt -> Caution Amber -> Crimson Redline
        if kw <= 1.2 { return mixColor(rgba(24.0, 232.0, 184.0), rgba(0.0, 214.0, 245.0), kw / 1.2) }
        if kw <= 2.5 { return mixColor(rgba(0.0, 214.0, 245.0), rgba(46.0, 140.0, 255.0), (kw - 1.2) / 1.3) }
        if kw <= 3.8 { return mixColor(rgba(46.0, 140.0, 255.0), rgba(255.0, 182.0, 36.0), (kw - 2.5) / 1.3) }
        if kw <= 5.0 { return mixColor(rgba(255.0, 182.0, 36.0), rgba(255.0, 86.0, 36.0), (kw - 3.8) / 1.2) }
        return mixColor(rgba(255.0, 86.0, 36.0), rgba(255.0, 28.0, 56.0), dClamp((kw - 5.0) / 2.2, 0.0, 1.0))
    }
    if mode == 4 {
        // ZEEHO SPORT: Titanium-White -> Track Yellow -> Racing Orange -> F-Sport Crimson -> White-Hot Redline
        if kw <= 1.2 { return mixColor(rgba(214.0, 226.0, 242.0), rgba(255.0, 224.0, 54.0), kw / 1.2) }
        if kw <= 2.5 { return mixColor(rgba(255.0, 224.0, 54.0), rgba(255.0, 114.0, 24.0), (kw - 1.2) / 1.3) }
        if kw <= 3.8 { return mixColor(rgba(255.0, 114.0, 24.0), rgba(255.0, 26.0, 56.0), (kw - 2.5) / 1.3) }
        if kw <= 5.4 { return mixColor(rgba(255.0, 26.0, 56.0), rgba(255.0, 10.0, 44.0), (kw - 3.8) / 1.6) }
        return mixColor(rgba(255.0, 10.0, 44.0), rgba(255.0, 238.0, 242.0), dClamp((kw - 5.4) / 1.8, 0.0, 1.0))
    }
    // STREET / NEUTRAL / REVERSE: Titanium Ice -> Champagne Gold -> Solar Amber -> Race Orange -> Crimson Redline
    if kw <= 1.2 { return mixColor(rgba(164.0, 206.0, 238.0), rgba(255.0, 212.0, 74.0), kw / 1.2) }
    if kw <= 2.5 { return mixColor(rgba(255.0, 212.0, 74.0), rgba(255.0, 162.0, 24.0), (kw - 1.2) / 1.3) }
    if kw <= 3.8 { return mixColor(rgba(255.0, 162.0, 24.0), rgba(255.0, 92.0, 26.0), (kw - 2.5) / 1.3) }
    if kw <= 5.0 { return mixColor(rgba(255.0, 92.0, 26.0), rgba(255.0, 34.0, 58.0), (kw - 3.8) / 1.2) }
    return mixColor(rgba(255.0, 34.0, 58.0), rgba(255.0, 14.0, 48.0), dClamp((kw - 5.0) / 2.2, 0.0, 1.0))
}

private func zgWattsToDeg(_ watts: Double) -> Double {
    let kw = dClamp(watts / 1000.0, zgRegenMinKW, zgMaxOutKW)
    if kw < 0.0 {
        if kw <= -1.0 { return zgRegenMinDeg + (kw + 1.5) * 36.0 }
        if kw <= -0.5 { return zgRegenMinDeg + 18.0 + (kw + 1.0) * 30.0 }
        return zgRegenMinDeg + 33.0 + (kw + 0.5) * 24.0
    }
    if kw <= 1.0 { return zgZeroDeg + kw * 36.0 }
    if kw <= 2.0 { return zgZeroDeg + 36.0 + (kw - 1.0) * 35.0 }
    if kw <= 3.0 { return zgZeroDeg + 71.0 + (kw - 2.0) * 34.0 }
    if kw <= 4.0 { return zgZeroDeg + 105.0 + (kw - 3.0) * 33.0 }
    if kw <= 5.0 { return zgZeroDeg + 138.0 + (kw - 4.0) * 30.0 }
    if kw <= 6.0 { return zgZeroDeg + 168.0 + (kw - 5.0) * 27.0 }
    return zgZeroDeg + 195.0 + (kw - 6.0) * 25.0
}

private func zgDegToKW(_ deg: Double) -> Double {
    if deg <= zgZeroDeg + 36.0 { return (deg - zgZeroDeg) / 36.0 }
    if deg <= zgZeroDeg + 71.0 { return 1.0 + (deg - zgZeroDeg - 36.0) / 35.0 }
    if deg <= zgZeroDeg + 105.0 { return 2.0 + (deg - zgZeroDeg - 71.0) / 34.0 }
    if deg <= zgZeroDeg + 138.0 { return 3.0 + (deg - zgZeroDeg - 105.0) / 33.0 }
    if deg <= zgZeroDeg + 168.0 { return 4.0 + (deg - zgZeroDeg - 138.0) / 30.0 }
    if deg <= zgMaxMainDeg { return 5.0 + (deg - zgZeroDeg - 168.0) / 27.0 }
    return 6.0 + (deg - zgMaxMainDeg) / 25.0
}

private func zgGToDeg(_ gVal: Double) -> Double {
    let g = dClamp(gVal, -1.0, 1.0)
    if g < 0.0 { return zgZeroDeg + g * 45.0 }
    return zgZeroDeg + g * 225.0
}

private func zgAngleX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos(deg * zgDegToRad)
}

private func zgAngleY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin(deg * zgDegToRad)
}

private func zgNitroColor(_ scheme: NitroColorScheme, _ phase: Double) -> DashColor {
    if scheme.isPrism {
        return nitroPrismColor(hueTurn: dRem(phase * 0.28, 1.0), sat: 0.90, bri: 1.0)
    }
    return scheme.speedGlow
}

// MARK: - Main Theme Entry

public func drawLfaZeehoSportTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "lfa_zeeho_sport",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let m = ctx.metrics
    let sp = ctx.screen
    let work = stage.workRect

    let mode = zgResolveMode(ctx)
    let isSport = mode == 4
    let modeAccent = zgModeAccent(mode)

    let shiftElapsed = ctx.fx.gearShiftElapsedSec
    let isSportCinema = isSport && ctx.effectiveGear.hasData && shiftElapsed >= 0.0 && shiftElapsed < 1.20
    let isNormalShift = !isSport && ctx.effectiveGear.hasData && shiftElapsed >= 0.0 && shiftElapsed < 0.42

    // Read-only host telemetry channels
    let hasPower = ctx.signals.hasPower
    let rawWatts = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let activeWatts = hasPower ? rawWatts : 0.0
    let rawG = dClamp(s.longitudinalG, -1.2, 1.2)
    let smoothWatts = hasPower
        ? ctx.fx.powerDialWattsSmooth + (activeWatts - ctx.fx.powerDialWattsSmooth) * 0.4
        : 0.0
    let smoothG = dClamp(ctx.fx.powerDialGSmooth + (rawG - ctx.fx.powerDialGSmooth) * 0.35, -1.2, 1.2)
    let needleDeg = hasPower ? zgWattsToDeg(smoothWatts) : zgGToDeg(smoothG)
    let livePowerColor = hasPower ? zgModePowerColor(smoothWatts, mode) : modeAccent

    // Staggered LFA Awakening Choreography:
    // At 0 km/h (parked, zero load), ONLY the circular central dial is shown;
    // the moment road speed or drive load appears, dial -> left wing -> guides -> right wing
    // cascade into view cleanly (and fold back in reverse when stopping).
    let easedSpeedKmh = ctx.fx.speedFrac * dMax(25.0, s.maxScaleKmh)
    var awakeMix = dClamp(easedSpeedKmh / 2.5, 0.0, 1.0)
    awakeMix = dMax(awakeMix, dClamp((ctx.fx.loadOutFrac + ctx.fx.loadRegenFrac) * 3.0, 0.0, 1.0))
    awakeMix = dMax(awakeMix, dClamp(ctx.fx.nitroMix, 0.0, 1.0))
    awakeMix = dMax(awakeMix, dClamp(stage.navMixEase, 0.0, 1.0))
    if s.wallpaper.dynamicRidingVeil {
        awakeMix = dMax(awakeMix, dClamp(ctx.fx.wallpaperRideMix, 0.0, 1.0))
    }
    let awakeDial = smoothstep(dClamp(awakeMix / 0.45, 0.0, 1.0))
    let awakeLeft = smoothstep(dClamp((awakeMix - 0.10) / 0.55, 0.0, 1.0))
    let awakeGuides = smoothstep(dClamp((awakeMix - 0.20) / 0.50, 0.0, 1.0))
    let awakeRight = smoothstep(dClamp((awakeMix - 0.30) / 0.55, 0.0, 1.0))

    // Pure pitch-black #050608 obsidian backdrop (ZERO cheap gradient fog or edge washes!)
    let usedWallpaper = drawThemeBackdrop(canvas: canvas, ctx: ctx, fallbackOuterColor: zgPalette.bgPrimary)
    if !usedWallpaper {
        canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height), color: zgPalette.bgPrimary)
    }

    // Geometry (Scheme B: LFA-style right bezel slide +58px when music is playing)
    let navEase = smoothstep(stage.navMixEase)
    let musicEase = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0)) * (1.0 - navEase)
    let hasTPMS = hasPriorityTirePressure(ctx)
    let tpmsReserveH = hasTPMS ? mHy(m, 26.0) : 0.0
    let availH = work.height - tpmsReserveH
    let baseR = dMin(availH * 0.455, work.width * 0.228)
    let navR = baseR * 0.90
    let dialR = dLerp(baseR, navR, navEase) * dLerp(0.955, 1.0, awakeDial)
    let shiftedCx = work.minX + work.width * 0.605
    let musicShiftedCx = work.midX + mWx(m, 48.0)
    let baseDialCx = dLerp(work.midX, musicShiftedCx, musicEase)
    let dialCx = dLerp(baseDialCx, shiftedCx, navEase)
    let dialCy = work.minY + availH * 0.50 + mHy(m, 4.0)

    let navW = dMax(120.0, (shiftedCx - navR) - work.minX - mWx(m, 24.0))
    let customNavRect = DashRect(
        x: work.minX + mWx(m, 12.0),
        y: work.minY + mHy(m, 12.0),
        width: navW,
        height: dMax(80.0, availH - mHy(m, 24.0))
    )

    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()

    // Navigation viewport if active
    if navEase > 0.01 {
        let navPlacement = SlotPlacement(rect: customNavRect, alpha: navEase, scale: 1.0)
        drawNavViewportWidget(
            canvas: canvas, slot: navPlacement,
            slideOffsetX: stage.navSlideOffsetX,
            ctx: ctx, pal: zgPalette,
            frameStyle: NavFrameStyle.seamlessVignette
        )
    }

    let peakPowerW = dMax(s.peakPowerWatts, powerFX.holdWatts)

    if isSportCinema {
        // 3-Act Pure-Mechanical Typography Cinema (0.00s .. 1.20s): Implode -> ZEEHO -> Laser Cut -> ZEEHO SPORT -> Split-Armor Dial
        drawZgSportCinema(
            canvas: canvas, work: work, sp: sp, m: m, ctx: ctx,
            dialCx: dialCx, dialCy: dialCy, dialR: dialR,
            navEase: navEase, hasPower: hasPower, smoothWatts: smoothWatts,
            smoothG: smoothG, peakPowerW: peakPowerW, needleDeg: needleDeg,
            livePowerColor: livePowerColor, elapsed: shiftElapsed,
            awakeLeft: awakeLeft, awakeGuides: awakeGuides, awakeRight: awakeRight,
            tpmsReserveH: tpmsReserveH
        )
    } else {
        let normalScale = isNormalShift ? dLerp(0.94, 1.0, smoothstep(dClamp(shiftElapsed / 0.42, 0.0, 1.0))) : 1.0
        let wingShiftMul = isNormalShift ? smoothstep(dClamp(shiftElapsed / 0.36, 0.0, 1.0)) : 1.0

        drawZgCleanWings(
            canvas: canvas, work: work, m: m, ctx: ctx,
            dialCx: dialCx, dialCy: dialCy, dialR: dialR,
            mode: mode, modeAccent: modeAccent, livePowerColor: livePowerColor,
            hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
            navEase: navEase,
            musicEase: musicEase,
            leftAlpha: awakeLeft * wingShiftMul,
            guidesAlpha: awakeGuides * wingShiftMul,
            rightAlpha: awakeRight * wingShiftMul,
            tpmsReserveH: tpmsReserveH
        )

        if isSport {
            drawZgSportCircularArmorDial(
                canvas: canvas, m: m, ctx: ctx,
                cx: dialCx, cy: dialCy, r: dialR,
                hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
                peakPowerW: peakPowerW, needleDeg: needleDeg,
                livePowerColor: livePowerColor, unfoldT: 1.0
            )
        } else {
            drawZgEcoStreetCircularDial(
                canvas: canvas, m: m, ctx: ctx,
                cx: dialCx, cy: dialCy, r: dialR * normalScale,
                mode: mode, modeAccent: modeAccent,
                hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
                peakPowerW: peakPowerW, needleDeg: needleDeg,
                livePowerColor: livePowerColor, alpha: 1.0
            )
        }
    }

    if hasTPMS {
        let tpW = dMin(work.width - mWx(m, 32.0), mWx(m, 440.0))
        let tpRect = DashRect(
            x: work.midX - tpW * 0.5,
            y: work.maxY - mHy(m, 25.0),
            width: tpW, height: mHy(m, 24.0)
        )
        drawTirePressureWidget(canvas: canvas, rect: tpRect, ctx: ctx, pal: zgPalette, showFrame: false)
    }

    canvas.restore()
}

// MARK: - 3-Act Pure-Mechanical Cinema (Implode -> ZEEHO -> Laser Cut -> ZEEHO SPORT -> Split-Armor Unfold)

private func drawZgSportCinema(
    canvas: DashCanvas,
    work: DashRect,
    sp: DashScreenProfile,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    dialCx: Double,
    dialCy: Double,
    dialR: Double,
    navEase: Double,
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
    if elapsed < 0.32 {
        // Act 1 (0.00s .. 0.32s): Previous STREET dial collapses inward -> metallic "ZEEHO"
        let p = smoothstep(dClamp(elapsed / 0.28, 0.0, 1.0))
        let shrink = dLerp(1.0, 0.26, p * p)
        let oldA = dClamp(1.0 - p * 1.25, 0.0, 1.0)
        if oldA > 0.02 {
            drawZgCleanWings(
                canvas: canvas, work: work, m: m, ctx: ctx,
                dialCx: dialCx, dialCy: dialCy, dialR: dialR,
                mode: 3, modeAccent: zgModeAccent(3), livePowerColor: zgModePowerColor(smoothWatts, 3),
                hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
                navEase: navEase,
                musicEase: smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0)) * (1.0 - navEase),
                leftAlpha: oldA * awakeLeft,
                guidesAlpha: oldA * awakeGuides,
                rightAlpha: oldA * awakeRight,
                tpmsReserveH: tpmsReserveH
            )
            drawZgEcoStreetCircularDial(
                canvas: canvas, m: m, ctx: ctx,
                cx: dialCx, cy: dialCy, r: dialR * shrink,
                mode: 3, modeAccent: zgModeAccent(3),
                hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
                peakPowerW: peakPowerW, needleDeg: needleDeg,
                livePowerColor: zgModePowerColor(smoothWatts, 3), alpha: oldA
            )
        }

        // 16 sharp converging mechanical hairline vectors (zero fog!)
        let lAlpha = dSin(dClamp(elapsed / 0.32, 0.0, 1.0) * 3.14159265)
        for i in 0..<16 {
            let deg = toDouble(i) * 22.5
            let r0 = dLerp(dialR * 2.4, dialR * 0.22, p)
            let r1 = dMax(0.0, r0 - dialR * 0.55)
            canvas.drawLine(
                x1: zgAngleX(dialCx, r0, deg), y1: zgAngleY(dialCy, r0, deg),
                x2: zgAngleX(dialCx, r1, deg), y2: zgAngleY(dialCy, r1, deg),
                color: rgba(255.0, 176.0, 24.0, 0.58 * lAlpha),
                width: mLine(m, 1.5), cap: DashLineCap.butt
            )
        }

        if elapsed > 0.12 {
            let zt = smoothstep(dClamp((elapsed - 0.12) / 0.18, 0.0, 1.0))
            drawZgZeehoSportWordmark(canvas: canvas, m: m, cx: dialCx, cy: dialCy, scale: dLerp(1.85, 1.50, zt), sportReveal: 0.0, alpha: zt)
        }
    } else if elapsed < 0.78 {
        // Act 2 (0.32s .. 0.78s): Crimson horizontal laser cut -> ZEEHO morphs into ZEEHO SPORT
        let p = dClamp((elapsed - 0.32) / 0.46, 0.0, 1.0)
        if p < 0.46 {
            let lt = p / 0.46
            let lw = sp.width * smoothstep(lt)
            canvas.drawLine(
                x1: dialCx - lw * 0.5, y1: dialCy, x2: dialCx + lw * 0.5, y2: dialCy,
                color: rgba(255.0, 30.0, 60.0, (1.0 - lt) * 0.96),
                width: mLine(m, 3.2), cap: DashLineCap.butt
            )
            canvas.drawLine(
                x1: dialCx - lw * 0.35, y1: dialCy, x2: dialCx + lw * 0.35, y2: dialCy,
                color: rgba(255.0, 255.0, 255.0, (1.0 - lt) * 0.92),
                width: mLine(m, 1.2), cap: DashLineCap.butt
            )
        }

        let sportReveal = smoothstep(dClamp(p / 0.52, 0.0, 1.0))
        drawZgZeehoSportWordmark(canvas: canvas, m: m, cx: dialCx, cy: dialCy, scale: 1.50, sportReveal: sportReveal, alpha: 1.0)

        if p > 0.40 {
            let wt = (p - 0.40) / 0.60
            canvas.drawArc(
                cx: dialCx, cy: dialCy, radius: dialR * (0.24 + wt * 2.15),
                startDeg: 0.0, endDeg: 360.0,
                color: rgba(255.0, 30.0, 60.0, (1.0 - wt) * 0.85),
                lineWidth: mLine(m, 2.4), cap: DashLineCap.butt
            )
        }
    } else {
        // Act 3 (0.78s .. 1.20s): 4-Piece Split-Armor Circular Sport Dial rotates & locks open!
        let p = smoothstep(dClamp((elapsed - 0.78) / 0.40, 0.0, 1.0))
        drawZgCleanWings(
            canvas: canvas, work: work, m: m, ctx: ctx,
            dialCx: dialCx, dialCy: dialCy, dialR: dialR,
            mode: 4, modeAccent: zgModeAccent(4), livePowerColor: livePowerColor,
            hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
            navEase: navEase,
            musicEase: smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0)) * (1.0 - navEase),
            leftAlpha: p * awakeLeft,
            guidesAlpha: p * awakeGuides,
            rightAlpha: p * awakeRight,
            tpmsReserveH: tpmsReserveH
        )
        drawZgSportCircularArmorDial(
            canvas: canvas, m: m, ctx: ctx,
            cx: dialCx, cy: dialCy, r: dialR,
            hasPower: hasPower, smoothWatts: smoothWatts, smoothG: smoothG,
            peakPowerW: peakPowerW, needleDeg: needleDeg,
            livePowerColor: livePowerColor, unfoldT: p
        )
        if p < 0.72 {
            let gt = smoothstep(p / 0.72)
            drawZgZeehoSportWordmark(
                canvas: canvas, m: m,
                cx: dialCx, cy: dLerp(dialCy, dialCy + dialR * 0.80, gt),
                scale: dLerp(1.50, 0.72, gt), sportReveal: 1.0, alpha: 1.0 - gt
            )
        }
    }
}

// MARK: - ALL-CAPS Frameless "ZEEHO" -> "ZEEHO SPORT" Wordmark (Zero Box!)

private func drawZgZeehoSportWordmark(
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

    canvas.drawGradientText(
        text: "ZEEHO",
        x: cx + shiftLeft,
        y: cy,
        size: pt,
        colors: [
            rgba(255.0, 255.0, 255.0, alpha),
            rgba(230.0, 237.0, 248.0, alpha),
            rgba(152.0, 164.0, 184.0, alpha)
        ],
        glowColor: rgba(0.0, 0.0, 0.0, 0.0),
        skew: 0.16,
        align: DashTextAlign.center,
        kern: 2.6 * scale,
        horizontal: false
    )

    if sr > 0.02 {
        let sx = dLerp(mWx(m, 108.0) * scale, mWx(m, 58.0) * scale, sr)
        let sa = alpha * sr
        canvas.drawGradientText(
            text: "SPORT",
            x: cx + sx,
            y: cy,
            size: pt,
            colors: [
                rgba(255.0, 88.0, 108.0, sa),
                rgba(255.0, 30.0, 60.0, sa),
                rgba(212.0, 12.0, 42.0, sa)
            ],
            glowColor: rgba(0.0, 0.0, 0.0, 0.0),
            skew: 0.16,
            align: DashTextAlign.center,
            kern: 2.6 * scale,
            horizontal: false
        )
        let ulW = mWx(m, 206.0) * scale * sr
        canvas.fillRect(
            rect: DashRect(x: cx - ulW * 0.5, y: cy + pt * 0.62, width: ulW, height: mLine(m, 1.8)),
            color: rgba(255.0, 30.0, 60.0, sa)
        )
    }
}

// MARK: - Shared Pitch-Black Wings (NO Gear Near Power!)

private func drawZgCleanWings(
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
    let leftDx = (1.0 - leftAlpha) * mWx(m, 34.0)
    let rightDx = (1.0 - rightAlpha) * mWx(m, 34.0)

    // Precision architectural hairline rails (zero glow fog)
    let topRy = dialCy - dialR * 0.43
    let botRy = dialCy + dialR * 0.55
    let railCol = isSport ? rgba(255.0, 30.0, 60.0, 0.45 * guidesAlpha) : rgba(180.0, 196.0, 216.0, 0.22 * guidesAlpha)

    let normalMix = 1.0 - musicEase
    let leftWingAlpha = leftAlpha * (1.0 - navEase) * normalMix
    if guidesAlpha > 0.02 {
        if (1.0 - navEase) * normalMix > 0.02 {
            let lxStart = work.minX + mWx(m, 26.0)
            let lxEnd = dialCx - dialR * 1.13
            if lxEnd > lxStart + 20.0 {
                let lRailCol = withAlpha(railCol, railCol.a * normalMix)
                canvas.drawLine(x1: lxStart, y1: topRy, x2: lxEnd, y2: topRy, color: lRailCol, width: mLine(m, 1.2), cap: DashLineCap.butt)
                canvas.drawLine(x1: lxStart, y1: botRy, x2: lxEnd, y2: botRy, color: lRailCol, width: mLine(m, 1.2), cap: DashLineCap.butt)
            }
        }
        let rxStart = dialCx + dialR * 1.13
        let rxEnd = work.maxX - mWx(m, 26.0)
        if rxEnd > rxStart + 20.0 && normalMix > 0.02 {
            let rRailCol = withAlpha(railCol, railCol.a * normalMix)
            canvas.drawLine(x1: rxStart, y1: topRy, x2: rxEnd, y2: topRy, color: rRailCol, width: mLine(m, 1.2), cap: DashLineCap.butt)
            canvas.drawLine(x1: rxStart, y1: botRy, x2: rxEnd, y2: botRy, color: rRailCol, width: mLine(m, 1.2), cap: DashLineCap.butt)
        }
    }

    // Sport-only sharp crimson mecha chevrons (< >) framing the circular dial
    if isSport && guidesAlpha > 0.02 {
        let chevCol = rgba(255.0, 30.0, 60.0, 0.90 * guidesAlpha)
        let chevW = mLine(m, 2.2)
        let chevH = dialR * 0.27
        let chevDx = mWx(m, 14.0)
        if (1.0 - navEase) > 0.02 {
            let bxL = dialCx - dialR * 1.16
            canvas.drawLine(x1: bxL - chevDx, y1: dialCy - chevH, x2: bxL, y2: dialCy, color: chevCol, width: chevW, cap: DashLineCap.butt)
            canvas.drawLine(x1: bxL, y1: dialCy, x2: bxL - chevDx, y2: dialCy + chevH, color: chevCol, width: chevW, cap: DashLineCap.butt)
        }
        let bxR = dialCx + dialR * 1.16
        canvas.drawLine(x1: bxR + chevDx, y1: dialCy - chevH, x2: bxR, y2: dialCy, color: chevCol, width: chevW, cap: DashLineCap.butt)
        canvas.drawLine(x1: bxR, y1: dialCy, x2: bxR + chevDx, y2: dialCy + chevH, color: chevCol, width: chevW, cap: DashLineCap.butt)
    }

    // ---- LEFT WING ----
    if leftWingAlpha > 0.02 {
        let xLeft = work.minX + mWx(m, 28.0) + leftDx
        let maxRight = dialCx - dialR * 1.14
        let colW = dMax(mWx(m, 140.0), maxRight - xLeft)

        let src = sourceIndicator(s: s, darkStyle: true)
        let srcLabel: String
        if s.telemetrySource == TelemetrySource.externalController && s.batterySourceKind == BatterySourceKind.smartBMS {
            srcLabel = "CTRL · BMS"
        } else if s.telemetrySource == TelemetrySource.externalController {
            srcLabel = "CTRL LIVE"
        } else if s.batterySourceKind == BatterySourceKind.smartBMS {
            srcLabel = "BMS LIVE"
        } else {
            srcLabel = src.label
        }
        let topY = work.minY + mHy(m, 28.0)
        canvas.fillRect(
            rect: DashRect(x: xLeft, y: topY - mPx(m, 3.0), width: mPx(m, 6.0), height: mPx(m, 6.0)),
            color: withAlpha(modeAccent, leftWingAlpha)
        )
        canvas.drawText(
            text: srcLabel,
            x: xLeft + mPx(m, 14.0), y: topY,
            size: mSp(m, 14.5), weight: DashFontWeight.bold,
            color: withAlpha(zgPalette.textSecondary, leftWingAlpha),
            align: DashTextAlign.left, kern: 1.0
        )

        let blockMidY = dialCy - mHy(m, 6.0)
        if ctx.battery.hasData {
            let pct = ctx.battery.percent ?? 0
            canvas.drawText(
                text: "BATTERY",
                x: xLeft, y: blockMidY - mHy(m, 62.0),
                size: mSp(m, 14.0), weight: DashFontWeight.bold,
                color: withAlpha(zgPalette.textMuted, leftWingAlpha),
                align: DashTextAlign.left, kern: 1.5
            )
            canvas.drawGradientText(
                text: ctx.battery.percentText,
                x: xLeft, y: blockMidY - mHy(m, 14.0),
                size: mSp(m, 56.0),
                colors: [
                    rgba(255.0, 255.0, 255.0, leftWingAlpha),
                    rgba(230.0, 237.0, 247.0, leftWingAlpha),
                    rgba(154.0, 167.0, 184.0, leftWingAlpha)
                ],
                glowColor: rgba(0.0, 0.0, 0.0, 0.0),
                skew: isSport ? 0.12 : 0.0,
                align: DashTextAlign.left,
                kern: 0.0,
                horizontal: false
            )

            let barW = dMin(colW, mWx(m, 198.0))
            let barH = mHy(m, 12.0)
            let barY = blockMidY + mHy(m, 22.0)
            let gap = mWx(m, 4.0)
            let segW = (barW - gap * 9.0) / 10.0
            let skewPx = mWx(m, 3.0)
            let litCount = iClamp(roundInt(toDouble(pct) / 10.0), 0, 10)
            for i in 0..<10 {
                let sx = xLeft + toDouble(i) * (segW + gap)
                let isLit = i < litCount
                let segCol: DashColor
                if !isLit {
                    segCol = rgba(30.0, 36.0, 46.0, leftWingAlpha)
                } else if i < 2 {
                    segCol = withAlpha(zgPalette.accentDanger, leftWingAlpha)
                } else if isSport {
                    segCol = rgba(226.0, 232.0, 242.0, leftWingAlpha)
                } else {
                    segCol = withAlpha(modeAccent, leftWingAlpha)
                }
                let p = DashPath()
                p.moveTo(sx + skewPx, barY)
                p.lineTo(sx + segW + skewPx, barY)
                p.lineTo(sx + segW, barY + barH)
                p.lineTo(sx, barY + barH)
                p.close()
                canvas.fillPath(path: p, color: segCol)
            }

            if let vt = ctx.battery.voltageText {
                canvas.drawText(
                    text: vt,
                    x: xLeft, y: barY + barH + mHy(m, 38.0),
                    size: mSp(m, 34.0), weight: DashFontWeight.bold,
                    color: withAlpha(isSport ? rgba(230.0, 237.0, 247.0) : rgba(242.0, 193.0, 90.0), leftWingAlpha),
                    align: DashTextAlign.left, monoDigits: true
                )
            }
        } else {
            canvas.drawText(
                text: "MAX SPEED",
                x: xLeft, y: blockMidY - mHy(m, 48.0),
                size: mSp(m, 14.0), weight: DashFontWeight.bold,
                color: withAlpha(zgPalette.textMuted, leftWingAlpha),
                align: DashTextAlign.left, kern: 1.5
            )
            canvas.drawText(
                text: "\(fmt0(s.maxSpeedKmh)) KM/H",
                x: xLeft, y: blockMidY + mHy(m, 4.0),
                size: mSp(m, 38.0), weight: DashFontWeight.heavy,
                color: withAlpha(zgPalette.textPrimary, leftWingAlpha),
                align: DashTextAlign.left, monoDigits: true
            )
        }

        let footY = work.maxY - tpmsReserveH - mHy(m, 20.0)
        let footText: String
        if let rng = s.vehicleRangeKm, ctx.battery.voltageText != nil {
            footText = "RNG \(fmt0(rng))KM  ·  AVG \(fmt1(s.avgSpeedKmh))"
        } else {
            footText = "AVG  \(fmt1(s.avgSpeedKmh)) KM/H"
        }
        canvas.drawText(
            text: footText,
            x: xLeft, y: footY,
            size: mSp(m, 18.0), weight: DashFontWeight.bold,
            color: withAlpha(zgPalette.textSecondary, leftWingAlpha),
            align: DashTextAlign.left, monoDigits: true
        )
    }

    // ---- LEFT MUSIC STAGE (Scheme B: Stays visible while parked at 0 km/h if music is playing!) ----
    if musicEase > 0.02 {
        drawZgLeftMusicStage(
            canvas: canvas, work: work, m: m, ctx: ctx,
            dialCx: dialCx, dialCy: dialCy, dialR: dialR,
            modeAccent: modeAccent, alpha: musicEase
        )
    }

    // ---- RIGHT WING ----
    if rightAlpha <= 0.02 { return }
    let xRight = work.maxX - mWx(m, 28.0) - rightDx
    let minLeft = dialCx + dialR * 1.12
    let colW = dMax(mWx(m, 118.0), xRight - minLeft)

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

    // Scheme B Music Mode: Combined Right Telemetry Column (Upper = Battery, Lower = Power)
    let rightMusicAlpha = rightAlpha * musicEase
    if rightMusicAlpha > 0.02 {
        drawZgRightCombinedTelemetry(
            canvas: canvas, m: m, ctx: ctx,
            xRight: xRight, dialCy: dialCy, colW: colW,
            modeAccent: modeAccent, livePowerColor: livePowerColor,
            isSport: isSport, hasPower: hasPower, smoothWatts: smoothWatts,
            smoothG: smoothG, hasCurrent: hasCurrent, currentAmps: currentAmps,
            alpha: rightMusicAlpha
        )
    }

    let rightNormAlpha = rightAlpha * normalMix
    if rightNormAlpha <= 0.02 { return }

    let topY = work.minY + mHy(m, 30.0)
    canvas.drawText(
        text: snapshotClockText(s),
        x: xRight, y: topY,
        size: mSp(m, 32.0), weight: DashFontWeight.heavy,
        color: withAlpha(zgPalette.textPrimary, rightNormAlpha),
        align: DashTextAlign.right, monoDigits: true, kern: 1.2
    )
    canvas.drawText(
        text: "TRIP \(fmt1(s.displayedTripDistanceKm)) KM",
        x: xRight, y: topY + mHy(m, 30.0),
        size: mSp(m, 16.5), weight: DashFontWeight.bold,
        color: withAlpha(zgPalette.textMuted, rightNormAlpha),
        align: DashTextAlign.right, monoDigits: true, kern: 0.8
    )

    let pwrPt = dLerp(mSp(m, 46.0), mSp(m, 34.0), navEase)
    let curPt = dLerp(mSp(m, 32.0), mSp(m, 24.0), navEase)

    let midY = dialCy - mHy(m, 4.0)
    let headerText = !hasPower ? "LONG-G" : (smoothWatts < -40.0 ? "REGEN" : "OUTPUT")
    let pwrNumY = hasCurrent ? (midY - mHy(m, 14.0)) : (midY + mHy(m, 10.0))
    canvas.drawText(
        text: headerText,
        x: xRight, y: pwrNumY - mHy(m, 46.0),
        size: mSp(m, 14.0), weight: DashFontWeight.bold,
        color: withAlpha(zgPalette.textMuted, rightNormAlpha),
        align: DashTextAlign.right, kern: 1.6
    )

    let mainText = hasPower ? "\(roundInt(smoothWatts)) W" : "\(fmtSigned2(smoothG)) G"
    canvas.drawGradientText(
        text: mainText,
        x: xRight, y: pwrNumY,
        size: pwrPt,
        colors: [
            rgba(255.0, 255.0, 255.0, rightNormAlpha),
            withAlpha(livePowerColor, rightNormAlpha),
            withAlpha(mixColor(livePowerColor, rgba(180.0, 180.0, 180.0), 0.18), rightNormAlpha)
        ],
        glowColor: rgba(0.0, 0.0, 0.0, 0.0),
        skew: isSport ? 0.12 : 0.0,
        align: DashTextAlign.right,
        kern: 0.0,
        horizontal: false
    )

    if hasCurrent {
        let divY = midY + mHy(m, 16.0)
        let divW = dMin(colW, mWx(m, 178.0))
        canvas.fillRect(
            rect: DashRect(x: xRight - divW, y: divY, width: divW, height: mLine(m, 1.8)),
            color: withAlpha(livePowerColor, 0.72 * rightNormAlpha)
        )
        canvas.drawText(
            text: "\(fmt1(currentAmps)) A",
            x: xRight, y: divY + mHy(m, 38.0),
            size: curPt, weight: DashFontWeight.bold,
            color: withAlpha(zgPalette.textSecondary, rightNormAlpha),
            align: DashTextAlign.right, monoDigits: true
        )
    }

    let footAlpha = rightNormAlpha * (1.0 - navEase * 0.85)
    if footAlpha > 0.04 {
        let footY = work.maxY - tpmsReserveH - mHy(m, 20.0)
        let footText = hasPower
            ? "PK \(roundInt(s.peakPowerWatts))W  ·  MAX \(roundInt(s.maxSpeedKmh))"
            : "AVG \(fmt1(s.avgSpeedKmh))  ·  MAX \(roundInt(s.maxSpeedKmh))"
        canvas.drawText(
            text: footText,
            x: xRight, y: footY,
            size: mSp(m, 18.0), weight: DashFontWeight.bold,
            color: withAlpha(zgPalette.textSecondary, footAlpha),
            align: DashTextAlign.right, monoDigits: true
        )
    }
}

// MARK: - Scheme B Left Music & Lyrics Stage + Right Combined Telemetry Column

private func zgFormatClockMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let mins = sec / 60
    let rem = sec - mins * 60
    return "\(mins):\(fmtInt2(rem))"
}

private func drawZgLeftMusicStage(
    canvas: DashCanvas,
    work: DashRect,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    dialCx: Double,
    dialCy: Double,
    dialR: Double,
    modeAccent: DashColor,
    alpha: Double
) {
    let s = ctx.s
    let slideX = (1.0 - alpha) * -mWx(m, 22.0)
    let x0 = work.minX + mWx(m, 28.0) + slideX
    let availW = dMax(mWx(m, 190.0), (dialCx - dialR * 1.14) - (work.minX + mWx(m, 28.0)))
    let y0 = dialCy - mHy(m, 134.0)
    let coverSize = mPx(m, 108.0)

    // 1. Larger 108x108 Rounded Album Art (optimized for single-line live lyrics)
    if s.mediaHasArt {
        canvas.drawImage(
            name: "__media_album_art",
            cx: x0 + coverSize * 0.5,
            cy: y0 + coverSize * 0.5,
            width: coverSize,
            height: coverSize,
            alpha: alpha
        )
    } else {
        let coverRect = DashRect(x: x0, y: y0, width: coverSize, height: coverSize)
        canvas.drawSolidCard(
            rect: coverRect,
            fill: rgba(16.0, 20.0, 27.0, alpha),
            stroke: withAlpha(modeAccent, 0.50 * alpha),
            radius: mPx(m, 14.0)
        )
        let discCx = x0 + coverSize * 0.54
        let discCy = y0 + coverSize * 0.54
        canvas.drawArc(cx: discCx, cy: discCy, radius: coverSize * 0.32, startDeg: 0.0, endDeg: 360.0, color: withAlpha(modeAccent, 0.58 * alpha), lineWidth: mLine(m, 1.8), cap: DashLineCap.butt)
        canvas.drawArc(cx: discCx, cy: discCy, radius: coverSize * 0.19, startDeg: 0.0, endDeg: 360.0, color: rgba(255.0, 255.0, 255.0, 0.24 * alpha), lineWidth: mLine(m, 1.2), cap: DashLineCap.butt)
        canvas.fillCircle(cx: discCx, cy: discCy, radius: mPx(m, 6.0), color: withAlpha(modeAccent, 0.92 * alpha))
    }

    // 2. Enlarged NOW PLAYING + Song/Album + Artist next to cover
    let metaX = x0 + coverSize + mWx(m, 16.0)
    let metaMaxUnits = iMax(10, roundInt((availW - coverSize - mWx(m, 16.0)) / mSp(m, 8.6)))
    canvas.drawText(
        text: "NOW PLAYING",
        x: metaX, y: y0 + mHy(m, 14.0),
        size: mSp(m, 12.0), weight: DashFontWeight.bold,
        color: withAlpha(modeAccent, 0.90 * alpha),
        align: DashTextAlign.left, kern: 1.8
    )

    let topTitle = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaArtist) > 0 ? s.mediaArtist : "ZEEHO AUDIO")
    let subArtist = strLen(s.mediaAlbum) > 0 && strLen(s.mediaArtist) > 0 ? s.mediaArtist : ""

    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(
        text: strWrapLine(topTitle, metaMaxUnits, 0),
        x: metaX, y: y0 + mHy(m, 48.0),
        size: mSp(m, 22.0), weight: DashFontWeight.bold,
        color: rgba(246.0, 249.0, 255.0, alpha),
        align: DashTextAlign.left
    )
    if strLen(subArtist) > 0 {
        canvas.drawText(
            text: strWrapLine(subArtist, metaMaxUnits + 2, 0),
            x: metaX, y: y0 + mHy(m, 82.0),
            size: mSp(m, 16.5), weight: DashFontWeight.medium,
            color: rgba(190.0, 202.0, 218.0, 0.84 * alpha),
            align: DashTextAlign.left
        )
    }

    // 3. Large Single/Two-Line Live Lyric
    let lyricText = strLen(s.mediaTitle) > 0 ? s.mediaTitle : topTitle
    let lyricFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.28, 0.0, 1.0))
    let lyricA = alpha * dLerp(0.25, 1.0, lyricFade)
    let lyricYOffset = (1.0 - lyricFade) * mHy(m, 6.0)
    let lyricUnits = iClamp(roundInt(availW / mSp(m, 15.0)), 12, 22)
    let line0 = strWrapLine(lyricText, lyricUnits, 0)
    let line1 = strWrapLine(lyricText, lyricUnits, 1)
    let lyricBaseY = y0 + coverSize + mHy(m, 42.0) + lyricYOffset

    if strLen(line0) > 0 {
        canvas.drawText(
            text: line0,
            x: x0, y: lyricBaseY,
            size: mSp(m, 28.0), weight: DashFontWeight.bold,
            color: rgba(255.0, 255.0, 255.0, lyricA),
            align: DashTextAlign.left
        )
    }
    if strLen(line1) > 0 {
        canvas.drawText(
            text: line1,
            x: x0, y: lyricBaseY + mHy(m, 38.0),
            size: mSp(m, 28.0), weight: DashFontWeight.bold,
            color: rgba(240.0, 244.0, 250.0, lyricA * 0.94),
            align: DashTextAlign.left
        )
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)

    // 4. Progress Bar + Larger Timestamps
    let progY = y0 + mHy(m, 244.0)
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.fillRect(
        rect: DashRect(x: x0, y: progY, width: availW, height: mLine(m, 2.5)),
        color: rgba(255.0, 255.0, 255.0, 0.16 * alpha)
    )
    if prog > 0.005 {
        canvas.fillRect(
            rect: DashRect(x: x0, y: progY, width: availW * prog, height: mLine(m, 2.5)),
            color: withAlpha(modeAccent, alpha)
        )
    }
    if s.mediaDurationSec > 1.0 {
        let curSec = s.mediaDurationSec * prog
        canvas.drawText(
            text: zgFormatClockMMSS(curSec),
            x: x0, y: progY + mHy(m, 18.0),
            size: mSp(m, 13.5), weight: DashFontWeight.bold,
            color: rgba(188.0, 200.0, 216.0, 0.72 * alpha),
            align: DashTextAlign.left, monoDigits: true
        )
        canvas.drawText(
            text: zgFormatClockMMSS(s.mediaDurationSec),
            x: x0 + availW, y: progY + mHy(m, 18.0),
            size: mSp(m, 13.5), weight: DashFontWeight.bold,
            color: rgba(188.0, 200.0, 216.0, 0.72 * alpha),
            align: DashTextAlign.right, monoDigits: true
        )
    }
}

private func drawZgRightCombinedTelemetry(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    xRight: Double,
    dialCy: Double,
    colW: Double,
    modeAccent: DashColor,
    livePowerColor: DashColor,
    isSport: Bool,
    hasPower: Bool,
    smoothWatts: Double,
    smoothG: Double,
    hasCurrent: Bool,
    currentAmps: Double,
    alpha: Double
) {
    let s = ctx.s
    // Upper half: Enlarged Battery SOC + Voltage + Range + SOC bar
    if ctx.battery.hasData {
        let pct = ctx.battery.percent ?? 0
        canvas.drawText(
            text: "BATTERY",
            x: xRight, y: dialCy - mHy(m, 114.0),
            size: mSp(m, 13.5), weight: DashFontWeight.bold,
            color: withAlpha(zgPalette.textMuted, alpha),
            align: DashTextAlign.right, kern: 1.5
        )
        canvas.drawGradientText(
            text: ctx.battery.percentText,
            x: xRight, y: dialCy - mHy(m, 68.0),
            size: mSp(m, 48.0),
            colors: [
                rgba(255.0, 255.0, 255.0, alpha),
                rgba(230.0, 237.0, 247.0, alpha),
                rgba(154.0, 167.0, 184.0, alpha)
            ],
            glowColor: rgba(0.0, 0.0, 0.0, 0.0),
            skew: isSport ? 0.10 : 0.0,
            align: DashTextAlign.right,
            kern: 0.0,
            horizontal: false
        )
        let voltRng: String
        if let vt = ctx.battery.voltageText, let rng = s.vehicleRangeKm {
            voltRng = "\(vt) · \(fmt0(rng))KM"
        } else if let vt = ctx.battery.voltageText {
            voltRng = vt
        } else if let rng = s.vehicleRangeKm {
            voltRng = "RNG \(fmt0(rng)) KM"
        } else {
            voltRng = ""
        }
        if strLen(voltRng) > 0 {
            canvas.drawText(
                text: voltRng,
                x: xRight, y: dialCy - mHy(m, 22.0),
                size: mSp(m, 15.5), weight: DashFontWeight.bold,
                color: withAlpha(zgPalette.textSecondary, alpha),
                align: DashTextAlign.right, monoDigits: true
            )
        }
        let barW = dMin(colW, mWx(m, 156.0))
        let barY = dialCy - mHy(m, 1.0)
        canvas.fillRect(
            rect: DashRect(x: xRight - barW, y: barY, width: barW, height: mLine(m, 2.6)),
            color: rgba(255.0, 255.0, 255.0, 0.14 * alpha)
        )
        let fillW = barW * dClamp(toDouble(pct) / 100.0, 0.0, 1.0)
        canvas.fillRect(
            rect: DashRect(x: xRight - fillW, y: barY, width: fillW, height: mLine(m, 2.6)),
            color: withAlpha(pct <= 20 ? zgPalette.accentDanger : modeAccent, alpha)
        )
    } else {
        canvas.drawText(
            text: "TRIP",
            x: xRight, y: dialCy - mHy(m, 92.0),
            size: mSp(m, 13.5), weight: DashFontWeight.bold,
            color: withAlpha(zgPalette.textMuted, alpha),
            align: DashTextAlign.right, kern: 1.5
        )
        canvas.drawText(
            text: "\(fmt1(s.displayedTripDistanceKm)) KM",
            x: xRight, y: dialCy - mHy(m, 52.0),
            size: mSp(m, 30.0), weight: DashFontWeight.heavy,
            color: withAlpha(zgPalette.textPrimary, alpha),
            align: DashTextAlign.right, monoDigits: true
        )
    }

    // Lower half: Enlarged OUTPUT Power + Current
    let headerText = !hasPower ? "LONG-G" : (smoothWatts < -40.0 ? "REGEN" : "OUTPUT")
    canvas.drawText(
        text: headerText,
        x: xRight, y: dialCy + mHy(m, 32.0),
        size: mSp(m, 13.5), weight: DashFontWeight.bold,
        color: withAlpha(zgPalette.textMuted, alpha),
        align: DashTextAlign.right, kern: 1.5
    )
    let mainText = hasPower ? "\(roundInt(smoothWatts)) W" : "\(fmtSigned2(smoothG)) G"
    canvas.drawGradientText(
        text: mainText,
        x: xRight, y: dialCy + mHy(m, 74.0),
        size: mSp(m, 40.0),
        colors: [
            rgba(255.0, 255.0, 255.0, alpha),
            withAlpha(livePowerColor, alpha),
            withAlpha(mixColor(livePowerColor, rgba(180.0, 180.0, 180.0), 0.18), alpha)
        ],
        glowColor: rgba(0.0, 0.0, 0.0, 0.0),
        skew: isSport ? 0.12 : 0.0,
        align: DashTextAlign.right,
        kern: 0.0,
        horizontal: false
    )
    if hasCurrent {
        canvas.drawText(
            text: "\(fmt1(currentAmps)) A",
            x: xRight, y: dialCy + mHy(m, 118.0),
            size: mSp(m, 24.0), weight: DashFontWeight.bold,
            color: withAlpha(modeAccent, alpha),
            align: DashTextAlign.right, monoDigits: true
        )
    }
}

// MARK: - Shared Exact Centered Speed Block + Regen Scale Helper

private func drawZgCenteredSpeedBlock(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    s: TelemetrySnapshot,
    cx: Double,
    cy: Double,
    r: Double,
    innerR: Double,
    hasPower: Bool,
    skew: Double,
    kmhColor: DashColor,
    alpha: Double
) {
    // Symmetric vertical anchors: POWER · kW at cy - 0.70*innerR, KM/H at cy + 0.70*innerR -> exact midpoint = cy!
    let labelOff = innerR * 0.70
    let powerY = cy - labelOff
    let kmhY = cy + labelOff
    let speedText = dashboardSpeedText(s)
    let digitCount = strLen(speedText)
    let speedPt = dClamp(digitCount >= 3 ? r * 0.54 : r * 0.72, mSp(m, 70.0), mSp(m, 152.0))

    canvas.drawText(
        text: hasPower ? "POWER · kW" : "ACCEL · G",
        x: cx, y: powerY,
        size: dClamp(r * 0.072, 12.5, 16.0),
        weight: DashFontWeight.bold,
        color: rgba(154.0, 168.0, 188.0, alpha),
        align: DashTextAlign.center, kern: 1.5
    )

    canvas.drawGradientText(
        text: speedText,
        x: cx, y: cy,
        size: speedPt,
        colors: [
            rgba(255.0, 255.0, 255.0, alpha),
            rgba(238.0, 243.0, 250.0, alpha),
            rgba(166.0, 179.0, 198.0, alpha)
        ],
        glowColor: rgba(0.0, 0.0, 0.0, 0.0),
        skew: skew,
        align: DashTextAlign.center,
        kern: 0.0,
        horizontal: false
    )

    canvas.drawText(
        text: "KM/H",
        x: cx, y: kmhY,
        size: dClamp(r * 0.090, 14.0, 20.0),
        weight: DashFontWeight.bold,
        color: withAlpha(kmhColor, alpha),
        align: DashTextAlign.center, kern: 2.0
    )
}

private func drawZgRegenScaleAndArc(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    cx: Double,
    cy: Double,
    r: Double,
    trackR: Double,
    trackW: Double,
    needleDeg: Double,
    alpha: Double
) {
    // Outer Emerald Green regen rim (135..180 deg)
    canvas.drawArc(
        cx: cx, cy: cy, radius: trackR + trackW * 0.46,
        startDeg: zgRegenMinDeg, endDeg: zgZeroDeg,
        color: rgba(28.0, 232.0, 158.0, 0.85 * alpha),
        lineWidth: mLine(m, 2.4), cap: DashLineCap.butt
    )

    // Live regen sweep arc when regenerating (< 179.2 deg)
    if needleDeg < zgZeroDeg - 0.8 {
        let span = zgZeroDeg - needleDeg
        let steps = iClamp(roundInt(span / 4.5), 3, 14)
        let stepDeg = span / toDouble(steps)
        for i in 0..<steps {
            let a1 = zgZeroDeg - toDouble(i) * stepDeg
            let a0 = a1 - stepDeg - 0.4
            let tail = 0.48 + 0.52 * (toDouble(i + 1) / toDouble(steps))
            canvas.drawArc(
                cx: cx, cy: cy, radius: trackR - trackW * 0.04,
                startDeg: a0, endDeg: a1,
                color: rgba(28.0, 232.0, 158.0, 0.44 * tail * alpha),
                lineWidth: trackW * 0.92, cap: DashLineCap.butt
            )
            canvas.drawArc(
                cx: cx, cy: cy, radius: trackR + trackW * 0.30,
                startDeg: a0, endDeg: a1,
                color: rgba(86.0, 252.0, 196.0, 0.96 * tail * alpha),
                lineWidth: mLine(m, 3.2), cap: DashLineCap.butt
            )
        }
    }

    // Regen ticks (-0.5, -1.0, -1.5 kW) + "-1.5" label
    let outerTickR = trackR + trackW * 0.48
    let minorInnerR = trackR - trackW * 0.18
    let majorInnerR = trackR - trackW * 0.56
    let labelR = r * 0.695
    let labelPt = dClamp(r * 0.088, 11.0, 18.0)

    for ri in 0..<3 {
        let stepIdx = ri + 1
        let rd = zgWattsToDeg(-toDouble(stepIdx) * 500.0)
        let isEnd = stepIdx == 3
        canvas.drawLine(
            x1: zgAngleX(cx, isEnd ? majorInnerR : minorInnerR, rd),
            y1: zgAngleY(cy, isEnd ? majorInnerR : minorInnerR, rd),
            x2: zgAngleX(cx, outerTickR, rd),
            y2: zgAngleY(cy, outerTickR, rd),
            color: rgba(46.0, 238.0, 168.0, (isEnd ? 0.96 : 0.68) * alpha),
            width: mLine(m, isEnd ? 2.4 : 1.4), cap: DashLineCap.butt
        )
    }
    canvas.drawText(
        text: "-1.5",
        x: zgAngleX(cx, labelR * 1.03, zgRegenMinDeg + 4.5),
        y: zgAngleY(cy, labelR * 1.03, zgRegenMinDeg + 4.5) + labelPt * 0.08,
        size: labelPt * 0.84, weight: DashFontWeight.bold,
        color: rgba(48.0, 238.0, 168.0, alpha),
        align: DashTextAlign.center, monoDigits: true
    )
}

// MARK: - Circular LFA Dial: ECO & STREET

private func drawZgEcoStreetCircularDial(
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
    let isCoolMode = mode == 1 || mode == 2
    let innerR = r * 0.565

    // Pure obsidian dial well
    canvas.fillCircle(cx: cx, cy: cy, radius: r * 0.98, color: rgba(9.0, 11.0, 15.0, 0.98 * alpha))

    // Outer LFA sliding track ears
    let earCol = isCoolMode ? rgba(61.0, 82.0, 84.0, alpha) : rgba(107.0, 90.0, 60.0, alpha)
    canvas.drawArc(cx: cx, cy: cy, radius: r * 1.06, startDeg: 158.0, endDeg: 202.0, color: earCol, lineWidth: mLine(m, 2.6), cap: DashLineCap.round)
    canvas.drawArc(cx: cx, cy: cy, radius: r * 1.06, startDeg: 338.0, endDeg: 382.0, color: earCol, lineWidth: mLine(m, 2.6), cap: DashLineCap.round)

    // Machined brushed-titanium closed 360 bezel
    let bezelW = dMax(4.5, r * 0.044)
    let bezelBody = isCoolMode ? rgba(76.0, 88.0, 100.0, alpha) : rgba(122.0, 116.0, 104.0, alpha)
    let bezelSpec = isCoolMode ? rgba(184.0, 204.0, 214.0, alpha) : rgba(230.0, 220.0, 200.0, alpha)
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: bezelBody, lineWidth: bezelW, cap: DashLineCap.butt)
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 200.0, endDeg: 286.0, color: bezelSpec, lineWidth: bezelW * 0.62, cap: DashLineCap.round)
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 28.0, endDeg: 104.0, color: withAlpha(bezelSpec, 0.68 * alpha), lineWidth: bezelW * 0.56, cap: DashLineCap.round)
    canvas.drawArc(cx: cx, cy: cy, radius: r - bezelW * 0.62, startDeg: 0.0, endDeg: 360.0, color: withAlpha(modeAccent, alpha), lineWidth: mLine(m, 1.6), cap: DashLineCap.butt)

    // Recessed scale track
    let trackR = r * 0.855
    let trackW = dMax(8.0, r * 0.082)
    canvas.drawArc(cx: cx, cy: cy, radius: trackR, startDeg: zgRegenMinDeg, endDeg: zgMaxOutDeg, color: rgba(23.0, 28.0, 36.0, alpha), lineWidth: trackW, cap: DashLineCap.butt)

    // Redline outer rim
    let redStartDeg = hasPower ? zgWattsToDeg(4800.0) : 326.25
    canvas.drawArc(cx: cx, cy: cy, radius: trackR + trackW * 0.46, startDeg: redStartDeg, endDeg: zgMaxOutDeg, color: rgba(255.0, 38.0, 62.0, 0.92 * alpha), lineWidth: mLine(m, 2.6), cap: DashLineCap.butt)

    // Full Regen Scale (-1.5 .. 0 kW) & Live Regen Arc
    if hasPower {
        drawZgRegenScaleAndArc(canvas: canvas, m: m, cx: cx, cy: cy, r: r, trackR: trackR, trackW: trackW, needleDeg: needleDeg, alpha: alpha)
    }

    // 5-Tier Progressive Positive Power Sweep Arc
    if needleDeg > zgZeroDeg + 0.8 {
        let span = needleDeg - zgZeroDeg
        let steps = iClamp(roundInt(span / 4.5), 4, 52)
        let stepDeg = span / toDouble(steps)
        for i in 0..<steps {
            let a0 = zgZeroDeg + toDouble(i) * stepDeg
            let a1 = a0 + stepDeg + 0.35
            let midDeg = (a0 + a1) * 0.5
            let segCol = hasPower ? zgModePowerColor(zgDegToKW(midDeg) * 1000.0, mode) : modeAccent
            canvas.drawArc(cx: cx, cy: cy, radius: trackR - trackW * 0.04, startDeg: a0, endDeg: a1, color: withAlpha(segCol, 0.38 * alpha), lineWidth: trackW * 0.92, cap: DashLineCap.butt)
            canvas.drawArc(cx: cx, cy: cy, radius: trackR + trackW * 0.32, startDeg: a0, endDeg: a1, color: withAlpha(segCol, 0.96 * alpha), lineWidth: mLine(m, 3.2), cap: DashLineCap.butt)
        }
    }

    // Precision Positive Ticks & Major Numerals 0..6
    let outerTickR = trackR + trackW * 0.48
    let minorInnerR = trackR - trackW * 0.18
    let majorInnerR = trackR - trackW * 0.56
    let labelR = r * 0.695
    let labelPt = dClamp(r * 0.088, 11.0, 18.0)

    if hasPower {
        for step in 0..<37 {
            let kwVal = toDouble(step) * 0.2
            let deg = zgWattsToDeg(kwVal * 1000.0)
            let isMajor = step % 5 == 0
            let isLong = isMajor || step == 36
            let tickCol = kwVal >= 4.8
                ? rgba(255.0, 42.0, 68.0, (isLong ? 0.96 : 0.55) * alpha)
                : rgba(220.0, 228.0, 240.0, (isLong ? 0.92 : 0.28) * alpha)
            canvas.drawLine(
                x1: zgAngleX(cx, isLong ? majorInnerR : minorInnerR, deg),
                y1: zgAngleY(cy, isLong ? majorInnerR : minorInnerR, deg),
                x2: zgAngleX(cx, outerTickR, deg),
                y2: zgAngleY(cy, outerTickR, deg),
                color: tickCol, width: mLine(m, isLong ? 2.2 : 1.1), cap: DashLineCap.butt
            )
            if isMajor {
                let n = step / 5
                canvas.drawText(
                    text: "\(n)",
                    x: zgAngleX(cx, labelR, deg), y: zgAngleY(cy, labelR, deg),
                    size: labelPt, weight: DashFontWeight.bold,
                    color: n >= 5 ? rgba(255.0, 51.0, 75.0, alpha) : rgba(230.0, 238.0, 248.0, alpha),
                    align: DashTextAlign.center, monoDigits: true
                )
            }
        }
    }

    // Peak marker & short outer-edge blade needle
    if hasPower && peakPowerW > 220.0 {
        let pDeg = zgWattsToDeg(peakPowerW)
        drawZgPeakMarker(canvas: canvas, cx: cx, cy: cy, outerR: outerTickR + mPx(m, 2.0), deg: pDeg, size: dMax(5.5, r * 0.032), color: zgModePowerColor(peakPowerW, mode))
    }
    canvas.drawLine(
        x1: zgAngleX(cx, trackR - trackW * 0.85, needleDeg), y1: zgAngleY(cy, trackR - trackW * 0.85, needleDeg),
        x2: zgAngleX(cx, trackR + trackW * 0.78, needleDeg), y2: zgAngleY(cy, trackR + trackW * 0.78, needleDeg),
        color: withAlpha(livePowerColor, 0.92 * alpha), width: mLine(m, 5.2), cap: DashLineCap.round
    )
    canvas.drawLine(
        x1: zgAngleX(cx, trackR - trackW * 0.80, needleDeg), y1: zgAngleY(cy, trackR - trackW * 0.80, needleDeg),
        x2: zgAngleX(cx, trackR + trackW * 0.78, needleDeg), y2: zgAngleY(cy, trackR + trackW * 0.78, needleDeg),
        color: rgba(255.0, 255.0, 255.0, alpha), width: mLine(m, 2.4), cap: DashLineCap.round
    )

    // Inner precision hairline ring
    canvas.drawArc(cx: cx, cy: cy, radius: innerR, startDeg: 0.0, endDeg: 360.0, color: withAlpha(modeAccent, 0.58 * alpha), lineWidth: mLine(m, 1.6), cap: DashLineCap.butt)

    // Exact centered speed readout between POWER · kW and KM/H
    drawZgCenteredSpeedBlock(
        canvas: canvas, m: m, s: s, cx: cx, cy: cy, r: r, innerR: innerR,
        hasPower: hasPower, skew: isCoolMode ? 0.0 : 0.10, kmhColor: modeAccent, alpha: alpha
    )

    // 6 O'Clock ALL-CAPS Frameless Mode Label (1 = quiet walk ASSIST; 2 = ECO; 3 = STREET)
    let modeText: String
    if mode == 1 {
        modeText = "ASSIST"
    } else if mode == 2 {
        modeText = "ECO"
    } else if mode == 3 {
        modeText = "STREET"
    } else if mode == -1 {
        modeText = "REVERSE"
    } else if mode == -2 {
        modeText = "P · PARK"
    } else {
        modeText = "H · HOLD"
    }
    let modeSize = mode == 1 ? dClamp(r * 0.088, 13.5, 19.0) : dClamp(r * 0.112, 16.5, 24.5)
    canvas.drawText(
        text: modeText,
        x: cx, y: cy + r * 0.80,
        size: modeSize,
        weight: DashFontWeight.heavy,
        color: withAlpha(modeAccent, alpha),
        align: DashTextAlign.center,
        skew: isCoolMode ? 0.0 : 0.12,
        kern: mode == 1 ? 2.2 : 3.6
    )
}

// MARK: - Circular ZEEHO SPORT Dial (4-Piece Split Mecha Armor + 36-Block Multi-Color LEDs + Full Regen + Katana Needle)

private func drawZgSportCircularArmorDial(
    canvas: DashCanvas,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    cx: Double,
    cy: Double,
    r: Double,
    hasPower: Bool,
    smoothWatts: Double,
    smoothG: Double,
    peakPowerW: Double,
    needleDeg: Double,
    livePowerColor: DashColor,
    unfoldT: Double
) {
    if unfoldT <= 0.01 { return }
    let s = ctx.s
    let alpha = dClamp(unfoldT * 1.5, 0.0, 1.0)
    let innerR = r * 0.56
    let rotOffset = (1.0 - unfoldT) * 22.0

    // Pure carbon-obsidian dial well (zero fog)
    canvas.fillCircle(cx: cx, cy: cy, radius: r * 0.98, color: rgba(8.0, 9.0, 12.0, 0.98 * alpha))
    canvas.drawArc(cx: cx, cy: cy, radius: r * 0.76, startDeg: 0.0, endDeg: 360.0, color: rgba(255.0, 255.0, 255.0, 0.045 * alpha), lineWidth: 1.0, cap: DashLineCap.butt)
    canvas.drawArc(cx: cx, cy: cy, radius: r * 0.64, startDeg: 0.0, endDeg: 360.0, color: rgba(255.0, 255.0, 255.0, 0.045 * alpha), lineWidth: 1.0, cap: DashLineCap.butt)

    // 1. 4-Piece Split Mecha-Armor Outer Titanium Ring
    let bezelW = dMax(5.0, r * 0.048)
    let segStarts: [Double] = [136.0, 208.0, 274.0, 342.0]
    let segEnds: [Double]   = [198.0, 266.0, 332.0, 404.0]
    for i in 0..<4 {
        let s0 = segStarts[i] + rotOffset
        let s1 = segEnds[i] + rotOffset
        canvas.drawArc(cx: cx, cy: cy, radius: r + 1.0, startDeg: s0, endDeg: s1, color: rgba(139.0, 149.0, 166.0, alpha), lineWidth: bezelW, cap: DashLineCap.butt)
        canvas.drawArc(cx: cx, cy: cy, radius: r + bezelW * 0.45, startDeg: s0 + 2.0, endDeg: s1 - 2.0, color: rgba(238.0, 243.0, 250.0, alpha), lineWidth: mLine(m, 2.0), cap: DashLineCap.butt)
    }

    // Exposed Anodized F-Sport Crimson Inner Retaining Ring
    canvas.drawArc(cx: cx, cy: cy, radius: r - bezelW * 0.65, startDeg: 134.0, endDeg: 406.0, color: rgba(255.0, 30.0, 60.0, alpha), lineWidth: mLine(m, 2.8), cap: DashLineCap.butt)

    // 2. Full Regen Scale (-1.5 .. 0 kW) + Live Regen Arc (Restored for Sport!)
    let trackR = r * 0.855
    let trackW = dMax(8.5, r * 0.084)
    canvas.drawArc(cx: cx, cy: cy, radius: trackR, startDeg: zgRegenMinDeg, endDeg: zgZeroDeg, color: rgba(24.0, 34.0, 38.0, alpha), lineWidth: trackW * 0.75, cap: DashLineCap.butt)
    if hasPower {
        drawZgRegenScaleAndArc(canvas: canvas, m: m, cx: cx, cy: cy, r: r, trackR: trackR, trackW: trackW, needleDeg: needleDeg, alpha: alpha)
    }

    // 3. 36-Block Multi-Tier Progressive LED Power Ring (0 .. 7.2 kW)
    let totalBlocks = 36
    let liveLit = hasPower ? iClamp(roundInt(dClamp(smoothWatts / 7200.0, 0.0, 1.0) * toDouble(totalBlocks)), 0, totalBlocks) : 0
    let activeBlocks = unfoldT < 0.96 ? iClamp(roundInt(unfoldT * toDouble(totalBlocks)), 0, totalBlocks) : liveLit

    for i in 0..<totalBlocks {
        let a0 = zgZeroDeg + (toDouble(i) / toDouble(totalBlocks)) * 225.0
        let a1 = zgZeroDeg + ((toDouble(i) + 0.72) / toDouble(totalBlocks)) * 225.0
        let blockKw = ((toDouble(i) + 0.5) / toDouble(totalBlocks)) * 7.2
        let blockCol = zgModePowerColor(blockKw * 1000.0, 4)
        let isLit = i < activeBlocks
        let drawCol = isLit
            ? withAlpha(blockCol, 0.98 * alpha)
            : (blockKw >= 4.4 ? rgba(255.0, 30.0, 60.0, 0.22 * alpha) : rgba(26.0, 31.0, 41.0, alpha))
        canvas.drawArc(cx: cx, cy: cy, radius: trackR, startDeg: a0, endDeg: a1, color: drawCol, lineWidth: isLit ? trackW * 0.96 : trackW * 0.80, cap: DashLineCap.butt)
    }

    // Scale Numbers 0..6
    let labelR = r * 0.695
    let labelPt = dClamp(r * 0.088, 11.0, 18.0)
    if hasPower {
        for n in 0..<7 {
            let deg = zgWattsToDeg(toDouble(n) * 1000.0)
            canvas.drawText(
                text: "\(n)",
                x: zgAngleX(cx, labelR, deg), y: zgAngleY(cy, labelR, deg),
                size: labelPt, weight: DashFontWeight.heavy,
                color: n >= 4 ? rgba(255.0, 30.0, 60.0, alpha) : rgba(230.0, 238.0, 248.0, alpha),
                align: DashTextAlign.center, monoDigits: true
            )
        }
    }

    // Peak marker & Long Skeleton Redline Katana Needle
    let outerTickR = trackR + trackW * 0.48
    if hasPower && peakPowerW > 220.0 {
        let pDeg = zgWattsToDeg(peakPowerW)
        drawZgPeakMarker(canvas: canvas, cx: cx, cy: cy, outerR: outerTickR + mPx(m, 2.0), deg: pDeg, size: dMax(6.0, r * 0.034), color: zgModePowerColor(peakPowerW, 4))
    }
    let activeDeg = unfoldT < 0.96 ? dLerp(zgRegenMinDeg, needleDeg, unfoldT) : needleDeg
    canvas.drawLine(
        x1: zgAngleX(cx, innerR + mPx(m, 4.0), activeDeg), y1: zgAngleY(cy, innerR + mPx(m, 4.0), activeDeg),
        x2: zgAngleX(cx, trackR + trackW * 0.88, activeDeg), y2: zgAngleY(cy, trackR + trackW * 0.88, activeDeg),
        color: withAlpha(livePowerColor, 0.96 * alpha), width: mLine(m, 5.4), cap: DashLineCap.butt
    )
    canvas.drawLine(
        x1: zgAngleX(cx, innerR + mPx(m, 10.0), activeDeg), y1: zgAngleY(cy, innerR + mPx(m, 10.0), activeDeg),
        x2: zgAngleX(cx, trackR + trackW * 0.92, activeDeg), y2: zgAngleY(cy, trackR + trackW * 0.92, activeDeg),
        color: rgba(255.0, 255.0, 255.0, alpha), width: mLine(m, 2.0), cap: DashLineCap.butt
    )

    // Twin Concentric Crimson-Titanium Inner Ring
    canvas.drawArc(cx: cx, cy: cy, radius: innerR, startDeg: 0.0, endDeg: 360.0, color: rgba(255.0, 30.0, 60.0, alpha), lineWidth: mLine(m, 2.4), cap: DashLineCap.butt)
    canvas.drawArc(cx: cx, cy: cy, radius: innerR - mPx(m, 5.0), startDeg: 200.0, endDeg: 340.0, color: rgba(255.0, 255.0, 255.0, 0.24 * alpha), lineWidth: mLine(m, 1.0), cap: DashLineCap.butt)

    // Exact centered italic speed readout between POWER · kW and KM/H
    drawZgCenteredSpeedBlock(
        canvas: canvas, m: m, s: s, cx: cx, cy: cy, r: r, innerR: innerR,
        hasPower: hasPower, skew: 0.16, kmhColor: rgba(255.0, 30.0, 60.0), alpha: alpha
    )

    // Frameless ALL-CAPS "ZEEHO SPORT" at 6 O'Clock
    drawZgZeehoSportWordmark(canvas: canvas, m: m, cx: cx, cy: cy + r * 0.80, scale: 0.72, sportReveal: 1.0, alpha: alpha)
}

private func drawZgPeakMarker(
    canvas: DashCanvas,
    cx: Double, cy: Double, outerR: Double, deg: Double, size: Double, color: DashColor
) {
    let tipR = outerR - size * 0.35
    let baseR = outerR + size * 0.85
    let spread = 2.6
    let p = DashPath()
    p.moveTo(zgAngleX(cx, tipR, deg), zgAngleY(cy, tipR, deg))
    p.lineTo(zgAngleX(cx, baseR, deg - spread), zgAngleY(cy, baseR, deg - spread))
    p.lineTo(zgAngleX(cx, baseR, deg + spread), zgAngleY(cy, baseR, deg + spread))
    p.close()
    canvas.fillPath(path: p, color: lightenColor(color, 0.22))
}

// MARK: - Dedicated Custom Non-Pillar Nitro Entry (100% Overrides Ninebot Left/Right Light Pillars!)

public func drawLfaZeehoSportNitro(
    canvas: DashCanvas,
    ctx: NitroEffectContext
) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }

    let sp = ctx.screen
    let m = ctx.metrics
    let s = ctx.s
    let col = zgNitroColor(ctx.scheme, ctx.fx.effectTime)
    let hi = lightenColor(col, 0.65)

    let navEase = smoothstep(ctx.reactiveFX.navMix)
    let musicEase = smoothstep(dClamp(ctx.reactiveFX.mediaMix, 0.0, 1.0)) * (1.0 - navEase)
    let workW = sp.width - sp.leftInset - sp.rightInset
    let workH = sp.height - sp.topInset - sp.bottomInset
    let hasTPMS = s.tirePressure.hasSamples
    let tpmsReserveH = hasTPMS ? mHy(m, 26.0) : 0.0
    let baseR = dMin((workH - tpmsReserveH) * 0.455, workW * 0.228)
    let dialR = dLerp(baseR, baseR * 0.90, navEase)
    let baseCx = dLerp(sp.leftInset + workW * 0.5, sp.leftInset + workW * 0.5 + mWx(m, 48.0), musicEase)
    let dialCx = dLerp(baseCx, sp.leftInset + workW * 0.605, navEase)
    let dialCy = sp.topInset + (workH - tpmsReserveH) * 0.50 + mHy(m, 4.0)

    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()

    // 1. Energized Bezel Rim Overdrive + Dual Bold Counter-Rotating Supersonic Mach Rings (Zero Side Pillars!)
    let pulse = 0.72 + 0.28 * dSin(ctx.fx.effectTime * 10.0)
    canvas.drawArc(
        cx: dialCx, cy: dialCy, radius: dialR * 1.03,
        startDeg: 0.0, endDeg: 360.0,
        color: withAlpha(col, 0.78 * pulse * mix),
        lineWidth: mLine(m, 3.6), cap: DashLineCap.butt
    )
    let rot1 = dRem(ctx.fx.effectTime * 230.0, 360.0)
    let rot2 = 360.0 - dRem(ctx.fx.effectTime * 170.0, 360.0)
    for i in 0..<4 {
        let a = rot1 + toDouble(i) * 90.0
        canvas.drawArc(
            cx: dialCx, cy: dialCy, radius: dialR * 1.10,
            startDeg: a, endDeg: a + 46.0,
            color: withAlpha(col, 0.96 * mix),
            lineWidth: mLine(m, 4.8), cap: DashLineCap.butt
        )
        canvas.drawArc(
            cx: dialCx, cy: dialCy, radius: dialR * 1.10,
            startDeg: a + 8.0, endDeg: a + 38.0,
            color: rgba(255.0, 255.0, 255.0, 0.90 * mix),
            lineWidth: mLine(m, 1.8), cap: DashLineCap.butt
        )
    }
    for i in 0..<6 {
        let a = rot2 + toDouble(i) * 60.0
        canvas.drawArc(
            cx: dialCx, cy: dialCy, radius: dialR * 1.17,
            startDeg: a, endDeg: a + 24.0,
            color: withAlpha(hi, 0.92 * mix),
            lineWidth: mLine(m, 2.4), cap: DashLineCap.butt
        )
    }

    // 2. Crisp Horizontal Wind-Tunnel Slipstream Blades (Clean, Visible, Never Obscures Speed!)
    let spanW = sp.width + 280.0
    for i in 0..<16 {
        let y = sp.topInset + 28.0 + dRem(toDouble(i) * 29.0, dMax(60.0, workH - 56.0))
        let spd = 880.0 + toDouble(i % 4) * 290.0
        let xHead = dRem(ctx.fx.effectTime * spd + toDouble(i) * 197.0, spanW) - 140.0
        let len = 72.0 + toDouble(i % 3) * 44.0
        let hitsCenter = dAbs(y - dialCy) < dialR * 0.62 && xHead > dialCx - dialR * 0.78 && (xHead - len) < dialCx + dialR * 0.78
        if !hitsCenter {
            let lineCol = i % 3 == 0 ? rgba(255.0, 255.0, 255.0, 0.72 * mix) : withAlpha(col, 0.78 * mix)
            canvas.drawLine(
                x1: xHead - len, y1: y, x2: xHead, y2: y,
                color: lineCol, width: mLine(m, 2.2), cap: DashLineCap.butt
            )
        }
    }

    // 3. Frameless Top Apex "NITRO" Indicator + Bold 6 O'Clock Curved NOS Pressure Arc
    canvas.drawText(
        text: "NITRO",
        x: dialCx, y: dMax(sp.topInset + mHy(m, 14.0), dialCy - dialR * 1.24),
        size: mSp(m, 14.0), weight: DashFontWeight.heavy,
        color: withAlpha(hi, 0.96 * pulse * mix),
        align: DashTextAlign.center, kern: 3.4
    )
    let tankFrac = dClamp(s.nitro.levelPercent / 100.0, 0.0, 1.0)
    let tankR = dialR * 0.945
    canvas.drawArc(
        cx: dialCx, cy: dialCy, radius: tankR,
        startDeg: 56.0, endDeg: 124.0,
        color: rgba(27.0, 34.0, 44.0, 0.90 * mix),
        lineWidth: mLine(m, 6.2), cap: DashLineCap.round
    )
    if tankFrac > 0.01 {
        let halfSpan = 34.0 * tankFrac
        canvas.drawArc(
            cx: dialCx, cy: dialCy, radius: tankR,
            startDeg: 90.0 - halfSpan, endDeg: 90.0 + halfSpan,
            color: withAlpha(hi, 0.98 * mix),
            lineWidth: mLine(m, 6.2), cap: DashLineCap.round
        )
    }

    canvas.restore()
}
