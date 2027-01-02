// Copyright (c) 2026 RideSafe Wayne & ZEE5Dash Contributors
// ZEEHO LYRIC v2.0 — Split-Stage Left Album/Track Info & Right Editorial Lyrics Cluster for ZEEHO AE5i (1024x480)
// Modes: ASSIST / ECO / STREET / ZEEHO SPORT · Pure #050608 Obsidian · Non-Pillar Nitro

import Foundation

// @ninebot-theme
// id: zeeho_lyric
// name: ZEEHO LYRIC
// shortTag: ZEEHO LYRIC
// subtitle: 左封面歌曲信息 · 右大字歌词 · 四档映射 · 纯黑零泛光
// author: RideSafe Wayne & ZEE5Dash
// appearance: dark
// brands: all
// screens: all
// tags: minimal, music, gear
// entry: drawZeehoLyricTheme
// nitroEntry: drawZeehoLyricNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let zlPalette = DashThemePalette(
    isDark: true,
    bgPrimary: rgba(5.0, 6.0, 8.0),
    surfaceFill: rgba(11.0, 14.0, 20.0),
    surfaceStroke: rgba(148.0, 168.0, 194.0, 0.22),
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

// MARK: - 4-Gear Mode Resolution & Per-Mode 5-Tier Power Spectrum

private func zlResolveMode(_ ctx: DashThemeContext) -> Int {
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

private func zlModeName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 3 { return "STREET" }
    if mode == 4 { return "ZEEHO SPORT" }
    if mode == -1 { return "REVERSE" }
    return "HOLD"
}

private func zlModeAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 { return rgba(56.0, 178.0, 255.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(47.0, 214.0, 158.0) }
    if mode == 3 { return rgba(255.0, 176.0, 46.0) }
    if mode == 4 { return rgba(255.0, 42.0, 54.0) }
    if mode == -1 { return rgba(255.0, 112.0, 24.0) }
    return rgba(154.0, 166.0, 182.0)
}

private func zlModePowerColor(_ kw: Double, _ mode: Int) -> DashColor {
    if kw < 0.0 {
        return rgba(47.0, 224.0, 160.0)
    }
    if mode == 1 || mode == 0 {
        return mixColor(rgba(154.0, 166.0, 182.0), rgba(212.0, 222.0, 236.0), dClamp(kw / 3.5, 0.0, 1.0))
    }
    if mode == 2 {
        if kw <= 1.6 { return mixColor(rgba(31.0, 168.0, 122.0), rgba(47.0, 214.0, 158.0), kw / 1.6) }
        if kw <= 3.2 { return mixColor(rgba(47.0, 214.0, 158.0), rgba(88.0, 234.0, 196.0), (kw - 1.6) / 1.6) }
        if kw <= 4.8 { return mixColor(rgba(88.0, 234.0, 196.0), rgba(255.0, 190.0, 52.0), (kw - 3.2) / 1.6) }
        if kw <= 6.4 { return mixColor(rgba(255.0, 190.0, 52.0), rgba(255.0, 96.0, 38.0), (kw - 4.8) / 1.6) }
        return mixColor(rgba(255.0, 96.0, 38.0), rgba(255.0, 30.0, 58.0), dClamp((kw - 6.4) / 1.6, 0.0, 1.0))
    }
    if mode == 4 {
        if kw <= 1.6 { return mixColor(rgba(164.0, 24.0, 36.0), rgba(220.0, 24.0, 42.0), kw / 1.6) }
        if kw <= 3.2 { return mixColor(rgba(220.0, 24.0, 42.0), rgba(255.0, 42.0, 54.0), (kw - 1.6) / 1.6) }
        if kw <= 4.8 { return mixColor(rgba(255.0, 42.0, 54.0), rgba(255.0, 106.0, 74.0), (kw - 3.2) / 1.6) }
        if kw <= 6.4 { return mixColor(rgba(255.0, 106.0, 74.0), rgba(255.0, 192.0, 160.0), (kw - 4.8) / 1.6) }
        return mixColor(rgba(255.0, 192.0, 160.0), rgba(255.0, 244.0, 246.0), dClamp((kw - 6.4) / 1.6, 0.0, 1.0))
    }
    // STREET / default
    if kw <= 1.6 { return mixColor(rgba(154.0, 106.0, 26.0), rgba(216.0, 146.0, 32.0), kw / 1.6) }
    if kw <= 3.2 { return mixColor(rgba(216.0, 146.0, 32.0), rgba(255.0, 176.0, 46.0), (kw - 1.6) / 1.6) }
    if kw <= 4.8 { return mixColor(rgba(255.0, 176.0, 46.0), rgba(255.0, 110.0, 32.0), (kw - 3.2) / 1.6) }
    if kw <= 6.4 { return mixColor(rgba(255.0, 110.0, 32.0), rgba(255.0, 42.0, 58.0), (kw - 4.8) / 1.6) }
    return mixColor(rgba(255.0, 42.0, 58.0), rgba(255.0, 224.0, 200.0), dClamp((kw - 6.4) / 1.6, 0.0, 1.0))
}

