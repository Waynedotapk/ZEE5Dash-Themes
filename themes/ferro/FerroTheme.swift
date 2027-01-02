// Copyright (c) 2026 Waynedotapk & ZEE5Dash Contributors (GPL-3.0-only)
// Liquid Ferro Spike v2.0 — Wayne feat. Gemini Neon · Dual-Physics Magnetic Ferrofluid Cluster (1024x480)
// 0 kW obsidian mirror -> +kW razor magnetic spikes -> regen cyan inward wave lobes + wide glass music stage

import Foundation

// @ninebot-theme
// id: ferro
// name: Liquid Ferro Spike
// shortTag: FERRO
// subtitle: Wayne feat. Gemini Neon · 功率/回收双物理液态磁流体 · 通透宽幅歌词 · 底部全宽遥测 · 七档换色
// author: Waynedotapk & Gemini Neon
// appearance: dark
// brands: all
// screens: all
// tags: material, ferrofluid, dark, gear, music
// entry: drawFerroTheme
// nitroEntry: drawFerroNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let fe2Pi: Double = 3.141592653589793
private let fe2Tau: Double = 6.283185307179586

private func fe2ModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func fe2GearAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 189.0, 248.0) }
    if mode == -1 { return rgba(255.0, 138.0, 36.0) }
    if mode == 1 { return rgba(203.0, 213.0, 225.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 36.0, 72.0) }
    return rgba(255.0, 184.0, 48.0)
}

private func fe2GearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func fe2GearShort(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUT" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "SPORT" }
    return "STREET"
}

private func fe2GearCode(_ mode: Int) -> String {
    if mode == -2 { return "GEAR P" }
    if mode == 0 { return "GEAR H" }
    if mode == 5 { return "GEAR N" }
    if mode == -1 { return "GEAR R" }
    if mode == 1 { return "GEAR 01" }
    if mode == 2 { return "GEAR 02" }
    if mode == 4 { return "GEAR S" }
    return "GEAR 03"
}

private func fe2LockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func fe2Frac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

private func fe2FmtMMSS(_ totalSec: Double) -> String {
    let sec = iMax(0, roundInt(totalSec))
    let m = sec / 60
    let r = sec - m * 60
    return "\(fmtInt2(m)):\(fmtInt2(r))"
}

private func fe2GlassCard(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fillA: Double, _ activeCol: DashColor, _ accent: DashColor, _ alpha: Double) {
    let p = DashPath()
    p.addRoundedRect(DashRect(x: x, y: y, width: w, height: h), r)
    canvas.fillPath(path: p, color: rgba(7.0, 9.0, 14.0, fillA * alpha))
    canvas.strokePath(path: p, color: withAlpha(activeCol, 0.38 * alpha), lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.round)
    canvas.fillRect(rect: DashRect(x: x + 14.0, y: y - 1.0, width: 52.0, height: 2.8), color: withAlpha(accent, 0.92 * alpha))
}

private func fe2CrispText(canvas: DashCanvas, _ text: String, _ x: Double, _ y: Double, _ size: Double, _ weight: DashFontWeight, _ color: DashColor, _ align: DashTextAlign, _ skew: Double, _ kern: Double, _ glow: DashColor) {
    canvas.drawText(text: text, x: x, y: y + 1.4, size: size, weight: weight, color: rgba(2.0, 3.0, 8.0, 0.82), align: align, skew: skew, kern: kern)
    canvas.drawText(text: text, x: x, y: y, size: size, weight: weight, color: color, align: align, glowColor: glow, skew: skew, kern: kern)
}

