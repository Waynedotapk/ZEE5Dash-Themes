// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// NIGHT ROTOR v1.0 — Aviation Turbine Mechanical Cluster for ZEEHO AE5i (1024x480)
// 80 km/h dial · 46-blade spinning rotor ring · short-band luminous pointer · per-gear brushed metal
// Music layout (cover + lyric stage) · Sport entry cinema · Non-pillar nitro overlay

import Foundation

// @ninebot-theme
// id: night_rotor
// name: NIGHT ROTOR
// shortTag: NIGHT ROTOR
// subtitle: 航空涡轮机械表盘 · 80 表底 · 分档拉丝金属 · 歌词舞台 · 专属氮气
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: mechanical, racing, gear, music
// entry: drawNightRotorTheme
// nitroEntry: drawNightRotorNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let nrRad: Double = 0.017453292519943295
private let nrPi: Double = 3.141592653589793
private let nrTau: Double = 6.283185307179586
private let nrMaxKmh: Double = 80.0
private let nrDegPerKmh: Double = 3.375
private let nrDegToRad45: Double = 0.7853981633974483

private let nrPalette = DashThemePalette(
    isDark: true,
    bgPrimary: rgba(5.0, 6.0, 8.0),
    surfaceFill: rgba(13.0, 16.0, 22.0),
    surfaceStroke: rgba(164.0, 178.0, 198.0, 0.30),
    trackFill: rgba(28.0, 34.0, 46.0),
    textPrimary: rgba(246.0, 249.0, 255.0),
    textSecondary: rgba(192.0, 204.0, 220.0),
    textMuted: rgba(124.0, 138.0, 158.0),
    accentPrimary: rgba(255.0, 32.0, 62.0),
    accentSecondary: rgba(255.0, 182.0, 48.0),
    accentWarn: rgba(255.0, 118.0, 24.0),
    accentDanger: rgba(255.0, 30.0, 60.0),
    accentRegen: rgba(46.0, 232.0, 158.0)
)

// MARK: - Gear Resolution & Palette

private func nrResolveModeFromGear(_ gear: VehicleGearReading) -> Int {
    if !gear.hasData { return 3 }
    if let raw = gear.rawValue {
        if raw == -3 { return -2 } // P / PARK
        if raw == -2 { return 0 }  // H / HILL HOLD
        if raw == -1 { return -1 } // R / REVERSE
        if raw == 0 { return 0 }
        if raw == 1 { return 1 }
        if raw == 2 { return 2 }
        if raw == 3 { return 3 }
        return 4
    }
    let lbl = gear.label
    if lbl == "P" { return -2 }
    if lbl == "R" { return -1 }
    if lbl == "H" || lbl == "N" { return 0 }
    if lbl == "1" { return 1 }
    if lbl == "2" { return 2 }
    if lbl == "3" { return 3 }
    if lbl == "4" || lbl == "S" || lbl == "S+" { return 4 }
    return 0
}

private func nrResolveMode(_ ctx: DashThemeContext) -> Int {
    return nrResolveModeFromGear(ctx.effectiveGear)
}

private func nrAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) } // P / PARK: cool forged slate-blue
    if mode == 0 { return rgba(56.0, 178.0, 255.0) }   // H / HOLD: ice azure
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }   // ECO: glacier jade
    if mode == 3 { return rgba(255.0, 182.0, 48.0) }   // STREET: solar amber
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }    // ZEEHO SPORT: crimson
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }  // R / REVERSE: copper
    return rgba(154.0, 166.0, 182.0)                    // ASSIST: raw titanium
}

private func nrGearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    if mode == -1 { return "REVERSE" }
    return "STREET"
}

private func nrGearRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func nrMetalDark(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func nrMetalLight(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

// Convert a baseline-anchored text position (HTML mock coordinates) to the
// vertically centered y used by DashCanvas.drawText / drawGradientText.
private func nrMid(_ baseline: Double, _ size: Double) -> Double {
    return baseline - size * 0.36
}

private func nrFmtMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let mins = sec / 60
    let rem = sec - mins * 60
    if mins >= 60 {
        let hrs = mins / 60
        let mm = mins - hrs * 60
        return "\(hrs):\(fmtInt2(mm)):\(fmtInt2(rem))"
    }
    return "\(mins):\(fmtInt2(rem))"
}

// MARK: - Main Theme Entry

public func drawNightRotorTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "night_rotor",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect

    let mode = nrResolveMode(ctx)
    let isSport = mode == 4
    let accent = nrAccent(mode)
    let gearName = nrGearName(mode)
    let gearRaw = nrGearRaw(mode)

    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let tireMix = dClamp(ctx.fx.tireMix, 0.0, 1.0)

    let hasPower = ctx.signals.hasPower
    let rawWatts = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let activeWatts = hasPower ? rawWatts : 0.0
    let smoothWatts = hasPower
        ? ctx.fx.powerDialWattsSmooth + (activeWatts - ctx.fx.powerDialWattsSmooth) * 0.4
        : 0.0
    let kw = smoothWatts / 1000.0
    let isRegen = hasPower && kw < -0.03

    // Layout scale (design canvas 1024 x 480 relative to the stage work rect)
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let u = dMin(sx, sy)

    let baseCx = work.minX + 512.0 * sx
    let musicCx = work.minX + 626.0 * sx
    let dialCx = dLerp(baseCx, musicCx, musicMix)
    let dialCy = work.minY + 238.0 * sy
    let is600 = (work.height / dMax(1.0, work.width)) > 0.52
    let dialR = dLerp(is600 ? 248.0 : 215.0, 196.0, musicMix) * u

    // 1. Pitch-black obsidian backdrop + accent ambiance
    canvas.fillRect(
        rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height),
        color: nrPalette.bgPrimary
    )
    canvas.drawRadialGlow(
        cx: dialCx, cy: dialCy, radius: 500.0 * u,
        innerColor: withAlpha(accent, 0.085),
        outerColor: withAlpha(accent, 0.0)
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: 64.0 * sy),
        x1: work.minX, y1: work.minY, x2: work.minX, y2: work.minY + 64.0 * sy,
        colors: [rgba(0.0, 0.0, 0.0, 0.34), rgba(0.0, 0.0, 0.0, 0.0)],
        locations: [0.0, 1.0]
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: work.minX, y: work.maxY - 64.0 * sy, width: work.width, height: 64.0 * sy),
        x1: work.minX, y1: work.maxY - 64.0 * sy, x2: work.minX, y2: work.maxY,
        colors: [rgba(0.0, 0.0, 0.0, 0.0), rgba(0.0, 0.0, 0.0, 0.38)],
        locations: [0.0, 1.0]
    )

    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()

    // 2. Left telemetry wing / media stage / right power wing
    let leftAlpha = 1.0 - musicMix
    if leftAlpha > 0.02 {
        drawNrLeftWing(
            canvas: canvas, work: work, sx: sx, sy: sy, u: u,
            ctx: ctx, s: s,
            accent: accent, gearName: gearName, gearRaw: gearRaw,
            alpha: leftAlpha, dy: -12.0 * sy * musicMix
        )
    }
    if musicMix > 0.02 {
        drawNrMedia(
            canvas: canvas, work: work, sx: sx, sy: sy, u: u,
            ctx: ctx, s: s, accent: accent, alpha: musicMix
        )
    }
    if leftAlpha > 0.02 {
        drawNrRightWing(
            canvas: canvas, work: work, sx: sx, sy: sy, u: u,
            ctx: ctx, s: s, accent: accent,
            hasPower: hasPower, kw: kw, isRegen: isRegen, tireMix: tireMix,
            alpha: leftAlpha
        )
    }
    if musicMix > 0.02 {
        drawNrRightMusicStrip(
            canvas: canvas, work: work, sx: sx, sy: sy, u: u,
            ctx: ctx, s: s, accent: accent,
            hasPower: hasPower, kw: kw, isRegen: isRegen,
            alpha: musicMix
        )
    }

    // 3. Central turbine dial
    drawNrDial(
        canvas: canvas, ctx: ctx, s: s,
        cx: dialCx, cy: dialCy, radius: dialR,
        mode: mode, accent: accent, gearName: gearName, isSport: isSport
    )

    // 4. SPORT entry cinema (0.00s .. 1.15s after a gear change)
    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.15 {
        drawNrSportCinema(
            canvas: canvas, work: work, sx: sx, sy: sy, u: u,
            elapsed: ctx.fx.gearShiftElapsedSec
        )
    }

    canvas.restore()
}

// MARK: - Left Telemetry Wing (mode / clock / battery / range / trip)