private func zlNitroColor(_ scheme: NitroColorScheme, _ phase: Double) -> DashColor {
    if scheme.isPrism {
        return nitroPrismColor(hueTurn: dRem(phase * 0.28, 1.0), sat: 0.90, bri: 1.0)
    }
    return scheme.speedGlow
}

private func zlFmtTimeSec(_ sec: Double) -> String {
    let total = iMax(0, roundInt(sec))
    let mm = total / 60
    let ss = total - mm * 60
    let sStr = ss < 10 ? "0\(ss)" : "\(ss)"
    return "\(mm):\(sStr)"
}

// MARK: - Main Theme Entry

public func drawZeehoLyricTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(
        themeKey: "zeeho_lyric",
        canvas: canvas,
        state: reactiveFX,
        powerFX: powerFX,
        s: s
    )
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let m = ctx.metrics
    let sp = ctx.screen
    let work = stage.workRect

    let mode = zlResolveMode(ctx)
    let isSport = mode == 4
    let modeAccent = zlModeAccent(mode)

    let hasPower = ctx.signals.hasPower
    let rawWatts = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let activeWatts = hasPower ? rawWatts : 0.0
    let smoothWatts = hasPower
        ? ctx.fx.powerDialWattsSmooth + (activeWatts - ctx.fx.powerDialWattsSmooth) * 0.4
        : 0.0
    let powerKw = dClamp(smoothWatts / 1000.0, -1.5, 8.0)

    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let noMusicMix = 1.0 - musicMix

    // Power bar hides cleanly when parked at 0 km/h
    let easedSpeedKmh = ctx.fx.speedFrac * dMax(25.0, s.maxScaleKmh)
    var awakePower = dClamp(easedSpeedKmh / 2.2, 0.0, 1.0)
    awakePower = dMax(awakePower, dClamp((ctx.fx.loadOutFrac + ctx.fx.loadRegenFrac) * 3.0, 0.0, 1.0))
    awakePower = dMax(awakePower, dClamp(ctx.fx.nitroMix, 0.0, 1.0))
    let barAlpha = smoothstep(awakePower)

    // Pure pitch-black #050608 obsidian backdrop (zero gradient fog)
    canvas.fillRect(
        rect: DashRect(x: 0.0, y: 0.0, width: sp.width, height: sp.height),
        color: zlPalette.bgPrimary
    )

    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()

    // 1. Music Split Stage (Top Compact HUD + Left Album/Song Card + Right Editorial Lyrics)
    if musicMix > 0.02 {
        drawZlMusicHeader(
            canvas: canvas, work: work, m: m, ctx: ctx,
            mode: mode, modeAccent: modeAccent, isSport: isSport,
            hasPower: hasPower, smoothWatts: smoothWatts, powerKw: powerKw,
            barAlpha: barAlpha, alpha: musicMix
        )
        drawZlLeftSongPanel(
            canvas: canvas, work: work, m: m, ctx: ctx,
            mode: mode, modeAccent: modeAccent, alpha: musicMix
        )
        drawZlRightLyricStage(
            canvas: canvas, work: work, m: m, ctx: ctx,
            mode: mode, modeAccent: modeAccent, isSport: isSport, alpha: musicMix
        )
    }

    // 2. No-Music Clean Minimal Cluster Fallback
    if noMusicMix > 0.02 {
        drawZlIdleCluster(
            canvas: canvas, work: work, m: m, ctx: ctx,
            mode: mode, modeAccent: modeAccent, isSport: isSport,
            hasPower: hasPower, smoothWatts: smoothWatts, powerKw: powerKw,
            barAlpha: barAlpha, alpha: noMusicMix
        )
    }

    // 3. Crisp Gear-Change Vertical Laser Sweep (skip quiet walk gear 1)
    let shiftElapsed = ctx.fx.gearShiftElapsedSec
    if ctx.effectiveGear.hasData && mode != 1 && shiftElapsed >= 0.0 && shiftElapsed < 0.58 {
        let p = smoothstep(dClamp(shiftElapsed / 0.58, 0.0, 1.0))
        let sweepX = dLerp(work.minX - mWx(m, 20.0), work.maxX + mWx(m, 20.0), p)
        let sweepA = (1.0 - p) * 0.90
        canvas.fillRect(
            rect: DashRect(x: sweepX, y: work.minY, width: mLine(m, 2.2), height: work.height),
            color: withAlpha(modeAccent, sweepA)
        )
    }

    canvas.restore()
}

// MARK: - Top Compact Telemetry Header (Music Mode)