private func fe2DrawFerroCore(
    canvas: DashCanvas,
    _ cx: Double,
    _ cy: Double,
    _ baseR: Double,
    _ kw: Double,
    _ isRegen: Bool,
    _ isZero: Bool,
    _ activeCol: DashColor,
    _ musicMix: Double,
    _ t: Double,
    _ nm: Double
) {
    let pFrac = dClamp(dAbs(kw) / 6.0, 0.0, 1.0)

    // Magnetic field aura
    canvas.drawRadialGradient(
        cx: cx, cy: cy, radius: baseR * 2.15,
        colors: [withAlpha(activeCol, 0.28 + pFrac * 0.22 + nm * 0.16), withAlpha(activeCol, 0.08), rgba(0.0, 0.0, 0.0, 0.0)],
        locations: [0.0, 0.58, 1.0]
    )

    // Concentric magnetic field rings (inward absorption rings on regen, outward surge on drive!)
    var ri = 0
    while ri < 3 {
        let rawPh = fe2Frac(t * (isRegen ? 0.55 : (0.24 + pFrac * 0.55)) + toDouble(ri) * 0.33)
        let ph = isRegen ? (1.0 - rawPh) : rawPh
        let rad = baseR * (1.04 + ph * 0.82)
        let ra = (1.0 - ph) * (isZero ? 0.14 : 0.36)
        canvas.drawArc(cx: cx, cy: cy, radius: rad, startDeg: 0.0, endDeg: 360.0, color: withAlpha(activeCol, ra), lineWidth: 1.4, cap: DashLineCap.butt)
        ri = ri + 1
    }

    // Procedural 72-segment Magnetic Ferrofluid Blob
    let pts = 72
    let spikeAmp = isZero ? 3.5 : (isRegen ? (10.0 + pFrac * 18.0) : (10.0 + pFrac * 54.0 + nm * 22.0))
    let musicRip = 5.5 * musicMix
    let spinPhase = t * (isZero ? 0.75 : (isRegen ? -2.8 : (2.0 + pFrac * 4.6)))
    let blob = DashPath()
    var i = 0
    while i <= pts {
        let th = (toDouble(i) / toDouble(pts)) * fe2Tau
        let wave = dSin(th * 16.0 + spinPhase)
        var shaped = 0.0
        if isRegen {
            shaped = -dAbs(wave) * 0.65
        } else if wave > 0.0 {
            shaped = wave * wave
        }
        let mMod = musicRip * dSin(th * 6.0 - t * 4.2)
        let rad = baseR + shaped * spikeAmp + mMod
        let px = cx + dCos(th) * rad
        let py = cy + dSin(th) * rad
        if i == 0 { blob.moveTo(px, py) } else { blob.lineTo(px, py) }
        i = i + 1
    }
    blob.close()
    canvas.fillPath(path: blob, color: rgba(12.0, 15.0, 24.0, 0.96))
    canvas.strokePath(path: blob, color: activeCol, lineWidth: isZero ? 1.8 : 2.6, cap: DashLineCap.round, join: DashLineJoin.round)
    // Specular liquid-metal inner highlight
    canvas.drawRadialGradient(
        cx: cx - baseR * 0.28, cy: cy - baseR * 0.28, radius: baseR * 0.85,
        colors: [rgba(110.0, 128.0, 165.0, 0.36), rgba(14.0, 18.0, 28.0, 0.0)],
        locations: [0.0, 1.0]
    )
}