private func drawNrLeftWing(
    canvas: DashCanvas,
    work: DashRect,
    sx: Double,
    sy: Double,
    u: Double,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    gearName: String,
    gearRaw: Int,
    alpha: Double,
    dy: Double
) {
    let xL = work.minX + 32.0 * sx
    let xR = work.minX + 248.0 * sx
    let wd = xR - xL
    let y0 = work.minY + dy
    let white = rgba(255.0, 255.0, 255.0)

    // MODE label
    canvas.drawText(
        text: "MODE", x: xL, y: y0 + nrMid(50.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95 * alpha),
        align: DashTextAlign.left, kern: 2.4 * u
    )

    // Gear name
    let nameLen = strLen(gearName)
    let gSize = (nameLen > 8 ? 21.0 : 24.0) * u
    canvas.drawText(
        text: gearName, x: xL, y: y0 + nrMid(86.0 * sy, gSize),
        size: gSize, weight: DashFontWeight.heavy,
        color: withAlpha(mixColor(accent, white, 0.10), alpha),
        align: DashTextAlign.left, kern: 1.6 * u
    )

    // 4-gear pips
    for i in 0..<4 {
        let on = gearRaw >= 1 && i < gearRaw
        let px = xL + toDouble(i) * 46.0 * sx
        let py = y0 + 98.0 * sy
        let pw = 40.0 * sx
        let ph = 3.5 * sy
        if on {
            canvas.drawPill(
                rect: DashRect(x: px - 1.0 * sy, y: py - 1.5 * sy, width: pw + 2.0 * sy, height: ph + 3.0 * sy),
                fill: withAlpha(accent, 0.22 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.6 * sy
            )
            canvas.drawPill(
                rect: DashRect(x: px, y: py, width: pw, height: ph),
                fill: withAlpha(accent, 0.95 * alpha),
                stroke: withAlpha(lightenColor(accent, 0.30), 0.55 * alpha), radius: 1.6 * sy
            )
        } else {
            canvas.drawPill(
                rect: DashRect(x: px, y: py, width: pw, height: ph),
                fill: rgba(38.0, 46.0, 60.0, 0.90 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 1.6 * sy
            )
        }
    }

    canvas.fillRect(
        rect: DashRect(x: xL, y: y0 + 122.0 * sy, width: wd, height: 1.0 * u),
        color: rgba(140.0, 160.0, 190.0, 0.14 * alpha)
    )

    // Live clock + telemetry source tag
    canvas.drawText(
        text: snapshotClockText(s), x: xL, y: y0 + nrMid(176.0 * sy, 44.0 * u),
        size: 44.0 * u, weight: DashFontWeight.heavy,
        color: rgba(244.0, 248.0, 255.0, alpha),
        align: DashTextAlign.left, monoDigits: true, kern: 1.0 * u
    )
    let src = sourceIndicator(s: s, darkStyle: true)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(
        text: src.label, x: xR, y: y0 + nrMid(174.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: withAlpha(src.color, 0.85 * alpha),
        align: DashTextAlign.right, kern: 0.8 * u
    )
    canvas.setFontDesign(design: DashFontDesign.mecha)

    canvas.fillRect(
        rect: DashRect(x: xL, y: y0 + 198.0 * sy, width: wd, height: 1.0 * u),
        color: rgba(140.0, 160.0, 190.0, 0.14 * alpha)
    )

    // Battery block
    canvas.drawText(
        text: "BATTERY", x: xL, y: y0 + nrMid(222.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95 * alpha),
        align: DashTextAlign.left, kern: 2.4 * u
    )
    if ctx.battery.hasData {
        let pct = ctx.battery.percent ?? 0
        let low = pct <= 20
        let pctCol = low ? rgba(255.0, 56.0, 76.0) : rgba(244.0, 248.0, 255.0)
        let pctTail = low ? rgba(255.0, 120.0, 132.0) : rgba(170.0, 186.0, 208.0)
        canvas.drawGradientText(
            text: ctx.battery.percentText,
            x: xL, y: y0 + nrMid(262.0 * sy, 40.0 * u), size: 40.0 * u,
            colors: [withAlpha(pctCol, alpha), withAlpha(mixColor(pctCol, pctTail, 0.55), alpha)],
            glowColor: withAlpha(accent, 0.0),
            skew: 0.0, align: DashTextAlign.left, kern: 0.5 * u, horizontal: false
        )
        if let vt = ctx.battery.voltageText {
            canvas.drawText(
                text: vt, x: xR, y: y0 + nrMid(260.0 * sy, 14.0 * u),
                size: 14.0 * u, weight: DashFontWeight.semibold,
                color: rgba(206.0, 220.0, 238.0, 0.85 * alpha),
                align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u
            )
        }
        let gap = 3.0 * sx
        let segW = (wd - gap * 9.0) / 10.0
        let barY = y0 + 274.0 * sy
        let barH = 9.0 * sy
        let fillPct = dClamp(toDouble(pct) / 10.0, 0.0, 10.0)
        let barCol = low ? rgba(255.0, 56.0, 76.0) : accent
        for i in 0..<10 {
            let bx = xL + toDouble(i) * (segW + gap)
            canvas.drawPill(
                rect: DashRect(x: bx, y: barY, width: segW, height: barH),
                fill: rgba(28.0, 35.0, 48.0, 0.95 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 1.6 * sy
            )
            let f = dClamp(fillPct - toDouble(i), 0.0, 1.0)
            if f > 0.02 {
                let fw = dMax(segW * 0.18, segW * f)
                canvas.drawPill(
                    rect: DashRect(x: bx - 1.0 * sy, y: barY - 1.5 * sy, width: fw + 2.0 * sy, height: barH + 3.0 * sy),
                    fill: withAlpha(barCol, 0.20 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.6 * sy
                )
                canvas.drawPill(
                    rect: DashRect(x: bx, y: barY, width: fw, height: barH),
                    fill: withAlpha(barCol, 0.92 * alpha),
                    stroke: withAlpha(lightenColor(barCol, 0.25), 0.55 * alpha), radius: 1.6 * sy
                )
            }
        }
    } else {
        canvas.drawText(
            text: "--", x: xL, y: y0 + nrMid(262.0 * sy, 40.0 * u),
            size: 40.0 * u, weight: DashFontWeight.heavy,
            color: rgba(124.0, 138.0, 158.0, 0.9 * alpha), align: DashTextAlign.left
        )
    }

    // Range block
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(
        text: "续航 RANGE", x: xL, y: y0 + nrMid(310.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95 * alpha),
        align: DashTextAlign.left, kern: 0.8 * u
    )
    canvas.setFontDesign(design: DashFontDesign.mecha)
    if let rangeKm = s.vehicleRangeKm {
        canvas.drawText(
            text: "\(fmt0(rangeKm)) km", x: xL, y: y0 + nrMid(336.0 * sy, 21.0 * u),
            size: 21.0 * u, weight: DashFontWeight.heavy,
            color: rgba(244.0, 248.0, 255.0, alpha),
            align: DashTextAlign.left, monoDigits: true
        )
    } else {
        canvas.drawText(
            text: "-- km", x: xL, y: y0 + nrMid(336.0 * sy, 21.0 * u),
            size: 21.0 * u, weight: DashFontWeight.heavy,
            color: rgba(124.0, 138.0, 158.0, 0.9 * alpha), align: DashTextAlign.left
        )
    }
    canvas.drawText(
        text: "EST.", x: xR, y: y0 + nrMid(336.0 * sy, 9.0 * u),
        size: 9.0 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.70 * alpha),
        align: DashTextAlign.right, kern: 1.6 * u
    )

    canvas.fillRect(
        rect: DashRect(x: xL, y: y0 + 356.0 * sy, width: wd, height: 1.0 * u),
        color: rgba(140.0, 160.0, 190.0, 0.14 * alpha)
    )

    // Trip block
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(
        text: "行程 TRIP", x: xL, y: y0 + nrMid(378.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95 * alpha),
        align: DashTextAlign.left, kern: 0.8 * u
    )
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(
        text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xL, y: y0 + nrMid(402.0 * sy, 19.0 * u),
        size: 19.0 * u, weight: DashFontWeight.heavy,
        color: rgba(244.0, 248.0, 255.0, alpha),
        align: DashTextAlign.left, monoDigits: true
    )
    let durText = nrFmtMMSS(s.displayedTripDurationSec)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(
        text: "\(durText) · 均速 \(roundInt(s.avgSpeedKmh)) km/h", x: xL, y: y0 + nrMid(424.0 * sy, 10.5 * u),
        size: 10.5 * u, weight: DashFontWeight.medium,
        color: rgba(136.0, 150.0, 170.0, 0.90 * alpha), align: DashTextAlign.left
    )
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

// MARK: - Media Stage (cover + meta + big lyric)

private func drawNrMedia(
    canvas: DashCanvas,
    work: DashRect,
    sx: Double,
    sy: Double,
    u: Double,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    alpha: Double
) {
    // Left music stage: x = 24 .. 404 (380 px wide, 22 px clean gap to enlarged dial at x=426)
    let x0 = work.minX + 24.0 * sx + (1.0 - alpha) * -24.0 * sx
    let stageW = 380.0 * sx
    let y0 = work.minY
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)

    canvas.drawText(
        text: "NOW PLAYING", x: x0, y: y0 + nrMid(64.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: withAlpha(accent, 0.95 * alpha),
        align: DashTextAlign.left, kern: 2.4 * u
    )
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(
        text: "蓝牙歌词", x: x0 + 104.0 * sx, y: y0 + nrMid(64.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.medium,
        color: rgba(124.0, 138.0, 158.0, 0.80 * alpha),
        align: DashTextAlign.left, kern: 1.0 * u
    )
    canvas.setFontDesign(design: DashFontDesign.mecha)

    // Album cover (112 x 112)
    let ax = x0
    let ay = y0 + 82.0 * sy
    let asz = 112.0 * u
    if s.mediaHasArt {
        canvas.drawImage(
            name: "__media_album_art",
            cx: ax + asz * 0.5, cy: ay + asz * 0.5,
            width: asz, height: asz, alpha: alpha
        )
    } else {
        canvas.drawSolidCard(
            rect: DashRect(x: ax, y: ay, width: asz, height: asz),
            fill: rgba(20.0, 26.0, 44.0, alpha),
            stroke: rgba(255.0, 255.0, 255.0, 0.16 * alpha),
            radius: 10.0 * u
        )
        let dcx = ax + asz * 0.5
        let dcy = ay + asz * 0.5
        canvas.drawArc(
            cx: dcx, cy: dcy, radius: asz * 0.32, startDeg: 0.0, endDeg: 360.0,
            color: withAlpha(accent, 0.75 * alpha), lineWidth: 2.0 * u, cap: DashLineCap.butt
        )
        canvas.drawArc(
            cx: dcx, cy: dcy, radius: asz * 0.22, startDeg: 0.0, endDeg: 360.0,
            color: rgba(255.0, 255.0, 255.0, 0.25 * alpha), lineWidth: 1.2 * u, cap: DashLineCap.butt
        )
        canvas.fillCircle(cx: dcx, cy: dcy, radius: asz * 0.055, color: withAlpha(accent, 0.90 * alpha))
    }

    // Track title & artist (x = x0 + 126 .. x0 + 374)
    let metaX = x0 + asz + 14.0 * sx
    let album = s.mediaAlbum
    let title = s.mediaTitle
    let artist = s.mediaArtist
    let titleRaw = strLen(album) > 0 ? album : (strLen(title) > 0 ? title : artist)
    let titleLine = strWrapLine(titleRaw, 12, 0)
    let artistLine = strWrapLine(artist, 18, 0)
    canvas.setFontDesign(design: DashFontDesign.standard)
    if strLen(titleLine) > 0 {
        canvas.drawText(
            text: titleLine, x: metaX, y: y0 + nrMid(110.0 * sy, 19.5 * u),
            size: 19.5 * u, weight: DashFontWeight.bold,
            color: rgba(244.0, 248.0, 255.0, alpha), align: DashTextAlign.left
        )
    }
    if strLen(artistLine) > 0 {
        canvas.drawText(
            text: artistLine, x: metaX, y: y0 + nrMid(136.0 * sy, 12.5 * u),
            size: 12.5 * u, weight: DashFontWeight.medium,
            color: rgba(160.0, 176.0, 198.0, 0.95 * alpha), align: DashTextAlign.left
        )
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)

    // Progress bar + time codes
    let px0 = metaX
    let pw = 248.0 * sx
    let py = y0 + 162.0 * sy
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.drawPill(
        rect: DashRect(x: px0, y: py, width: pw, height: 3.2 * sy),
        fill: rgba(38.0, 46.0, 60.0, 0.95 * alpha), stroke: noCol, radius: 1.6 * sy
    )
    if prog > 0.004 {
        canvas.drawPill(
            rect: DashRect(x: px0, y: py, width: dMax(3.2 * sy, pw * prog), height: 3.2 * sy),
            fill: withAlpha(accent, 0.95 * alpha), stroke: noCol, radius: 1.6 * sy
        )
        canvas.fillCircle(cx: px0 + pw * prog, cy: py + 1.6 * sy, radius: 3.4 * u, color: rgba(255.0, 255.0, 255.0, alpha))
    }
    let durText = nrFmtMMSS(s.mediaDurationSec)
    let curText = nrFmtMMSS(s.mediaDurationSec * prog)
    canvas.drawText(
        text: curText, x: px0, y: y0 + nrMid(184.0 * sy, 9.5 * u),
        size: 9.5 * u, weight: DashFontWeight.semibold,
        color: rgba(140.0, 155.0, 176.0, 0.90 * alpha),
        align: DashTextAlign.left, monoDigits: true, kern: 0.6 * u
    )
    canvas.drawText(
        text: durText, x: px0 + pw, y: y0 + nrMid(184.0 * sy, 9.5 * u),
        size: 9.5 * u, weight: DashFontWeight.semibold,
        color: rgba(140.0, 155.0, 176.0, 0.90 * alpha),
        align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u
    )

    canvas.fillRect(
        rect: DashRect(x: x0, y: y0 + 214.0 * sy, width: stageW, height: 1.0 * u),
        color: rgba(140.0, 160.0, 190.0, 0.14 * alpha)
    )

    // Lyrics
    let prev = ctx.fx.previousMediaTitle
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lyricFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.40, 0.0, 1.0))
    let lyricY = (1.0 - lyricFade) * 10.0 * sy
    let lyricA = alpha * (0.25 + 0.75 * lyricFade)

    canvas.setFontDesign(design: DashFontDesign.standard)
    if strLen(prev) > 0 {
        canvas.drawText(
            text: strWrapLine(prev, 24, 0), x: x0, y: y0 + nrMid(252.0 * sy, 13.5 * u),
            size: 13.5 * u, weight: DashFontWeight.medium,
            color: rgba(150.0, 163.0, 182.0, 0.52 * alpha), align: DashTextAlign.left
        )
    }
    canvas.drawPill(
        rect: DashRect(x: x0, y: y0 + 272.0 * sy, width: 3.2 * sx, height: 82.0 * sy),
        fill: withAlpha(accent, 0.95 * alpha), stroke: noCol, radius: 1.6 * sx
    )
    let line0 = strWrapLine(lyric, 13, 0)
    let line1 = strWrapLine(lyric, 13, 1)
    if strLen(line0) > 0 {
        canvas.drawText(
            text: line0, x: x0 + 16.0 * sx, y: y0 + nrMid(304.0 * sy + lyricY, 27.5 * u),
            size: 27.5 * u, weight: DashFontWeight.bold,
            color: rgba(255.0, 255.0, 255.0, lyricA),
            align: DashTextAlign.left, glowColor: withAlpha(accent, 0.40 * lyricA)
        )
    }
    if strLen(line1) > 0 {
        canvas.drawText(
            text: line1, x: x0 + 16.0 * sx, y: y0 + nrMid(344.0 * sy + lyricY, 27.5 * u),
            size: 27.5 * u, weight: DashFontWeight.bold,
            color: rgba(236.0, 243.0, 255.0, 0.92 * lyricA), align: DashTextAlign.left
        )
    }

    // Bottom compact clock + trip footer so key ride info stays visible
    canvas.fillRect(
        rect: DashRect(x: x0, y: y0 + 392.0 * sy, width: stageW, height: 1.0 * u),
        color: rgba(140.0, 160.0, 190.0, 0.12 * alpha)
    )
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(
        text: snapshotClockText(s), x: x0, y: y0 + nrMid(424.0 * sy, 18.0 * u),
        size: 18.0 * u, weight: DashFontWeight.heavy,
        color: rgba(224.0, 234.0, 248.0, 0.90 * alpha),
        align: DashTextAlign.left, monoDigits: true, kern: 0.8 * u
    )
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(
        text: "行程 \(fmt1(s.displayedTripDistanceKm)) km · 均速 \(roundInt(s.avgSpeedKmh)) km/h",
        x: x0 + stageW, y: y0 + nrMid(422.0 * sy, 12.0 * u),
        size: 12.0 * u, weight: DashFontWeight.medium,
        color: rgba(142.0, 158.0, 180.0, 0.88 * alpha),
        align: DashTextAlign.right
    )
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

// MARK: - Compact Right Telemetry Strip (Music Mode: x = 844 .. 1002)

private func drawNrRightMusicStrip(
    canvas: DashCanvas,
    work: DashRect,
    sx: Double,
    sy: Double,
    u: Double,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    hasPower: Bool,
    kw: Double,
    isRegen: Bool,
    alpha: Double
) {
    let xR = work.maxX - 22.0 * sx + (1.0 - alpha) * 18.0 * sx
    let xL = xR - 158.0 * sx
    let wd = xR - xL
    let y0 = work.minY
    let white = rgba(255.0, 255.0, 255.0)
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    let green = rgba(46.0, 232.0, 158.0)

    // 1. Battery + Range block (preserved while left wing is hidden)
    canvas.drawText(
        text: "BATTERY", x: xR, y: y0 + nrMid(54.0 * sy, 9.5 * u),
        size: 9.5 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95 * alpha),
        align: DashTextAlign.right, kern: 2.0 * u
    )
    if ctx.battery.hasData {
        let pct = ctx.battery.percent ?? 0
        let low = pct <= 20
        let barCol = low ? rgba(255.0, 56.0, 76.0) : accent
        canvas.drawText(
            text: ctx.battery.percentText, x: xR, y: y0 + nrMid(94.0 * sy, 34.0 * u),
            size: 34.0 * u, weight: DashFontWeight.heavy,
            color: withAlpha(low ? rgba(255.0, 72.0, 88.0) : rgba(244.0, 248.0, 255.0), alpha),
            align: DashTextAlign.right, monoDigits: true
        )
        let gap = 2.5 * sx
        let segW = (wd - gap * 9.0) / 10.0
        let barY = y0 + 106.0 * sy
        let barH = 7.0 * sy
        let fillPct = dClamp(toDouble(pct) / 10.0, 0.0, 10.0)
        for i in 0..<10 {
            let bx = xL + toDouble(i) * (segW + gap)
            canvas.drawPill(
                rect: DashRect(x: bx, y: barY, width: segW, height: barH),
                fill: rgba(28.0, 35.0, 48.0, 0.95 * alpha), stroke: noCol, radius: 1.4 * sy
            )
            let f = dClamp(fillPct - toDouble(i), 0.0, 1.0)
            if f > 0.02 {
                canvas.drawPill(
                    rect: DashRect(x: bx, y: barY, width: dMax(segW * 0.2, segW * f), height: barH),
                    fill: withAlpha(barCol, 0.92 * alpha), stroke: noCol, radius: 1.4 * sy
                )
            }
        }
        if let rangeKm = s.vehicleRangeKm {
            canvas.setFontDesign(design: DashFontDesign.standard)
            canvas.drawText(
                text: "续航 \(fmt0(rangeKm)) km", x: xR, y: y0 + nrMid(134.0 * sy, 12.5 * u),
                size: 12.5 * u, weight: DashFontWeight.semibold,
                color: rgba(186.0, 200.0, 220.0, 0.90 * alpha), align: DashTextAlign.right
            )
            canvas.setFontDesign(design: DashFontDesign.mecha)
        }
    } else {
        canvas.drawText(
            text: "--", x: xR, y: y0 + nrMid(94.0 * sy, 34.0 * u),
            size: 34.0 * u, weight: DashFontWeight.heavy,
            color: rgba(124.0, 138.0, 158.0, 0.9 * alpha), align: DashTextAlign.right
        )
    }

    canvas.fillRect(
        rect: DashRect(x: xL, y: y0 + 154.0 * sy, width: wd, height: 1.0 * u),
        color: rgba(140.0, 160.0, 190.0, 0.14 * alpha)
    )

    // 2. Power readout + compact 24-seg bipolar bar
    canvas.drawText(
        text: "POWER", x: xR, y: y0 + nrMid(178.0 * sy, 9.5 * u),
        size: 9.5 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95 * alpha),
        align: DashTextAlign.right, kern: 2.0 * u
    )
    let pMid = y0 + nrMid(224.0 * sy, 34.0 * u)
    let uMid = y0 + nrMid(224.0 * sy, 13.0 * u)
    if hasPower {
        let pCol = isRegen ? green : accent
        canvas.drawText(
            text: "kW", x: xR, y: uMid,
            size: 13.0 * u, weight: DashFontWeight.bold,
            color: withAlpha(pCol, 0.95 * alpha), align: DashTextAlign.right
        )
        let valStr = isRegen ? "-\(fmt1(dAbs(kw)))" : "\(fmt1(dAbs(kw)))"
        canvas.drawText(
            text: valStr, x: xR - 28.0 * sx, y: pMid,
            size: 34.0 * u, weight: DashFontWeight.heavy,
            color: withAlpha(isRegen ? rgba(143.0, 245.0, 204.0) : rgba(246.0, 250.0, 255.0), alpha),
            align: DashTextAlign.right, monoDigits: true
        )
    } else {
        canvas.drawText(
            text: "-- kW", x: xR, y: pMid,
            size: 28.0 * u, weight: DashFontWeight.heavy,
            color: rgba(124.0, 138.0, 158.0, 0.9 * alpha), align: DashTextAlign.right
        )
    }
    let barY = y0 + 242.0 * sy
    let barH = 8.5 * sy
    let pGap = 2.0 * sx
    let segCount = 24
    let segW = (wd - pGap * toDouble(segCount - 1)) / toDouble(segCount)
    for i in 0..<segCount {
        let bx = xL + toDouble(i) * (segW + pGap)
        canvas.fillRect(
            rect: DashRect(x: bx, y: barY, width: segW, height: barH),
            color: rgba(26.0, 33.0, 46.0, 0.95 * alpha)
        )
    }
    if hasPower && !isRegen {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * 19.0)
        for j in 0..<cnt {
            let idx = 5 + j
            let bx = xL + toDouble(idx) * (segW + pGap)
            let t = toDouble(j) / 18.0
            let col = mixColor(accent, white, 0.10 + 0.45 * t * t)
            canvas.fillRect(
                rect: DashRect(x: bx, y: barY, width: segW, height: barH),
                color: withAlpha(col, 0.95 * alpha)
            )
        }
    }
    if hasPower && isRegen {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * 5.0)
        for j in 0..<cnt {
            let idx = 4 - j
            let bx = xL + toDouble(idx) * (segW + pGap)
            canvas.fillRect(
                rect: DashRect(x: bx, y: barY, width: segW, height: barH),
                color: withAlpha(green, 0.95 * alpha)
            )
        }
    }
    let zeroX = xL + wd * (5.0 / 24.0)
    canvas.drawLine(
        x1: zeroX, y1: barY - 3.0 * sy, x2: zeroX, y2: barY + barH + 3.0 * sy,
        color: rgba(230.0, 240.0, 252.0, 0.55 * alpha), width: 1.3 * u, cap: DashLineCap.butt
    )

    canvas.fillRect(
        rect: DashRect(x: xL, y: y0 + 272.0 * sy, width: wd, height: 1.0 * u),
        color: rgba(140.0, 160.0, 190.0, 0.14 * alpha)
    )

    // 3. Compact MAX / VOLTAGE + NITRO
    canvas.drawText(
        text: "MAX", x: xL, y: y0 + nrMid(302.0 * sy, 9.5 * u),
        size: 9.5 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.6 * u
    )
    canvas.drawText(
        text: "\(roundInt(s.maxSpeedKmh)) km/h", x: xR, y: y0 + nrMid(302.0 * sy, 14.0 * u),
        size: 14.0 * u, weight: DashFontWeight.heavy,
        color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true
    )
    if let vt = ctx.battery.voltageText {
        canvas.drawText(
            text: "VOLT", x: xL, y: y0 + nrMid(332.0 * sy, 9.5 * u),
            size: 9.5 * u, weight: DashFontWeight.bold,
            color: rgba(124.0, 138.0, 158.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.6 * u
        )
        canvas.drawText(
            text: vt, x: xR, y: y0 + nrMid(332.0 * sy, 14.0 * u),
            size: 14.0 * u, weight: DashFontWeight.heavy,
            color: rgba(206.0, 220.0, 238.0, 0.92 * alpha), align: DashTextAlign.right, monoDigits: true
        )
    }

    let nitroPct = dClamp(s.nitro.levelPercent, 0.0, 100.0)
    canvas.drawText(
        text: "NITRO", x: xL, y: y0 + nrMid(384.0 * sy, 9.5 * u),
        size: 9.5 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.8 * u
    )
    canvas.drawText(
        text: "\(roundInt(nitroPct))%", x: xR, y: y0 + nrMid(384.0 * sy, 11.0 * u),
        size: 11.0 * u, weight: DashFontWeight.bold,
        color: rgba(110.0, 228.0, 255.0, 0.95 * alpha), align: DashTextAlign.right, monoDigits: true
    )
    let ny = y0 + 394.0 * sy
    let nh = 5.5 * sy
    canvas.drawPill(
        rect: DashRect(x: xL, y: ny, width: wd, height: nh),
        fill: rgba(26.0, 33.0, 46.0, 0.95 * alpha), stroke: noCol, radius: 2.8 * sy
    )
    let nf = nitroPct / 100.0
    if nf > 0.01 {
        canvas.drawPill(
            rect: DashRect(x: xL, y: ny, width: wd * nf, height: nh),
            fill: rgba(120.0, 224.0, 255.0, 0.95 * alpha), stroke: noCol, radius: 2.8 * sy
        )
    }
}

// MARK: - Right Telemetry Wing (power / stats / tire / nitro)

private func drawNrRightWing(
    canvas: DashCanvas,
    work: DashRect,
    sx: Double,
    sy: Double,
    u: Double,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    hasPower: Bool,
    kw: Double,
    isRegen: Bool,
    tireMix: Double,
    alpha: Double
) {
    let xR = work.maxX - 30.0 * sx + (1.0 - alpha) * 20.0 * sx
    let xL = xR - 216.0 * sx
    let wd = xR - xL
    let y0 = work.minY
    let white = rgba(255.0, 255.0, 255.0)
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    let green = rgba(46.0, 232.0, 158.0)

    // POWER header + value + unit
    canvas.drawText(
        text: "POWER", x: xR, y: y0 + nrMid(50.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95),
        align: DashTextAlign.right, kern: 2.4 * u
    )
    let valMid = y0 + nrMid(132.0 * sy, 44.0 * u)
    let unitMid = y0 + nrMid(132.0 * sy, 15.0 * u)
    if hasPower {
        if isRegen {
            canvas.drawText(
                text: "kW", x: xR, y: unitMid,
                size: 15.0 * u, weight: DashFontWeight.bold,
                color: rgba(70.0, 238.0, 176.0, 0.95),
                align: DashTextAlign.right, kern: 0.4 * u
            )
            let valStr = "-\(fmt1(dAbs(kw)))"
            canvas.drawGradientText(
                text: valStr, x: xR - 34.0 * sx, y: valMid, size: 44.0 * u,
                colors: [rgba(228.0, 255.0, 244.0, 1.0), rgba(143.0, 245.0, 204.0, 1.0), rgba(70.0, 220.0, 170.0, 1.0)],
                glowColor: rgba(46.0, 232.0, 158.0, 0.35),
                skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false
            )
        } else {
            canvas.drawText(
                text: "kW", x: xR, y: unitMid,
                size: 15.0 * u, weight: DashFontWeight.bold,
                color: withAlpha(accent, 0.95),
                align: DashTextAlign.right, kern: 0.4 * u
            )
            let valStr = "\(fmt1(dAbs(kw)))"
            canvas.drawGradientText(
                text: valStr, x: xR - 34.0 * sx, y: valMid, size: 44.0 * u,
                colors: [rgba(255.0, 255.0, 255.0, 1.0), rgba(240.0, 245.0, 252.0, 1.0), rgba(190.0, 204.0, 224.0, 1.0)],
                glowColor: withAlpha(accent, 0.35),
                skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false
            )
        }
    } else {
        canvas.drawText(
            text: "kW", x: xR, y: unitMid,
            size: 15.0 * u, weight: DashFontWeight.bold,
            color: rgba(124.0, 138.0, 158.0, 0.9), align: DashTextAlign.right
        )
        canvas.drawText(
            text: "--", x: xR - 34.0 * sx, y: valMid,
            size: 44.0 * u, weight: DashFontWeight.heavy,
            color: rgba(124.0, 138.0, 158.0, 0.9), align: DashTextAlign.right
        )
    }

    // Bipolar power bar (-1.5 .. +7.2 kW)
    let barY = y0 + 152.0 * sy
    let barH = 10.0 * sy
    let gap = 2.0 * sx
    let segW = (wd - gap * 43.0) / 44.0
    for i in 0..<44 {
        let bx = xL + toDouble(i) * (segW + gap)
        canvas.fillRect(
            rect: DashRect(x: bx, y: barY, width: segW, height: barH),
            color: rgba(26.0, 33.0, 46.0, 0.95)
        )
    }
    if hasPower && !isRegen {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * 36.0)
        if cnt > 0 {
            for j in 0..<cnt {
                let idx = 8 + j
                let bx = xL + toDouble(idx) * (segW + gap)
                let t = toDouble(j) / 35.0
                let col = mixColor(accent, white, 0.10 + 0.50 * t * t)
                canvas.fillRect(
                    rect: DashRect(x: bx, y: barY - 1.5 * sy, width: segW, height: barH + 3.0 * sy),
                    color: withAlpha(col, 0.18)
                )
                canvas.fillRect(
                    rect: DashRect(x: bx, y: barY, width: segW, height: barH),
                    color: withAlpha(col, 0.95)
                )
            }
        }
    }
    if hasPower && isRegen {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * 8.0)
        if cnt > 0 {
            for j in 0..<cnt {
                let idx = 7 - j
                let bx = xL + toDouble(idx) * (segW + gap)
                canvas.fillRect(
                    rect: DashRect(x: bx, y: barY - 1.5 * sy, width: segW, height: barH + 3.0 * sy),
                    color: withAlpha(green, 0.20)
                )
                canvas.fillRect(
                    rect: DashRect(x: bx, y: barY, width: segW, height: barH),
                    color: withAlpha(green, 0.95)
                )
            }
        }
    }
    let zeroX = xL + wd * 0.172
    canvas.drawLine(
        x1: zeroX, y1: barY - 4.0 * sy, x2: zeroX, y2: barY + barH + 4.0 * sy,
        color: rgba(230.0, 240.0, 252.0, 0.55), width: 1.4 * u, cap: DashLineCap.butt
    )
    canvas.drawText(
        text: "-1.5", x: xL, y: y0 + nrMid(176.0 * sy, 8.5 * u),
        size: 8.5 * u, weight: DashFontWeight.bold,
        color: rgba(110.0, 126.0, 148.0, 0.80), align: DashTextAlign.left
    )
    canvas.drawText(
        text: "+7.2 kW", x: xR, y: y0 + nrMid(176.0 * sy, 8.5 * u),
        size: 8.5 * u, weight: DashFontWeight.bold,
        color: rgba(110.0, 126.0, 148.0, 0.80), align: DashTextAlign.right
    )

    canvas.fillRect(
        rect: DashRect(x: xL, y: y0 + 196.0 * sy, width: wd, height: 1.0 * u),
        color: rgba(140.0, 160.0, 190.0, 0.14)
    )

    // Stats rows
    let maxText = "\(roundInt(s.maxSpeedKmh)) km/h"
    let avgText = "\(roundInt(s.avgSpeedKmh)) km/h"
    let leanText = "\(roundInt(dAbs(s.leanAngleDeg)))°"
    canvas.drawText(
        text: "MAX SPEED", x: xL, y: y0 + nrMid(222.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95), align: DashTextAlign.left, kern: 1.8 * u
    )
    canvas.drawText(
        text: maxText, x: xR, y: y0 + nrMid(222.0 * sy, 14.5 * u),
        size: 14.5 * u, weight: DashFontWeight.heavy,
        color: rgba(233.0, 240.0, 250.0, 1.0), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u
    )
    canvas.drawText(
        text: "AVG SPEED", x: xL, y: y0 + nrMid(250.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95), align: DashTextAlign.left, kern: 1.8 * u
    )
    canvas.drawText(
        text: avgText, x: xR, y: y0 + nrMid(250.0 * sy, 14.5 * u),
        size: 14.5 * u, weight: DashFontWeight.heavy,
        color: rgba(233.0, 240.0, 250.0, 1.0), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u
    )
    canvas.drawText(
        text: "LEAN ANGLE", x: xL, y: y0 + nrMid(278.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95), align: DashTextAlign.left, kern: 1.8 * u
    )
    canvas.drawText(
        text: leanText, x: xR, y: y0 + nrMid(278.0 * sy, 14.5 * u),
        size: 14.5 * u, weight: DashFontWeight.heavy,
        color: rgba(233.0, 240.0, 250.0, 1.0), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u
    )

    canvas.fillRect(
        rect: DashRect(x: xL, y: y0 + 300.0 * sy, width: wd, height: 1.0 * u),
        color: rgba(140.0, 160.0, 190.0, 0.14)
    )

    // Tire pressure block (only when TPMS telemetry is available)
    if tireMix > 0.02 {
        canvas.drawText(
            text: "TIRE PRESSURE", x: xL, y: y0 + nrMid(324.0 * sy, 10.0 * u),
            size: 10.0 * u, weight: DashFontWeight.bold,
            color: rgba(124.0, 138.0, 158.0, 0.95 * tireMix),
            align: DashTextAlign.left, kern: 2.0 * u
        )
        let tp = ctx.effectiveTires
        canvas.setFontDesign(design: DashFontDesign.standard)
        if let fp = tp.frontPressureBar {
            canvas.drawText(
                text: "前 \(fmt1(fp))", x: xL, y: y0 + nrMid(350.0 * sy, 15.0 * u),
                size: 15.0 * u, weight: DashFontWeight.medium,
                color: rgba(233.0, 240.0, 250.0, tireMix), align: DashTextAlign.left
            )
        } else {
            canvas.drawText(
                text: "前 --", x: xL, y: y0 + nrMid(350.0 * sy, 15.0 * u),
                size: 15.0 * u, weight: DashFontWeight.medium,
                color: rgba(150.0, 163.0, 182.0, tireMix), align: DashTextAlign.left
            )
        }
        if let rp = tp.rearPressureBar {
            canvas.drawText(
                text: "后 \(fmt1(rp))", x: xL + 76.0 * sx, y: y0 + nrMid(350.0 * sy, 15.0 * u),
                size: 15.0 * u, weight: DashFontWeight.medium,
                color: rgba(233.0, 240.0, 250.0, tireMix), align: DashTextAlign.left
            )
        } else {
            canvas.drawText(
                text: "后 --", x: xL + 76.0 * sx, y: y0 + nrMid(350.0 * sy, 15.0 * u),
                size: 15.0 * u, weight: DashFontWeight.medium,
                color: rgba(150.0, 163.0, 182.0, tireMix), align: DashTextAlign.left
            )
        }
        canvas.setFontDesign(design: DashFontDesign.mecha)
        canvas.drawText(
            text: "bar", x: xR, y: y0 + nrMid(350.0 * sy, 10.0 * u),
            size: 10.0 * u, weight: DashFontWeight.semibold,
            color: rgba(160.0, 176.0, 198.0, 0.80 * tireMix),
            align: DashTextAlign.right, kern: 0.8 * u
        )
    }

    // Nitro tank
    let nitroPct = dClamp(s.nitro.levelPercent, 0.0, 100.0)
    canvas.drawText(
        text: "NITRO", x: xL, y: y0 + nrMid(384.0 * sy, 10.0 * u),
        size: 10.0 * u, weight: DashFontWeight.bold,
        color: rgba(124.0, 138.0, 158.0, 0.95), align: DashTextAlign.left, kern: 2.2 * u
    )
    canvas.drawText(
        text: "\(roundInt(nitroPct))%", x: xR, y: y0 + nrMid(384.0 * sy, 11.5 * u),
        size: 11.5 * u, weight: DashFontWeight.bold,
        color: rgba(110.0, 228.0, 255.0, 0.95), align: DashTextAlign.right, monoDigits: true
    )
    let ny = y0 + 393.0 * sy
    let nh = 6.0 * sy
    canvas.drawPill(
        rect: DashRect(x: xL, y: ny, width: wd, height: nh),
        fill: rgba(26.0, 33.0, 46.0, 0.95), stroke: noCol, radius: 3.0 * sy
    )
    let nf = nitroPct / 100.0
    if nf > 0.01 {
        canvas.drawPill(
            rect: DashRect(x: xL - 1.0 * sy, y: ny - 1.5 * sy, width: wd * nf + 2.0 * sy, height: nh + 3.0 * sy),
            fill: rgba(80.0, 200.0, 255.0, 0.22), stroke: noCol, radius: 4.0 * sy
        )
        canvas.drawPill(
            rect: DashRect(x: xL, y: ny, width: wd * nf, height: nh),
            fill: rgba(120.0, 224.0, 255.0, 0.95), stroke: rgba(200.0, 244.0, 255.0, 0.85), radius: 3.0 * sy
        )
    }
}