private func drawZlMusicHeader(
    canvas: DashCanvas,
    work: DashRect,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    mode: Int,
    modeAccent: DashColor,
    isSport: Bool,
    hasPower: Bool,
    smoothWatts: Double,
    powerKw: Double,
    barAlpha: Double,
    alpha: Double
) {
    let s = ctx.s
    let padX = mWx(m, 34.0)
    let headerDivY = work.minY + mHy(m, 78.0)

    // Left: Crisp Speed Numerals + KM/H
    let speedText = dashboardSpeedText(s)
    let sx = work.minX + padX
    let sy = work.minY + mHy(m, 44.0)
    let speedPt = mSp(m, 58.0)
    canvas.drawGradientText(
        text: speedText,
        x: sx, y: sy,
        size: speedPt,
        colors: [
            rgba(255.0, 255.0, 255.0, alpha),
            withAlpha(mixColor(modeAccent, rgba(255.0, 255.0, 255.0), 0.45), alpha),
            withAlpha(modeAccent, alpha)
        ],
        glowColor: withAlpha(modeAccent, 0.45 * alpha),
        skew: isSport ? 0.14 : 0.0,
        align: DashTextAlign.left,
        kern: 0.0,
        horizontal: false
    )
    let estNumW = toDouble(strLen(speedText)) * speedPt * 0.62
    canvas.drawText(
        text: "KM/H",
        x: sx + estNumW + mWx(m, 8.0), y: sy + mHy(m, 10.0),
        size: mSp(m, 14.0), weight: DashFontWeight.bold,
        color: withAlpha(modeAccent, 0.88 * alpha),
        align: DashTextAlign.left, kern: 2.2
    )

    // Center: Compact Horizontal Segmented Power Bar (-1.5 .. 8.0 kW)
    let pwrA = barAlpha * alpha
    if pwrA > 0.02 {
        let bx = work.minX + mWx(m, 254.0)
        let bw = mWx(m, 380.0)
        let by = work.minY + mHy(m, 42.0)
        let bh = mHy(m, 10.0)

        let hdr = !hasPower ? "POWER" : (smoothWatts < -40.0 ? "REGEN" : "OUTPUT")
        canvas.drawText(
            text: hdr,
            x: bx, y: by - mHy(m, 16.0),
            size: mSp(m, 11.0), weight: DashFontWeight.bold,
            color: rgba(188.0, 199.0, 214.0, 0.56 * pwrA),
            align: DashTextAlign.left, kern: 2.0
        )
        var pwrLabel = "\(roundInt(dAbs(smoothWatts))) W"
        if hasPower {
            if let v = ctx.battery.voltageVolts {
                if v >= 10.0 {
                    pwrLabel = "\(pwrLabel)  ·  \(fmt1(smoothWatts / v)) A"
                }
            }
        }
        canvas.drawText(
            text: pwrLabel,
            x: bx + bw, y: by - mHy(m, 16.0),
            size: mSp(m, 13.5), weight: DashFontWeight.bold,
            color: withAlpha(powerKw < -0.04 ? zlPalette.accentRegen : modeAccent, pwrA),
            align: DashTextAlign.right, monoDigits: true, kern: 0.6
        )

        let segCount = isSport ? 32 : 44
        let gap = isSport ? mWx(m, 2.6) : mWx(m, 1.2)
        let cellW = bw / toDouble(segCount)
        let fillW = dMax(1.2, cellW - gap)
        for i in 0..<segCount {
            let segKw = -1.5 + 9.5 * (toDouble(i) + 0.5) / toDouble(segCount)
            let isLit = powerKw >= 0.0 ? (segKw >= 0.0 && segKw <= powerKw) : (segKw < 0.0 && segKw >= powerKw)
            let col = zlModePowerColor(segKw, mode)
            canvas.fillRect(
                rect: DashRect(x: bx + toDouble(i) * cellW, y: by, width: fillW, height: bh),
                color: withAlpha(col, (isLit ? 0.96 : 0.16) * pwrA)
            )
        }

        let marks: [Double] = [-1.5, 0.0, 4.0, 8.0]
        for i in 0..<4 {
            let mk = marks[i]
            let mx = bx + bw * ((mk + 1.5) / 9.5)
            let lbl = i == 0 ? "-1.5" : "\(roundInt(mk))"
            let lblCol = i == 0
                ? withAlpha(zlPalette.accentRegen, pwrA)
                : (mk == 0.0 ? rgba(255.0, 255.0, 255.0, pwrA) : rgba(200.0, 210.0, 224.0, 0.62 * pwrA))
            canvas.drawText(
                text: lbl,
                x: mx, y: by + bh + mHy(m, 12.0),
                size: mSp(m, 11.0), weight: DashFontWeight.bold,
                color: lblCol, align: DashTextAlign.center, monoDigits: true
            )
        }
    }

    // Right: Frameless ALL-CAPS Mode Name + Battery Strip
    let rx = work.maxX - padX
    canvas.drawText(
        text: zlModeName(mode),
        x: rx, y: work.minY + mHy(m, 30.0),
        size: mSp(m, 22.0), weight: DashFontWeight.heavy,
        color: withAlpha(modeAccent, alpha),
        align: DashTextAlign.right,
        skew: isSport ? 0.14 : (mode == 3 ? 0.08 : 0.0),
        kern: mode == 1 ? 2.2 : 3.4
    )

    var batLine = ""
    if ctx.battery.hasData {
        batLine = ctx.battery.percentText
        if let vt = ctx.battery.voltageText {
            batLine = "\(batLine)  ·  \(vt)"
        }
        if let rng = s.vehicleRangeKm {
            batLine = "\(batLine)  ·  RNG \(fmt0(rng)) KM"
        }
    } else {
        batLine = "TRIP \(fmt1(s.displayedTripDistanceKm)) KM"
    }
    canvas.drawText(
        text: batLine,
        x: rx, y: work.minY + mHy(m, 58.0),
        size: mSp(m, 14.5), weight: DashFontWeight.bold,
        color: rgba(212.0, 222.0, 234.0, 0.78 * alpha),
        align: DashTextAlign.right, monoDigits: true, kern: 0.7
    )

    // Subtle Full-Width Header Hairline
    canvas.fillRect(
        rect: DashRect(x: work.minX + padX, y: headerDivY, width: work.width - padX * 2.0, height: mLine(m, 1.0)),
        color: rgba(148.0, 168.0, 194.0, 0.16 * alpha)
    )
}