private func fe2DrawMusicCard(canvas: DashCanvas, _ ctx: DashThemeContext, _ s: TelemetrySnapshot, _ activeCol: DashColor, _ accent: DashColor, _ t: Double, _ alpha: Double) {
    if alpha <= 0.02 { return }
    let x = 26.0
    let y = 22.0
    let w = 552.0
    let h = 304.0
    let cyan = rgba(56.0, 189.0, 248.0)
    fe2GlassCard(canvas, x, y, w, h, 14.0, 0.34, activeCol, accent, alpha)

    let ax = x + 18.0
    let ay = y + 18.0
    let asz = 74.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: ax + asz * 0.5, cy: ay + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.fillLinearGradient(
            rect: DashRect(x: ax, y: ay, width: asz, height: asz),
            x1: ax, y1: ay, x2: ax + asz, y2: ay + asz,
            colors: [withAlpha(activeCol, 0.88 * alpha), withAlpha(cyan, 0.88 * alpha)],
            locations: [0.0, 1.0]
        )
        canvas.drawText(text: "FLUX", x: ax + asz * 0.5, y: ay + asz * 0.52, size: 16.0, weight: DashFontWeight.heavy, color: rgba(6.0, 8.0, 12.0, alpha), align: DashTextAlign.center)
    }

    canvas.setFontDesign(design: DashFontDesign.mecha)
    fe2CrispText(canvas, "NOW PLAYING · BLUETOOTH LYRIC", ax + asz + 16.0, ay + 12.0, 11.0, DashFontWeight.bold, withAlpha(cyan, alpha), DashTextAlign.left, 0.0, 1.6, rgba(0.0, 0.0, 0.0, 0.0))

    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let tLine = strWrapLine(titleRaw, 22, 0)
    let aLine = strWrapLine(s.mediaArtist, 28, 0)
    if strLen(tLine) > 0 {
        fe2CrispText(canvas, tLine, ax + asz + 16.0, ay + 38.0, 21.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }
    if strLen(aLine) > 0 {
        fe2CrispText(canvas, aLine, ax + asz + 16.0, ay + 63.0, 14.0, DashFontWeight.medium, rgba(212.0, 224.0, 240.0, 0.90 * alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }

    var ei = 0
    while ei < 6 {
        let eh = 7.0 + 20.0 * dAbs(dSin(t * 2.8 + toDouble(ei) * 0.9))
        canvas.fillRect(rect: DashRect(x: x + w - 80.0 + toDouble(ei) * 11.0, y: ay + 58.0 - eh, width: 6.0, height: eh), color: ei % 2 == 0 ? withAlpha(cyan, 0.88 * alpha) : withAlpha(activeCol, 0.88 * alpha))
        ei = ei + 1
    }
    canvas.fillRect(rect: DashRect(x: x + 18.0, y: y + 108.0, width: w - 36.0, height: 1.2), color: rgba(255.0, 255.0, 255.0, 0.14 * alpha))

    let prev = ctx.fx.previousMediaTitle
    if strLen(prev) > 0 {
        fe2CrispText(canvas, strWrapLine(prev, 34, 0), x + 20.0, y + 140.0, 14.5, DashFontWeight.medium, rgba(190.0, 206.0, 228.0, 0.78 * alpha), DashTextAlign.left, 0.0, 0.3, rgba(0.0, 0.0, 0.0, 0.0))
    }
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let fade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.38, 0.0, 1.0))
    let dy = (1.0 - fade) * 10.0
    let la = alpha * (0.25 + 0.75 * fade)
    let l0 = strWrapLine(lyric, 24, 0)
    let l1 = strWrapLine(lyric, 24, 1)
    if strLen(l0) > 0 {
        fe2CrispText(canvas, l0, x + 20.0, y + 190.0 + dy, 31.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, la), DashTextAlign.left, 0.0, 0.4, withAlpha(cyan, 0.55 * la))
    }
    if strLen(l1) > 0 {
        fe2CrispText(canvas, l1, x + 20.0, y + 234.0 + dy, 31.0, DashFontWeight.heavy, rgba(255.0, 255.0, 255.0, la), DashTextAlign.left, 0.0, 0.4, withAlpha(activeCol, 0.55 * la))
    }

    canvas.setFontDesign(design: DashFontDesign.mecha)
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    let py = y + 272.0
    let pw = w - 36.0
    canvas.drawPill(rect: DashRect(x: x + 18.0, y: py, width: pw, height: 5.0), fill: rgba(255.0, 255.0, 255.0, 0.15 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    if prog > 0.005 {
        canvas.drawPill(rect: DashRect(x: x + 18.0, y: py, width: dMax(6.0, pw * prog), height: 5.0), fill: withAlpha(activeCol, alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.5)
    }
    fe2CrispText(canvas, fe2FmtMMSS(s.mediaDurationSec * prog), x + 18.0, py + 17.0, 12.0, DashFontWeight.bold, rgba(206.0, 220.0, 238.0, 0.88 * alpha), DashTextAlign.left, 0.0, 0.6, rgba(0.0, 0.0, 0.0, 0.0))
    fe2CrispText(canvas, fe2FmtMMSS(s.mediaDurationSec), x + w - 18.0, py + 17.0, 12.0, DashFontWeight.bold, rgba(206.0, 220.0, 238.0, 0.88 * alpha), DashTextAlign.right, 0.0, 0.6, rgba(0.0, 0.0, 0.0, 0.0))
}

private func fe2DrawBottomDock(canvas: DashCanvas, _ ctx: DashThemeContext, _ s: TelemetrySnapshot, _ mode: Int, _ activeCol: DashColor, _ accent: DashColor, _ kw: Double, _ isRegen: Bool) {
    let x = 26.0
    let y = 358.0
    let w = 972.0
    let h = 98.0
    let cyan = rgba(56.0, 189.0, 248.0)
    fe2GlassCard(canvas, x, y, w, h, 14.0, 0.40, activeCol, accent, 1.0)

    let batPct = ctx.battery.percent ?? 0
    let low = ctx.battery.hasData && batPct <= 20
    let batStr = ctx.battery.hasData ? "\(batPct)%" : "--"
    var voltStr = "-- V"
    if let v = ctx.battery.voltageVolts { voltStr = "\(fmt1(v)) V" }
    var rngStr = "-- km"
    if let rKm = s.vehicleRangeKm { rngStr = "\(roundInt(rKm)) km" }
    let kwStr = isRegen ? "-\(fmt1(dAbs(kw))) kW" : "\(fmt1(dMax(0.0, kw))) kW"
    let kwCol = isRegen ? rgba(46.0, 232.0, 165.0) : (kw > 4.0 ? rgba(255.0, 59.0, 92.0) : rgba(255.0, 184.0, 48.0))
    let kwSub = isRegen ? "REGEN ABSORB" : (kw > 4.0 ? "SPIKE SURGE" : "FLUX FLOW")
    let subC = rgba(148.0, 163.0, 184.0)

    let cw = w / 5.0
    var i = 0
    while i < 5 {
        let cx = x + toDouble(i) * cw
        if i > 0 {
            canvas.fillRect(rect: DashRect(x: cx, y: y + 18.0, width: 1.2, height: h - 36.0), color: rgba(255.0, 255.0, 255.0, 0.12))
        }
        if i == 0 {
            fe2CrispText(canvas, "MODE / GEAR", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            fe2CrispText(canvas, fe2GearShort(mode), cx + 18.0, y + 53.0, 28.0, DashFontWeight.heavy, accent, DashTextAlign.left, 0.14, 0.8, withAlpha(accent, 0.50))
            fe2CrispText(canvas, fe2GearCode(mode), cx + 18.0, y + 81.0, 12.0, DashFontWeight.bold, rgba(205.0, 218.0, 236.0, 0.88), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 1 {
            let bCol = low ? rgba(255.0, 68.0, 86.0) : cyan
            fe2CrispText(canvas, "BATTERY", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            fe2CrispText(canvas, batStr, cx + 18.0, y + 53.0, 34.0, DashFontWeight.heavy, bCol, DashTextAlign.left, 0.14, 0.4, withAlpha(bCol, 0.40))
            fe2CrispText(canvas, "\(voltStr) · BMS", cx + 18.0, y + 81.0, 12.0, DashFontWeight.bold, rgba(205.0, 218.0, 236.0, 0.88), DashTextAlign.left, 0.0, 0.8, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 2 {
            fe2CrispText(canvas, "EST. RANGE", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            fe2CrispText(canvas, rngStr, cx + 18.0, y + 53.0, 32.0, DashFontWeight.heavy, rgba(248.0, 250.0, 252.0), DashTextAlign.left, 0.14, 0.4, rgba(255.0, 255.0, 255.0, 0.25))
            fe2CrispText(canvas, "AUTO-LEARNED", cx + 18.0, y + 81.0, 11.5, DashFontWeight.bold, rgba(205.0, 218.0, 236.0, 0.86), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else if i == 3 {
            fe2CrispText(canvas, "POWER", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            fe2CrispText(canvas, kwStr, cx + 18.0, y + 53.0, 31.0, DashFontWeight.heavy, kwCol, DashTextAlign.left, 0.14, 0.4, withAlpha(kwCol, 0.45))
            fe2CrispText(canvas, kwSub, cx + 18.0, y + 81.0, 11.5, DashFontWeight.bold, rgba(205.0, 218.0, 236.0, 0.86), DashTextAlign.left, 0.0, 1.0, rgba(0.0, 0.0, 0.0, 0.0))
        } else {
            fe2CrispText(canvas, "TRIP · CLOCK", cx + 18.0, y + 21.0, 11.5, DashFontWeight.bold, subC, DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
            fe2CrispText(canvas, "\(fmt1(s.displayedTripDistanceKm)) km", cx + 18.0, y + 53.0, 27.0, DashFontWeight.heavy, rgba(226.0, 232.0, 240.0), DashTextAlign.left, 0.14, 0.4, rgba(255.0, 255.0, 255.0, 0.25))
            fe2CrispText(canvas, "\(snapshotClockText(s)) · FERRO", cx + 18.0, y + 81.0, 12.0, DashFontWeight.bold, rgba(205.0, 218.0, 236.0, 0.88), DashTextAlign.left, 0.0, 0.8, rgba(0.0, 0.0, 0.0, 0.0))
        }
        i = i + 1
    }
}

private func fe2Cinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.34, 0.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(5.0, 6.0, 9.0, 0.96 * a))
    canvas.drawArc(cx: 512.0, cy: 240.0, radius: 70.0 + 360.0 * p, startDeg: 0.0, endDeg: 360.0, color: rgba(255.0, 36.0, 72.0, 0.85 * a * (1.0 - p * 0.6)), lineWidth: 4.0, cap: DashLineCap.butt)
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 234.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(248.0, 250.0, 252.0, a), align: DashTextAlign.center, glowColor: rgba(255.0, 36.0, 72.0, 0.72 * a), skew: 0.14, kern: 6.0)
    canvas.drawText(text: "LIQUID FERRO SPIKE · WAYNE FEAT. GEMINI NEON", x: 512.0, y: 306.0, size: 15.5, weight: DashFontWeight.bold, color: rgba(56.0, 189.0, 248.0, a), align: DashTextAlign.center, kern: 3.4)
}

public func drawFerroTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "ferro", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0

    let mode = fe2ModeFromGear(ctx.effectiveGear)
    let isSport = mode == 4
    let accent = fe2GearAccent(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isParkedOrHold = mode == -2 || mode == 0
    let effKw = isParkedOrHold ? 0.0 : kw
    let isRegen = hasPower && effKw < -0.05
    let isZero = dAbs(effKw) <= 0.05
    let activeCol = isRegen ? rgba(34.0, 232.0, 188.0) : accent

    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let refTop = dMin(dMax(25.0, s.maxScaleKmh), 72.0)
    let effSpd = (mode >= 1 && mode <= 4) ? s.speedKmh : 0.0
    let spdFrac = dClamp(effSpd / refTop, 0.0, 1.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(5.0, 6.0, 9.0))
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

    // Dual-physics liquid ferrofluid core (shifts smoothly right in music mode!)
    let fcx = dLerp(540.0, 758.0, musicMix)
    let baseR = dLerp(136.0, 112.0, musicMix)
    fe2DrawFerroCore(canvas, fcx, 204.0, baseR, effKw, isRegen, isZero, activeCol, musicMix, t, nm)

    // Top-right collab header: Wayne feat. Gemini Neon
    fe2CrispText(canvas, "Wayne feat. Gemini Neon", 986.0, 34.0, 15.0, DashFontWeight.heavy, activeCol, DashTextAlign.right, 0.14, 1.4, withAlpha(activeCol, 0.55))

    let aRide = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aRide > 0.02 {
        fe2CrispText(canvas, "FERROFLUID · MAGNETIC FIELD", 36.0, 50.0, 14.0, DashFontWeight.bold, rgba(148.0, 163.0, 184.0, aRide), DashTextAlign.left, 0.0, 2.2, rgba(0.0, 0.0, 0.0, 0.0))
        let gn = fe2GearName(mode)
        fe2CrispText(canvas, gn, 34.0, 128.0, strLen(gn) > 7 ? 56.0 : 70.0, DashFontWeight.heavy, withAlpha(accent, aRide), DashTextAlign.left, 0.16, 1.2, withAlpha(accent, 0.72 * aRide))
        let stText = isZero ? "STATE: MIRROR IDLE (0 kW)" : (isRegen ? "STATE: REGEN ABSORB (-\(fmt1(dAbs(effKw))) kW)" : "STATE: SPIKE SURGE (+\(fmt1(effKw)) kW)")
        fe2CrispText(canvas, stText, 36.0, 192.0, 13.5, DashFontWeight.bold, withAlpha(activeCol, aRide), DashTextAlign.left, 0.0, 1.4, rgba(0.0, 0.0, 0.0, 0.0))
    }

    let aMus = smoothstep(dClamp((musicMix - 0.20) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        fe2DrawMusicCard(canvas, ctx, s, activeCol, accent, t, aMus)
    }

    // Right Speed Hero
    let lock = fe2LockGlyph(mode)
    let glyph = lock != "" ? lock : dashboardSpeedText(s)
    var sz = dLerp(280.0, 246.0, musicMix)
    if strLen(glyph) >= 3 { sz = dLerp(218.0, 200.0, musicMix) }
    let cy = dLerp(202.0, 196.0, musicMix)
    if lock == "" && (effSpd >= 56.0 || nm > 0.05) {
        let off = 5.0 * dMax(nm, dClamp((effSpd - 56.0) / 16.0, 0.0, 1.0))
        canvas.drawText(text: glyph, x: 986.0 - off, y: cy, size: sz, weight: DashFontWeight.heavy, color: rgba(56.0, 189.0, 248.0, 0.42), align: DashTextAlign.right, skew: 0.14, kern: -0.015 * sz)
        canvas.drawText(text: glyph, x: 986.0 + off, y: cy, size: sz, weight: DashFontWeight.heavy, color: rgba(255.0, 36.0, 72.0, 0.42), align: DashTextAlign.right, skew: 0.14, kern: -0.015 * sz)
    }
    fe2CrispText(canvas, glyph, 986.0, cy, sz, DashFontWeight.heavy, lock != "" ? accent : rgba(248.0, 250.0, 252.0), DashTextAlign.right, 0.14, -0.015 * sz, withAlpha(activeCol, 0.65))
    fe2CrispText(canvas, lock != "" ? fe2GearName(mode) : "KM/H", 986.0, 314.0, 20.0, DashFontWeight.heavy, activeCol, DashTextAlign.right, 0.14, 3.0, withAlpha(activeCol, 0.55))

    canvas.fillRect(rect: DashRect(x: 736.0, y: 332.0, width: 250.0, height: 6.0), color: rgba(255.0, 255.0, 255.0, 0.14))
    if lock == "" && spdFrac > 0.01 {
        canvas.fillRect(rect: DashRect(x: 736.0, y: 332.0, width: dMax(8.0, 250.0 * spdFrac), height: 6.0), color: activeCol)
    }

    fe2DrawBottomDock(canvas, ctx, s, mode, activeCol, accent, effKw, isRegen)

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        fe2Cinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawFerroNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let cyan = rgba(56.0, 189.0, 248.0)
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

    var k = 0
    while k < 3 {
        let ph = fe2Frac(nt * 1.25 + toDouble(k) * 0.33)
        let ra = nm * (1.0 - ph) * 0.85
        canvas.drawArc(cx: 758.0, cy: 204.0, radius: 120.0 + ph * 170.0, startDeg: 0.0, endDeg: 360.0, color: withAlpha(k % 2 == 0 ? cyan : red, ra), lineWidth: 3.2, cap: DashLineCap.butt)
        k = k + 1
    }
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: 3.0), color: withAlpha(cyan, 0.85 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 477.0, width: 1024.0, height: 3.0), color: withAlpha(red, 0.85 * nm))
    canvas.restore()
}