// MARK: - Central Turbine Dial

private func drawNrDial(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    cx: Double,
    cy: Double,
    radius: Double,
    mode: Int,
    accent: DashColor,
    gearName: String,
    isSport: Bool
) {
    let k = radius / 215.0
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let speedVal = dClamp(s.speedKmh, 0.0, scaleMax)
    let frac = speedVal / scaleMax
    let sweepDeg = frac * 270.0
    let speedDeg = 135.0 + sweepDeg
    let speedRad = speedDeg * nrRad
    let white = rgba(255.0, 255.0, 255.0)

    canvas.save()
    canvas.translate(dx: cx, dy: cy)
    canvas.scale(sx: k, sy: k)

    // 1. Dial well
    canvas.fillCircle(cx: 0.0, cy: 0.0, radius: 195.0, color: rgba(6.0, 7.0, 11.0, 1.0))
    canvas.drawRadialGradient(
        cx: 0.0, cy: 0.0, radius: 195.0,
        colors: [rgba(8.0, 10.0, 15.0, 0.0), rgba(4.0, 5.0, 8.0, 0.55)],
        locations: [0.55, 1.0]
    )

    // 2. Rotating 46-blade turbine ring (stationary at 0 km/h, spins proportional to live power)
    let rotDeg = ctx.fx.wheelPhase * 360.0
    let bladeStep = 360.0 / 46.0
    for i in 0..<46 {
        let aDeg = rotDeg + toDouble(i) * bladeStep
        let a = aDeg * nrRad
        let bDeg = dRem(aDeg - 135.0 + 7200.0, 360.0)
        let inGauge = bDeg <= 270.5
        let lit = inGauge && bDeg <= sweepDeg + 0.01
        let bx0 = dCos(a) * 161.5
        let by0 = dSin(a) * 161.5
        let bx1 = dCos(a + 0.16) * 189.5
        let by1 = dSin(a + 0.16) * 189.5
        if lit {
            let f = 0.40 + 0.60 * dMin(1.0, (sweepDeg - bDeg) / 110.0)
            canvas.drawLine(
                x1: bx0, y1: by0, x2: bx1, y2: by1,
                color: withAlpha(accent, 0.22 * f), width: 5.2, cap: DashLineCap.round
            )
            canvas.drawLine(
                x1: bx0, y1: by0, x2: bx1, y2: by1,
                color: withAlpha(mixColor(accent, white, 0.14), 0.92 * f),
                width: 2.1, cap: DashLineCap.round
            )
        } else if inGauge {
            canvas.drawLine(
                x1: bx0, y1: by0, x2: bx1, y2: by1,
                color: rgba(74.0, 86.0, 106.0, 0.88), width: 2.0, cap: DashLineCap.butt
            )
        } else {
            canvas.drawLine(
                x1: bx0, y1: by0, x2: bx1, y2: by1,
                color: rgba(46.0, 55.0, 70.0, 0.70), width: 2.0, cap: DashLineCap.butt
            )
        }
    }
    // Rotor boundary rings
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 190.5, startDeg: 0.0, endDeg: 360.0,
        color: rgba(168.0, 186.0, 212.0, 0.26), lineWidth: 1.0, cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 160.5, startDeg: 0.0, endDeg: 360.0,
        color: rgba(168.0, 186.0, 212.0, 0.14), lineWidth: 1.0, cap: DashLineCap.butt
    )

    // 3. Speed luminous arc
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 154.5, startDeg: 135.0, endDeg: 405.0,
        color: rgba(120.0, 140.0, 168.0, 0.18), lineWidth: 3.4, cap: DashLineCap.round
    )
    if frac > 0.004 {
        canvas.drawArc(
            cx: 0.0, cy: 0.0, radius: 154.5, startDeg: 135.0, endDeg: speedDeg,
            color: withAlpha(accent, 0.22), lineWidth: 9.0, cap: DashLineCap.round
        )
        canvas.drawArc(
            cx: 0.0, cy: 0.0, radius: 154.5, startDeg: 135.0, endDeg: speedDeg,
            color: withAlpha(accent, 0.95), lineWidth: 3.4, cap: DashLineCap.round
        )
        let tx = dCos(speedRad) * 154.5
        let ty = dSin(speedRad) * 154.5
        canvas.fillCircle(cx: tx, cy: ty, radius: 6.6, color: withAlpha(accent, 0.30))
        canvas.fillCircle(cx: tx, cy: ty, radius: 3.3, color: rgba(255.0, 255.0, 255.0, 1.0))
    }

    // 4. Dynamic 0..scaleMax km/h ticks (80 fine ticks, 10-step major, 5-step mid)
    for ti in 0..<81 {
        let tFrac = toDouble(ti) / 80.0
        let deg = 135.0 + tFrac * 270.0
        let a = deg * nrRad
        let major = ti % 10 == 0
        let mid = !major && ti % 5 == 0
        let passed = tFrac <= frac + 0.001
        let rIn = major ? 135.0 : (mid ? 140.5 : 144.5)
        var tw = 0.9
        if major { tw = 2.5 } else if mid { tw = 1.6 }
        var tc = rgba(152.0, 170.0, 196.0, 0.38)
        if major {
            tc = passed
                ? withAlpha(mixColor(accent, white, 0.25), 0.98)
                : rgba(228.0, 238.0, 250.0, 0.88)
        } else if mid {
            tc = passed ? withAlpha(accent, 0.72) : rgba(176.0, 192.0, 214.0, 0.55)
        } else {
            tc = passed ? withAlpha(accent, 0.60) : rgba(152.0, 170.0, 196.0, 0.38)
        }
        canvas.drawLine(
            x1: dCos(a) * rIn, y1: dSin(a) * rIn,
            x2: dCos(a) * 151.5, y2: dSin(a) * 151.5,
            color: tc, width: tw, cap: DashLineCap.butt
        )
    }

    // 5. Dynamic scale numerals (25/60/80/100/120 km/h)
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 105 ? 10 : 20)
    var nv = 0
    while nv <= maxInt {
        let vd = toDouble(nv)
        let a = (135.0 + (vd / scaleMax) * 270.0) * nrRad
        let passed = vd <= speedVal + 0.01
        let numText = "\(nv)"
        canvas.drawText(
            text: numText, x: dCos(a) * 124.5, y: dSin(a) * 124.5,
            size: maxInt >= 100 && nStep == 10 ? 11.8 : 13.5, weight: DashFontWeight.bold,
            color: passed
                ? withAlpha(mixColor(accent, white, 0.35), 0.98)
                : rgba(184.0, 198.0, 220.0, 0.72),
            align: DashTextAlign.center, monoDigits: true
        )
        nv = nv + nStep
    }

    // 6. Inner dial plate
    canvas.fillCircle(cx: 0.0, cy: 0.0, radius: 110.0, color: rgba(10.0, 13.0, 20.0, 1.0))
    canvas.drawRadialGradient(
        cx: -18.0, cy: -22.0, radius: 92.0,
        colors: [rgba(24.0, 32.0, 48.0, 0.95), rgba(14.0, 18.0, 28.0, 0.55), rgba(10.0, 13.0, 20.0, 0.0)],
        locations: [0.0, 0.58, 1.0]
    )
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 110.0, startDeg: 0.0, endDeg: 360.0,
        color: rgba(150.0, 172.0, 204.0, 0.30), lineWidth: 1.5, cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 101.0, startDeg: 0.0, endDeg: 360.0,
        color: rgba(255.0, 255.0, 255.0, 0.05), lineWidth: 1.0, cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 107.5, startDeg: -137.5, endDeg: -43.0,
        color: rgba(255.0, 255.0, 255.0, 0.10), lineWidth: 1.4, cap: DashLineCap.butt
    )

    // 7. Short-band luminous pointer (stays in the tick band, never covers digits)
    let ndx = dCos(speedRad)
    let ndy = dSin(speedRad)
    let npx = -ndy
    let npy = ndx
    canvas.drawLine(
        x1: ndx * 104.0, y1: ndy * 104.0, x2: ndx * 141.0, y2: ndy * 141.0,
        color: withAlpha(accent, 0.30), width: 8.0, cap: DashLineCap.round
    )
    let blade = DashPath()
    blade.moveTo(ndx * 142.0, ndy * 142.0)
    blade.lineTo(ndx * 124.0 + npx * 3.6, ndy * 124.0 + npy * 3.6)
    blade.lineTo(ndx * 103.0 + npx * 2.2, ndy * 103.0 + npy * 2.2)
    blade.lineTo(ndx * 103.0 - npx * 2.2, ndy * 103.0 - npy * 2.2)
    blade.lineTo(ndx * 124.0 - npx * 3.6, ndy * 124.0 - npy * 3.6)
    blade.close()
    canvas.fillPath(path: blade, color: withAlpha(lightenColor(mixColor(accent, white, 0.40), 0.10), 0.98))
    let core = DashPath()
    core.moveTo(ndx * 141.0, ndy * 141.0)
    core.lineTo(ndx * 114.0 + npx * 1.4, ndy * 114.0 + npy * 1.4)
    core.lineTo(ndx * 114.0 - npx * 1.4, ndy * 114.0 - npy * 1.4)
    core.close()
    canvas.fillPath(path: core, color: rgba(255.0, 255.0, 255.0, 0.92))
    canvas.fillCircle(cx: ndx * 142.0, cy: ndy * 142.0, radius: 5.2, color: withAlpha(accent, 0.32))
    canvas.fillCircle(cx: ndx * 142.0, cy: ndy * 142.0, radius: 2.4, color: rgba(255.0, 255.0, 255.0, 0.96))

    // 8. Dial typography
    let gLen = strLen(gearName)
    let gSize = gLen > 8 ? 13.0 : 14.5
    let gMid = -80.0 - gSize * 0.36
    canvas.drawText(
        text: gearName, x: 0.0, y: gMid, size: gSize,
        weight: DashFontWeight.heavy,
        color: withAlpha(mixColor(accent, white, 0.12), 1.0),
        align: DashTextAlign.center, kern: 2.8
    )
    let halfW = toDouble(gLen) * (gSize * 0.62 + 2.8) * 0.5 + 13.0
    let triL = DashPath()
    triL.moveTo(-halfW - 7.0, gMid)
    triL.lineTo(-halfW, gMid - 3.2)
    triL.lineTo(-halfW, gMid + 3.2)
    triL.close()
    canvas.fillPath(path: triL, color: withAlpha(accent, 0.70))
    let triR = DashPath()
    triR.moveTo(halfW + 7.0, gMid)
    triR.lineTo(halfW, gMid - 3.2)
    triR.lineTo(halfW, gMid + 3.2)
    triR.close()
    canvas.fillPath(path: triR, color: withAlpha(accent, 0.70))

    let isStaticLock = (mode == 0 || mode == -2) && speedVal < 0.8
    let centerGlyph = isStaticLock ? (mode == -2 ? "P" : "H") : dashboardSpeedText(s)
    canvas.drawGradientText(
        text: centerGlyph, x: 0.0, y: 2.0, size: 122.0,
        colors: isStaticLock
            ? [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.45), 1.0), withAlpha(accent, 1.0)]
            : [rgba(255.0, 255.0, 255.0, 1.0), rgba(232.0, 238.0, 248.0, 1.0), rgba(169.0, 185.0, 207.0, 1.0)],
        glowColor: withAlpha(accent, 0.42),
        skew: isSport ? 0.12 : 0.0,
        align: DashTextAlign.center, kern: 0.0, horizontal: false
    )
    canvas.drawText(
        text: isStaticLock ? (mode == -2 ? "LOCKED" : "HOLD") : "km/h", x: 0.0, y: 66.0 - 13.0 * 0.36, size: 13.0,
        weight: DashFontWeight.bold, color: isStaticLock ? withAlpha(accent, 0.95) : rgba(176.0, 192.0, 214.0, 0.88),
        align: DashTextAlign.center, kern: 4.2
    )
    canvas.drawText(
        text: "NIGHT ROTOR", x: 0.0, y: 88.0 - 8.0 * 0.36, size: 8.0,
        weight: DashFontWeight.bold, color: rgba(150.0, 166.0, 192.0, 0.55),
        align: DashTextAlign.center, kern: 3.6
    )

    // 9. Per-gear brushed-metal bezel (72 sheen segments)
    let dark = nrMetalDark(mode)
    let light = nrMetalLight(mode)
    for i in 0..<72 {
        let d = toDouble(i) * 5.0
        let rawK = 0.44 + 0.30 * dSin((d - 222.0) * nrRad) + 0.12 * dSin((d - 222.0) * 2.0 * nrRad + 0.6) + 0.08 * dSin((d + 30.0) * 3.0 * nrRad)
        let kk = dClamp(rawK, 0.06, 1.0)
        canvas.drawArc(
            cx: 0.0, cy: 0.0, radius: 205.0, startDeg: d, endDeg: d + 5.4,
            color: mixColor(dark, light, kk), lineWidth: 20.0, cap: DashLineCap.butt
        )
    }
    // Bezel edges & grooves
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 215.0, startDeg: 0.0, endDeg: 360.0,
        color: rgba(6.0, 8.0, 12.0, 0.90), lineWidth: 2.4, cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 195.0, startDeg: 0.0, endDeg: 360.0,
        color: rgba(6.0, 8.0, 12.0, 0.90), lineWidth: 2.4, cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 213.4, startDeg: 0.0, endDeg: 360.0,
        color: rgba(255.0, 255.0, 255.0, 0.10), lineWidth: 1.0, cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 196.6, startDeg: 0.0, endDeg: 360.0,
        color: rgba(255.0, 255.0, 255.0, 0.06), lineWidth: 1.0, cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 192.5, startDeg: 0.0, endDeg: 360.0,
        color: rgba(6.0, 8.0, 11.0, 0.92), lineWidth: 4.5, cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 194.3, startDeg: 0.0, endDeg: 360.0,
        color: withAlpha(accent, 0.55), lineWidth: 1.6, cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: 0.0, cy: 0.0, radius: 211.0, startDeg: 206.0, endDeg: 292.0,
        color: rgba(255.0, 255.0, 255.0, 0.30), lineWidth: 1.6, cap: DashLineCap.round
    )

    // 10. Four bezel screws
    for i in 0..<4 {
        let deg = 45.0 + toDouble(i) * 90.0
        let a = deg * nrRad
        let sxp = dCos(a) * 205.0
        let syp = dSin(a) * 205.0
        canvas.fillCircle(cx: sxp, cy: syp, radius: 4.6, color: mixColor(light, white, 0.35))
        canvas.drawArc(
            cx: sxp, cy: syp, radius: 4.6, startDeg: 0.0, endDeg: 360.0,
            color: rgba(6.0, 8.0, 12.0, 0.85), lineWidth: 1.2, cap: DashLineCap.butt
        )
        let sa = a + nrDegToRad45
        canvas.drawLine(
            x1: sxp - dCos(sa) * 3.2, y1: syp - dSin(sa) * 3.2,
            x2: sxp + dCos(sa) * 3.2, y2: syp + dSin(sa) * 3.2,
            color: rgba(10.0, 13.0, 18.0, 0.90), width: 1.4, cap: DashLineCap.butt
        )
    }

    canvas.restore()
}