// MARK: - Left Panel: Large Album Cover + Song Info + Progress

private func drawZlLeftSongPanel(
    canvas: DashCanvas,
    work: DashRect,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    mode: Int,
    modeAccent: DashColor,
    alpha: Double
) {
    let s = ctx.s
    let cardX = work.minX + mWx(m, 34.0)
    let cardY = work.minY + mHy(m, 94.0)
    let cardW = mWx(m, 380.0)
    let cardH = work.maxY - mHy(m, 22.0) - cardY
    let cardRect = DashRect(x: cardX, y: cardY, width: cardW, height: cardH)

    canvas.drawSolidCard(
        rect: cardRect,
        fill: rgba(11.0, 14.0, 20.0, 0.94 * alpha),
        stroke: withAlpha(mode == 1 ? rgba(148.0, 168.0, 194.0) : modeAccent, (mode == 1 ? 0.16 : 0.24) * alpha),
        radius: mPx(m, 18.0)
    )

    let innerPad = mWx(m, 22.0)
    let artSize = mPx(m, 152.0)
    let artX = cardX + innerPad
    let artY = cardY + mHy(m, 22.0)

    if s.mediaHasArt {
        canvas.drawImage(
            name: "__media_album_art",
            cx: artX + artSize * 0.5,
            cy: artY + artSize * 0.5,
            width: artSize,
            height: artSize,
            alpha: alpha
        )
    } else {
        canvas.drawSolidCard(
            rect: DashRect(x: artX, y: artY, width: artSize, height: artSize),
            fill: rgba(18.0, 22.0, 30.0, alpha),
            stroke: withAlpha(modeAccent, 0.42 * alpha),
            radius: mPx(m, 14.0)
        )
        canvas.drawArc(
            cx: artX + artSize * 0.5,
            cy: artY + artSize * 0.5,
            radius: artSize * 0.34,
            startDeg: 0.0,
            endDeg: 360.0,
            color: rgba(255.0, 255.0, 255.0, 0.14 * alpha),
            lineWidth: mLine(m, 2.0),
            cap: DashLineCap.butt
        )
        canvas.fillCircle(
            cx: artX + artSize * 0.5,
            cy: artY + artSize * 0.5,
            radius: mPx(m, 12.0),
            color: withAlpha(modeAccent, 0.88 * alpha)
        )
    }

    // Right of Album Art: NOW PLAYING tag, 4 dynamic EQ bars, and playback clock
    let metaX = artX + artSize + mWx(m, 18.0)
    canvas.drawText(
        text: "NOW PLAYING",
        x: metaX, y: artY + mHy(m, 20.0),
        size: mSp(m, 11.5), weight: DashFontWeight.heavy,
        color: withAlpha(modeAccent, 0.94 * alpha),
        align: DashTextAlign.left, kern: 2.0
    )

    let eqBaseY = artY + mHy(m, 64.0)
    for i in 0..<4 {
        let phase = ctx.fx.mediaLyricElapsedSec * (4.2 + toDouble(i) * 1.1) + toDouble(i) * 1.4
        let frac = 0.28 + 0.72 * (0.5 + 0.5 * dSin(phase))
        let h = mHy(m, 24.0) * frac
        canvas.fillRect(
            rect: DashRect(
                x: metaX + toDouble(i) * mWx(m, 9.0),
                y: eqBaseY - h,
                width: mWx(m, 4.5),
                height: h
            ),
            color: withAlpha(modeAccent, 0.86 * alpha)
        )
    }

    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    if s.mediaDurationSec > 0.5 {
        let elapsedSec = s.mediaDurationSec * prog
        canvas.drawText(
            text: zlFmtTimeSec(elapsedSec),
            x: metaX, y: artY + mHy(m, 108.0),
            size: mSp(m, 26.0), weight: DashFontWeight.bold,
            color: rgba(246.0, 249.0, 255.0, 0.96 * alpha),
            align: DashTextAlign.left, monoDigits: true, kern: 0.8
        )
        canvas.drawText(
            text: "/ \(zlFmtTimeSec(s.mediaDurationSec))",
            x: metaX, y: artY + mHy(m, 136.0),
            size: mSp(m, 14.5), weight: DashFontWeight.medium,
            color: rgba(154.0, 166.0, 182.0, 0.76 * alpha),
            align: DashTextAlign.left, monoDigits: true, kern: 0.6
        )
    } else {
        canvas.drawText(
            text: "LIVE",
            x: metaX, y: artY + mHy(m, 108.0),
            size: mSp(m, 22.0), weight: DashFontWeight.bold,
            color: rgba(246.0, 249.0, 255.0, 0.92 * alpha),
            align: DashTextAlign.left, kern: 1.6
        )
        canvas.drawText(
            text: "BT AUDIO",
            x: metaX, y: artY + mHy(m, 134.0),
            size: mSp(m, 13.0), weight: DashFontWeight.medium,
            color: rgba(154.0, 166.0, 182.0, 0.72 * alpha),
            align: DashTextAlign.left, kern: 1.4
        )
    }

    // Track / Album Title & Artist below Album Art
    let trackLabel = strLen(s.mediaAlbum) > 0
        ? s.mediaAlbum
        : (strLen(s.mediaArtist) > 0 ? s.mediaArtist : "ZEEHO AUDIO")
    let artistLabel = strLen(s.mediaAlbum) > 0 && strLen(s.mediaArtist) > 0
        ? s.mediaArtist
        : "BLUETOOTH LYRIC"

    let tLine0 = strWrapLine(trackLabel, 26, 0)
    let tLine1 = strWrapLine(trackLabel, 26, 1)
    let hasTwoTrackLines = strLen(tLine1) > 0
    let titleY = artY + artSize + mHy(m, 34.0)

    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(
        text: tLine0,
        x: artX, y: titleY,
        size: mSp(m, 23.5), weight: DashFontWeight.bold,
        color: rgba(246.0, 249.0, 255.0, alpha),
        align: DashTextAlign.left
    )
    if hasTwoTrackLines {
        canvas.drawText(
            text: tLine1,
            x: artX, y: titleY + mHy(m, 30.0),
            size: mSp(m, 22.0), weight: DashFontWeight.bold,
            color: rgba(232.0, 238.0, 248.0, 0.92 * alpha),
            align: DashTextAlign.left
        )
    }
    let artistY = titleY + (hasTwoTrackLines ? mHy(m, 64.0) : mHy(m, 38.0))
    canvas.drawText(
        text: strWrapLine(artistLabel, 32, 0),
        x: artX, y: artistY,
        size: mSp(m, 17.5), weight: DashFontWeight.medium,
        color: rgba(188.0, 199.0, 214.0, 0.84 * alpha),
        align: DashTextAlign.left
    )
    canvas.setFontDesign(design: DashFontDesign.mecha)

    // Bottom Progress Rail inside Left Card
    let railW = cardW - innerPad * 2.0
    let railY = cardRect.maxY - mHy(m, 26.0)
    let railH = mHy(m, 4.0)
    canvas.fillRect(
        rect: DashRect(x: artX, y: railY, width: railW, height: railH),
        color: rgba(255.0, 255.0, 255.0, 0.12 * alpha)
    )
    if prog > 0.005 {
        let fillW = railW * prog
        canvas.fillRect(
            rect: DashRect(x: artX, y: railY, width: fillW, height: railH),
            color: withAlpha(modeAccent, 0.94 * alpha)
        )
        canvas.fillCircle(
            cx: artX + fillW,
            cy: railY + railH * 0.5,
            radius: mPx(m, 4.5),
            color: rgba(255.0, 255.0, 255.0, alpha)
        )
    }
}

// MARK: - Right Panel: Editorial High-Legibility Lyrics Stage (No Floating Zoom)

private func drawZlRightLyricStage(
    canvas: DashCanvas,
    work: DashRect,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    mode: Int,
    modeAccent: DashColor,
    isSport: Bool,
    alpha: Double
) {
    let curRaw = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : ctx.s.mediaTitle
    let prevRaw = ctx.fx.previousMediaTitle
    let lt = dClamp(ctx.fx.mediaLyricElapsedSec, 0.0, 20.0)
    let enterK = smoothstep(dClamp(lt / 0.26, 0.0, 1.0))

    let stageX = work.minX + mWx(m, 444.0)
    let textX = stageX + mWx(m, 22.0)

    canvas.setFontDesign(design: DashFontDesign.standard)

    // 1. Previous Lyric Line (upper subtle slot)
    if strLen(prevRaw) > 0 {
        let prevLine = strWrapLine(prevRaw, 38, 0)
        if strLen(prevLine) > 0 {
            let prevY = work.minY + mHy(m, 148.0) - enterK * mHy(m, 8.0)
            canvas.drawText(
                text: prevLine,
                x: textX, y: prevY,
                size: mSp(m, 22.5), weight: DashFontWeight.medium,
                color: rgba(188.0, 199.0, 214.0, 0.34 * alpha),
                align: DashTextAlign.left
            )
        }
    }

    // 2. Active Lyric Block (up to 3 crisp wrapped lines, left-aligned)
    let displayText = strLen(curRaw) > 0 ? curRaw : "等待蓝牙歌词…"
    let hasLyric = strLen(curRaw) > 0
    let maxUnits = isSport ? 22 : 24
    let line0 = strWrapLine(displayText, maxUnits, 0)
    let line1 = strWrapLine(displayText, maxUnits, 1)
    let line2 = strWrapLine(displayText, maxUnits, 2)
    let lineCount = strLen(line2) > 0 ? 3 : (strLen(line1) > 0 ? 2 : 1)

    let curSize = isSport
        ? mSp(m, 45.0)
        : (mode == 3 ? mSp(m, 43.0) : (mode == 2 ? mSp(m, 42.0) : mSp(m, 40.0)))
    let curWeight = isSport
        ? DashFontWeight.heavy
        : (mode == 3 || mode == 2 ? DashFontWeight.bold : DashFontWeight.semibold)
    let lineGap = curSize * 1.32

    let centerY = work.minY + mHy(m, 276.0)
    let blockHalfH = toDouble(lineCount - 1) * lineGap * 0.5
    let slideOffset = (1.0 - enterK) * mHy(m, 12.0)
    let baseY = centerY - blockHalfH + slideOffset
    let curA = alpha * (hasLyric ? dLerp(0.28, 1.0, enterK) : 0.44)

    let lyricColor = !hasLyric
        ? rgba(164.0, 176.0, 192.0)
        : (mode == 2
            ? mixColor(rgba(255.0, 255.0, 255.0), modeAccent, 0.16)
            : (mode == 1 ? rgba(226.0, 233.0, 244.0) : rgba(252.0, 253.0, 255.0)))

    // Left vertical accent marker beside active lyric block
    let barTop = baseY - curSize * 0.46
    let barH = toDouble(lineCount - 1) * lineGap + curSize * 0.96
    canvas.fillRect(
        rect: DashRect(x: stageX, y: barTop, width: mWx(m, isSport ? 4.5 : 3.5), height: barH),
        color: withAlpha(modeAccent, (mode == 1 ? 0.56 : 0.94) * curA)
    )
    if isSport {
        canvas.fillRect(
            rect: DashRect(x: stageX + mWx(m, 7.0), y: barTop + mHy(m, 4.0), width: mWx(m, 1.6), height: dMax(4.0, barH - mHy(m, 8.0))),
            color: withAlpha(modeAccent, 0.45 * curA)
        )
    }

    if strLen(line0) > 0 {
        canvas.drawText(
            text: line0,
            x: textX, y: baseY,
            size: curSize, weight: curWeight,
            color: withAlpha(lyricColor, curA),
            align: DashTextAlign.left
        )
    }
    if lineCount >= 2 {
        canvas.drawText(
            text: line1,
            x: textX, y: baseY + lineGap,
            size: curSize, weight: curWeight,
            color: withAlpha(lyricColor, curA),
            align: DashTextAlign.left
        )
    }
    if lineCount >= 3 {
        canvas.drawText(
            text: line2,
            x: textX, y: baseY + lineGap * 2.0,
            size: curSize, weight: curWeight,
            color: withAlpha(lyricColor, curA),
            align: DashTextAlign.left
        )
    }

    // Dynamic underline sweep beneath active lyric in STREET / ZEEHO SPORT
    if hasLyric && (mode == 3 || isSport) {
        let sweepY = baseY + toDouble(lineCount - 1) * lineGap + curSize * 0.68
        let sweepFrac = smoothstep(dClamp(lt / 2.6, 0.0, 1.0))
        let maxW = mWx(m, isSport ? 320.0 : 240.0)
        let sweepW = dLerp(mWx(m, 28.0), maxW, sweepFrac)
        canvas.fillRect(
            rect: DashRect(x: textX, y: sweepY, width: maxW, height: mLine(m, 2.0)),
            color: rgba(255.0, 255.0, 255.0, 0.08 * curA)
        )
        canvas.fillRect(
            rect: DashRect(x: textX, y: sweepY, width: sweepW, height: mLine(m, 2.5)),
            color: withAlpha(modeAccent, 0.92 * curA)
        )
    }

    canvas.setFontDesign(design: DashFontDesign.mecha)
}