// MARK: - SPORT Entry Cinema (3-act overlay, 0.00s .. 1.15s)

private func drawNrSportCinema(
    canvas: DashCanvas,
    work: DashRect,
    sx: Double,
    sy: Double,
    u: Double,
    elapsed: Double
) {
    let acc = rgba(255.0, 32.0, 62.0)
    let cx = work.minX + 512.0 * sx
    let cy = work.minY + 240.0 * sy

    var veil = 0.0
    var wmA = 0.0
    var wmScale = 1.0
    var laser = 0.0
    var ring = 0.0
    var ringA = 0.0

    if elapsed < 0.30 {
        let p = elapsed / 0.30
        let e = smoothstep(p)
        veil = 0.94 * e
        wmA = dMin(1.0, p * 1.6)
        wmScale = 1.5 - 0.5 * e
        ring = 0.25 + 0.4 * e
        ringA = (1.0 - p) * 0.5
    } else if elapsed < 0.72 {
        let p = (elapsed - 0.30) / 0.42
        veil = 0.94
        wmA = 1.0
        wmScale = 1.0
        if p < 0.45 {
            laser = smoothstep(p / 0.45)
        } else {
            laser = 1.0 - (p - 0.45) / 0.55
        }
        ringA = 0.4 * (1.0 - p)
        ring = 0.65 + p * 1.5
    } else {
        let p = (elapsed - 0.72) / 0.43
        let e = smoothstep(p)
        veil = 0.94 * (1.0 - e)
        wmA = 1.0 - e
        wmScale = 1.0 - 0.25 * e
    }

    if veil > 0.004 {
        canvas.fillRect(
            rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height),
            color: rgba(4.0, 5.0, 8.0, veil)
        )
    }

    // Radial speed streaks
    if elapsed < 0.72 {
        let sp = elapsed / 0.72
        var rawAl = 0.0
        if elapsed < 0.30 {
            rawAl = elapsed / 0.30
        } else {
            rawAl = 1.0 - (elapsed - 0.30) / 0.42
        }
        let alF = dClamp(rawAl, 0.0, 1.0) * 0.5
        for i in 0..<18 {
            let ang = toDouble(i) * nrTau / 18.0 + 0.17
            let r0 = (90.0 + toDouble((i * 53) % 80) + sp * 190.0) * u
            let r1 = r0 + 72.0 * u
            canvas.drawLine(
                x1: cx + dCos(ang) * r0, y1: cy + dSin(ang) * r0,
                x2: cx + dCos(ang) * r1, y2: cy + dSin(ang) * r1,
                color: withAlpha(acc, alF), width: 1.6 * u, cap: DashLineCap.butt
            )
        }
    }

    // Expanding ring
    if ringA > 0.01 {
        canvas.drawArc(
            cx: cx, cy: cy, radius: 215.0 * u * ring, startDeg: 0.0, endDeg: 360.0,
            color: withAlpha(acc, ringA), lineWidth: 2.4 * u, cap: DashLineCap.butt
        )
    }

    // Laser sweep
    if laser > 0.01 {
        let lw = work.width * 0.92 * laser
        canvas.drawLine(
            x1: cx - lw * 0.5, y1: cy, x2: cx + lw * 0.5, y2: cy,
            color: withAlpha(acc, 0.32), width: 10.0 * u, cap: DashLineCap.butt
        )
        canvas.drawLine(
            x1: cx - lw * 0.5, y1: cy, x2: cx + lw * 0.5, y2: cy,
            color: withAlpha(acc, 0.95), width: 3.0 * u, cap: DashLineCap.butt
        )
        canvas.drawLine(
            x1: cx - lw * 0.5, y1: cy, x2: cx + lw * 0.5, y2: cy,
            color: rgba(255.0, 255.0, 255.0, 0.95), width: 1.2 * u, cap: DashLineCap.butt
        )
    }

    // Wordmark
    if wmA > 0.01 {
        canvas.drawGradientText(
            text: "ZEEHO", x: cx, y: cy - 18.0 * sy * wmScale, size: 62.0 * u * wmScale,
            colors: [rgba(246.0, 248.0, 252.0, wmA), rgba(226.0, 234.0, 246.0, wmA), rgba(148.0, 160.0, 180.0, wmA)],
            glowColor: withAlpha(acc, 0.50 * wmA),
            skew: 0.14, align: DashTextAlign.center, kern: 16.0 * u * wmScale, horizontal: false
        )
        canvas.drawText(
            text: "S P O R T", x: cx, y: cy + 34.0 * sy * wmScale, size: 20.0 * u * wmScale,
            weight: DashFontWeight.bold, color: withAlpha(acc, wmA),
            align: DashTextAlign.center, kern: 2.0 * u * wmScale
        )
        let lineY = cy + 42.0 * sy * wmScale
        canvas.drawLine(
            x1: cx - 215.0 * u * wmScale, y1: lineY, x2: cx - 95.0 * u * wmScale, y2: lineY,
            color: withAlpha(acc, 0.70 * wmA), width: 1.5 * u, cap: DashLineCap.butt
        )
        canvas.drawLine(
            x1: cx + 95.0 * u * wmScale, y1: lineY, x2: cx + 215.0 * u * wmScale, y2: lineY,
            color: withAlpha(acc, 0.70 * wmA), width: 1.5 * u, cap: DashLineCap.butt
        )
    }
}