// MARK: - No-Music Clean Minimal Cluster Fallback

private func drawZlIdleCluster(
    canvas: DashCanvas,
    work: DashRect,
    m: DashScaleMetrics,
    ctx: DashThemeContext,
    mode: Int,
    modeAccent: DashColor,
    isSport: Bool,
    hasPower: Bool,
    smoothWatts: Double,
    powerKw: Double,
    barAlpha: Double,
    alpha: Double
) {
    let s = ctx.s
    let padX = mWx(m, 34.0)
    let topY = work.minY + mHy(m, 24.0)

    // Top-left Clock
    canvas.drawText(
        text: snapshotClockText(s),
        x: work.minX + padX, y: topY + mHy(m, 22.0),
        size: mSp(m, 28.0), weight: DashFontWeight.heavy,
        color: rgba(236.0, 242.0, 250.0, 0.90 * alpha),
        align: DashTextAlign.left, monoDigits: true, kern: 1.2
    )

    // Top-right Mode & Battery
    let rx = work.maxX - padX
    canvas.drawText(
        text: zlModeName(mode),
        x: rx, y: topY + mHy(m, 20.0),
        size: mSp(m, 23.0), weight: DashFontWeight.heavy,
        color: withAlpha(modeAccent, alpha),
        align: DashTextAlign.right,
        skew: isSport ? 0.14 : (mode == 3 ? 0.08 : 0.0),
        kern: mode == 1 ? 2.2 : 3.6
    )
    var batLine = ""
    if ctx.battery.hasData {
        batLine = ctx.battery.percentText
        if let vt = ctx.battery.voltageText {
            batLine = "\(batLine)  ·  \(vt)"
        }
        if let rng = s.vehicleRangeKm {
            batLine = "\(batLine)  ·  RNG \(fmt0(rng)) KM"
        }
    } else {
        batLine = "TRIP \(fmt1(s.displayedTripDistanceKm)) KM"
    }
    canvas.drawText(
        text: batLine,
        x: rx, y: topY + mHy(m, 52.0),
        size: mSp(m, 16.0), weight: DashFontWeight.bold,
        color: rgba(212.0, 222.0, 234.0, 0.78 * alpha),
        align: DashTextAlign.right, monoDigits: true, kern: 0.8
    )

    // Centered Hero Speed
    let speedText = dashboardSpeedText(s)
    let sy = work.minY + work.height * 0.44
    let speedPt = mSp(m, 148.0)
    canvas.drawGradientText(
        text: speedText,
        x: work.midX, y: sy,
        size: speedPt,
        colors: [
            rgba(255.0, 255.0, 255.0, alpha),
            withAlpha(mixColor(modeAccent, rgba(255.0, 255.0, 255.0), 0.45), alpha),
            withAlpha(modeAccent, alpha)
        ],
        glowColor: withAlpha(modeAccent, 0.45 * alpha),
        skew: isSport ? 0.14 : 0.0,
        align: DashTextAlign.center,
        kern: 0.0,
        horizontal: false
    )
    canvas.drawText(
        text: "KM/H",
        x: work.midX, y: sy + speedPt * 0.56,
        size: mSp(m, 19.0), weight: DashFontWeight.bold,
        color: withAlpha(modeAccent, 0.85 * alpha),
        align: DashTextAlign.center, kern: 2.8
    )

    // Full-Width Bottom Power Bar
    let pwrA = barAlpha * alpha
    if pwrA > 0.02 {
        let bx = work.minX + mWx(m, 110.0)
        let bw = work.width - mWx(m, 220.0)
        let by = work.maxY - mHy(m, 72.0)
        let bh = mHy(m, 14.0)

        let hdr = !hasPower ? "POWER" : (smoothWatts < -40.0 ? "REGEN" : "OUTPUT")
        canvas.drawText(
            text: hdr,
            x: bx, y: by - mHy(m, 22.0),
            size: mSp(m, 11.5), weight: DashFontWeight.bold,
            color: rgba(188.0, 199.0, 214.0, 0.58 * pwrA),
            align: DashTextAlign.left, kern: 2.2
        )
        var pwrLabel = "\(roundInt(dAbs(smoothWatts))) W"
        if hasPower {
            if let v = ctx.battery.voltageVolts {
                if v >= 10.0 {
                    pwrLabel = "\(pwrLabel)  ·  \(fmt1(smoothWatts / v)) A"
                }
            }
        }
        canvas.drawText(
            text: pwrLabel,
            x: bx + bw, y: by - mHy(m, 22.0),
            size: mSp(m, 15.0), weight: DashFontWeight.bold,
            color: withAlpha(powerKw < -0.04 ? zlPalette.accentRegen : modeAccent, pwrA),
            align: DashTextAlign.right, monoDigits: true, kern: 0.8
        )

        let segCount = isSport ? 42 : 54
        let gap = isSport ? mWx(m, 2.8) : mWx(m, 1.3)
        let cellW = bw / toDouble(segCount)
        let fillW = dMax(1.2, cellW - gap)
        for i in 0..<segCount {
            let segKw = -1.5 + 9.5 * (toDouble(i) + 0.5) / toDouble(segCount)
            let isLit = powerKw >= 0.0 ? (segKw >= 0.0 && segKw <= powerKw) : (segKw < 0.0 && segKw >= powerKw)
            let col = zlModePowerColor(segKw, mode)
            canvas.fillRect(
                rect: DashRect(x: bx + toDouble(i) * cellW, y: by, width: fillW, height: bh),
                color: withAlpha(col, (isLit ? 0.98 : 0.16) * pwrA)
            )
        }

        let marks: [Double] = [-1.5, 0.0, 2.0, 4.0, 6.0, 8.0]
        for i in 0..<6 {
            let mk = marks[i]
            let mx = bx + bw * ((mk + 1.5) / 9.5)
            let tickCol = mk == 0.0 ? rgba(255.0, 255.0, 255.0, 0.92 * pwrA) : rgba(200.0, 210.0, 224.0, 0.42 * pwrA)
            canvas.fillRect(
                rect: DashRect(x: mx - 0.6, y: by - mHy(m, 5.0), width: 1.2, height: mHy(m, 5.0)),
                color: tickCol
            )
            let lbl = i == 0 ? "-1.5" : "\(roundInt(mk))"
            let lblCol = i == 0
                ? withAlpha(zlPalette.accentRegen, pwrA)
                : (mk == 0.0 ? rgba(255.0, 255.0, 255.0, pwrA) : rgba(200.0, 210.0, 224.0, 0.65 * pwrA))
            canvas.drawText(
                text: lbl,
                x: mx, y: by + bh + mHy(m, 15.0),
                size: mSp(m, 12.0), weight: DashFontWeight.bold,
                color: lblCol, align: DashTextAlign.center, monoDigits: true
            )
        }
    }
}

// MARK: - Dedicated Non-Pillar Nitro Boost Entry for ZEEHO LYRIC v2.0

public func drawZeehoLyricNitro(
    canvas: DashCanvas,
    ctx: NitroEffectContext
) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }

    let sp = ctx.screen
    let m = ctx.metrics
    let col = zlNitroColor(ctx.scheme, ctx.fx.effectTime)
    let hi = lightenColor(col, 0.60)

    canvas.save()
    canvas.clipOutKeepouts()

    // 1. Twin Horizontal Mach Framing Rails (aligned with header hairline & bottom edge — zero vertical side pillars!)
    let topRailY = sp.topInset + mHy(m, 78.0)
    let botRailY = sp.height - sp.bottomInset - mHy(m, 10.0)
    let railW = sp.width * 0.92 * mix
    let railX = (sp.width - railW) * 0.5
    canvas.fillRect(rect: DashRect(x: railX, y: topRailY, width: railW, height: mLine(m, 2.2)), color: withAlpha(col, 0.90 * mix))
    canvas.fillRect(rect: DashRect(x: railX, y: botRailY, width: railW, height: mLine(m, 2.2)), color: withAlpha(col, 0.90 * mix))

    // 2. Supersonic Horizontal Velocity Filaments skimming the top & bottom framing lanes
    let spanW = sp.width + 240.0
    for i in 0..<8 {
        let isTop = i % 2 == 0
        let y = isTop
            ? (topRailY + mHy(m, 6.0) + toDouble(i / 2) * mHy(m, 5.0))
            : (botRailY - mHy(m, 6.0) - toDouble(i / 2) * mHy(m, 5.0))
        let spd = 880.0 + toDouble(i % 4) * 260.0
        let xHead = dRem(ctx.fx.effectTime * spd + toDouble(i) * 197.0, spanW) - 120.0
        let len = 64.0 + toDouble(i % 3) * 42.0
        canvas.drawLine(
            x1: xHead - len, y1: y, x2: xHead, y2: y,
            color: i % 3 == 0 ? withAlpha(hi, 0.72 * mix) : withAlpha(col, 0.62 * mix),
            width: mLine(m, 1.6), cap: DashLineCap.butt
        )
    }

    // 3. Slim Top-Center NOS Tank Progress Accent
    let tankFrac = dClamp(ctx.s.nitro.levelPercent / 100.0, 0.0, 1.0)
    let tankW = mWx(m, 180.0)
    let tankX = sp.width * 0.5 - tankW * 0.5
    let tankY = sp.topInset + mHy(m, 10.0)
    canvas.fillRect(rect: DashRect(x: tankX, y: tankY, width: tankW, height: mLine(m, 3.0)), color: rgba(255.0, 255.0, 255.0, 0.16 * mix))
    if tankFrac > 0.01 {
        canvas.fillRect(rect: DashRect(x: tankX, y: tankY, width: tankW * tankFrac, height: mLine(m, 3.0)), color: withAlpha(hi, 0.96 * mix))
    }

    canvas.restore()
}