// MARK: - Custom Non-Pillar Nitro Overlay

public func drawNightRotorNitro(
    canvas: DashCanvas,
    ctx: NitroEffectContext
) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }

    let sp = ctx.screen
    let mode = nrResolveModeFromGear(ctx.s.vehicleGear)
    let accent = nrAccent(mode)
    let hi = lightenColor(accent, 0.55)
    let white = rgba(255.0, 255.0, 255.0)

    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let u = dMin(sx, sy)
    let musicMix = smoothstep(dClamp(ctx.reactiveFX.mediaMix, 0.0, 1.0))
    let baseCx = sp.leftInset + 512.0 * sx
    let musicCx = sp.leftInset + 626.0 * sx
    let dialCx = dLerp(baseCx, musicCx, musicMix)
    let dialCy = sp.topInset + 238.0 * sy
    let is600 = (wH / dMax(1.0, wW)) > 0.52
    let dialR = dLerp(is600 ? 248.0 : 215.0, 200.0, musicMix) * u

    let t = ctx.fx.effectTime
    let pulse = 0.62 + 0.38 * dSin(t * 16.0)

    canvas.save()
    canvas.clipOutKeepouts()

    // Top / bottom edge glow
    canvas.fillLinearGradient(
        rect: DashRect(x: sp.leftInset, y: sp.topInset, width: wW, height: 26.0 * sy),
        x1: sp.leftInset, y1: sp.topInset, x2: sp.leftInset, y2: sp.topInset + 26.0 * sy,
        colors: [withAlpha(accent, 0.35 * mix * (0.7 + 0.3 * pulse)), withAlpha(accent, 0.0)],
        locations: [0.0, 1.0]
    )
    canvas.fillLinearGradient(
        rect: DashRect(x: sp.leftInset, y: sp.topInset + wH - 26.0 * sy, width: wW, height: 26.0 * sy),
        x1: sp.leftInset, y1: sp.topInset + wH - 26.0 * sy, x2: sp.leftInset, y2: sp.topInset + wH,
        colors: [withAlpha(accent, 0.0), withAlpha(accent, 0.35 * mix * (0.7 + 0.3 * pulse))],
        locations: [0.0, 1.0]
    )

    // Bezel pulse ring (aligned to the dial bezel)
    let bezR = dialR * 0.9535
    canvas.drawArc(
        cx: dialCx, cy: dialCy, radius: bezR, startDeg: 0.0, endDeg: 360.0,
        color: withAlpha(accent, 0.22 * mix * pulse), lineWidth: 9.0 * u, cap: DashLineCap.butt
    )
    canvas.drawArc(
        cx: dialCx, cy: dialCy, radius: bezR, startDeg: 0.0, endDeg: 360.0,
        color: withAlpha(mixColor(accent, white, 0.30), 0.90 * mix * pulse), lineWidth: 2.6 * u, cap: DashLineCap.butt
    )

    // Speed streaks flying outward from the dial
    for i in 0..<16 {
        let left = i % 2 == 0
        let seed = dRem(toDouble(i) * 0.6180339, 1.0)
        let y = sp.topInset + (24.0 + seed * 432.0) * sy
        let spd = 0.55 + toDouble((i * 7) % 5) * 0.16
        let ph = dRem(t * spd + seed * 3.1, 1.0)
        let len = (70.0 + toDouble((i * 37) % 90)) * sx
        let travel = 420.0 * sx
        let a = dSin(ph * nrPi) * 0.5 * mix * (0.55 + 0.45 * pulse)
        if a > 0.01 {
            let col = withAlpha(mixColor(accent, white, 0.45), a)
            let lw = 1.4 + toDouble(i % 3) * 0.5
            if left {
                let head = dialCx - dialR - 20.0 * sx - ph * travel
                canvas.drawLine(x1: head, y1: y, x2: head - len, y2: y, color: col, width: lw, cap: DashLineCap.round)
            } else {
                let head = dialCx + dialR + 20.0 * sx + ph * travel
                canvas.drawLine(x1: head, y1: y, x2: head + len, y2: y, color: col, width: lw, cap: DashLineCap.round)
            }
        }
    }

    // Expanding shock rings
    for j in 0..<2 {
        let ph = dRem(t * 0.9 + toDouble(j) * 0.5, 1.0)
        let rr = dialR + ph * 85.0 * u
        canvas.drawArc(
            cx: dialCx, cy: dialCy, radius: rr, startDeg: 0.0, endDeg: 360.0,
            color: withAlpha(accent, (1.0 - ph) * 0.45 * mix),
            lineWidth: 2.2 * (1.0 - ph) + 0.4, cap: DashLineCap.butt
        )
    }

    // Ignition flash
    let ig = dClamp(ctx.fx.ignitionFlash, 0.0, 1.0)
    if ig > 0.01 {
        canvas.fillLinearGradient(
            rect: DashRect(x: sp.leftInset, y: sp.topInset, width: wW, height: wH),
            x1: sp.leftInset, y1: sp.topInset, x2: sp.leftInset, y2: sp.topInset + wH,
            colors: [withAlpha(hi, 0.10 * ig * mix), withAlpha(accent, 0.04 * ig * mix)],
            locations: [0.0, 1.0]
        )
    }

    canvas.restore()
}
