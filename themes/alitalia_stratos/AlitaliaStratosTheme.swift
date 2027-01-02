// Copyright (c) 2026 ZEE5Dash Contributors (GPL-3.0-only)
// Alitalia Lancia Stratos v1.0 — ALITALIA · LANCIA STRATOS (1974-76 WRC) for ZEEHO AE5i (1024x480)
// Big-legibility 6.2" TFT edition: Alitalia white/green/red wedge chevrons + triple-zone rally cockpit

import Foundation

// @ninebot-theme
// id: alitalia_stratos
// name: Alitalia Lancia Stratos
// shortTag: STRATOS
// subtitle: ALITALIA · LANCIA STRATOS · 意航绿红楔形拉力涂装 + 三区大字表舱 · 动态满刻度 · 七档映射
// author: Waynedotapk & MUSE
// appearance: light
// brands: all
// screens: all
// tags: racing, mechanical, gear, music
// entry: drawAlitaliaStratosTheme
// nitroEntry: drawAlitaliaStratosNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let alRad: Double = 0.017453292519943295
private let alPi: Double = 3.141592653589793

private func alModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func alGearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func alGearColor(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func alLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func alPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos((deg - 90.0) * alRad)
}

private func alPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin((deg - 90.0) * alRad)
}

private func alArc(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0 - 90.0, endDeg: a1 - 90.0, color: col, lineWidth: w, cap: cap)
}

private func alPoly4(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ col: DashColor) {
    let p = DashPath()
    p.moveTo(x1, y1)
    p.lineTo(x2, y2)
    p.lineTo(x3, y3)
    p.lineTo(x4, y4)
    p.close()
    canvas.fillPath(path: p, color: col)
}

private func alDrawPowerDial(canvas: DashCanvas, cx: Double, cy: Double, r: Double, kw: Double, isRegen: Bool, alpha: Double, nm: Double, t: Double, mode: Int) {
    let green = rgba(0.0, 146.0, 72.0)
    let red = rgba(220.0, 32.0, 38.0)
    let regen = rgba(46.0, 232.0, 178.0)
    let ink = rgba(244.0, 248.0, 250.0)

    canvas.fillCircle(cx: cx, cy: cy, radius: r + 5.0, color: withAlpha(green, alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(11.0, 13.0, 16.0, alpha))
    alArc(canvas, cx, cy, r - 9.0, -135.0, -105.0, withAlpha(regen, 0.78 * alpha), 6.0, DashLineCap.butt)
    alArc(canvas, cx, cy, r - 9.0, 95.0, 135.0, withAlpha(red, 0.88 * alpha), 6.0, DashLineCap.butt)

    var ti = 0
    while ti <= 12 {
        let dg = -105.0 + toDouble(ti) * 20.0
        let major = ti % 2 == 0
        canvas.drawLine(
            x1: alPtX(cx, r * (major ? 0.80 : 0.88), dg), y1: alPtY(cy, r * (major ? 0.80 : 0.88), dg),
            x2: alPtX(cx, r * 0.95, dg), y2: alPtY(cy, r * 0.95, dg),
            color: withAlpha(ti >= 10 ? red : ink, (major ? 0.94 : 0.50) * alpha), width: major ? 2.5 : 1.2, cap: DashLineCap.butt
        )
        if major {
            canvas.drawText(
                text: "\(ti / 2)", x: alPtX(cx, r * 0.64, dg), y: alPtY(cy, r * 0.64, dg),
                size: 16.5, weight: DashFontWeight.bold, color: withAlpha(ti >= 10 ? red : ink, alpha),
                align: DashTextAlign.center, monoDigits: true
            )
        }
        ti = ti + 1
    }

    canvas.drawText(text: "POWER", x: cx, y: cy - r * 0.28, size: 12.5, weight: DashFontWeight.bold, color: withAlpha(rgba(164.0, 184.0, 174.0), alpha), align: DashTextAlign.center, kern: 2.0)

    let dgNeedle = isRegen
        ? -105.0 - dClamp(-kw / 1.5, 0.0, 1.0) * 30.0
        : -105.0 + dClamp(kw / 6.0, 0.0, 1.0) * 240.0
    let ang = dgNeedle + nm * 2.2 * dSin(t * 46.0)
    canvas.drawLine(
        x1: alPtX(cx, -r * 0.16, ang), y1: alPtY(cy, -r * 0.16, ang),
        x2: alPtX(cx, r * 0.78, ang), y2: alPtY(cy, r * 0.78, ang),
        color: withAlpha(isRegen ? regen : alGearColor(mode), alpha), width: 4.2, cap: DashLineCap.round
    )
    canvas.fillCircle(cx: cx, cy: cy, radius: 9.5, color: withAlpha(rgba(214.0, 220.0, 226.0), alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: 4.0, color: rgba(12.0, 14.0, 16.0, alpha))

    let kwStr = isRegen ? "-\(fmt1(dAbs(kw)))" : fmt1(dMax(0.0, kw))
    canvas.drawText(text: kwStr, x: cx, y: cy + r * 0.44, size: 30.0, weight: DashFontWeight.heavy, color: withAlpha(isRegen ? regen : ink, alpha), align: DashTextAlign.center, monoDigits: true)
    canvas.drawText(text: isRegen ? "REGEN kW" : "OUTPUT kW", x: cx, y: cy + r * 0.67, size: 11.5, weight: DashFontWeight.bold, color: withAlpha(isRegen ? regen : alGearColor(mode), alpha), align: DashTextAlign.center, kern: 1.5)
}

private func alDrawCenterSpeed(canvas: DashCanvas, s: TelemetrySnapshot, cx: Double, cy: Double, r: Double, mode: Int, nm: Double, t: Double) {
    let red = rgba(220.0, 32.0, 38.0)
    let green = rgba(0.0, 152.0, 78.0)
    let chrome = rgba(218.0, 222.0, 228.0)
    let ink = rgba(248.0, 250.0, 252.0)
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 65 ? 15 : 20)

    canvas.fillCircle(cx: cx, cy: cy, radius: r + 7.5, color: chrome)
    canvas.fillCircle(cx: cx, cy: cy, radius: r + 2.5, color: green)
    canvas.fillCircle(cx: cx, cy: cy, radius: r, color: rgba(9.0, 11.0, 14.0))
    alArc(canvas, cx, cy, r - 9.0, 81.0, 135.0, withAlpha(red, 0.90), 6.5, DashLineCap.butt)

    var ti = 0
    while ti <= 20 {
        let dg = -135.0 + toDouble(ti) * 13.5
        let major = ti % 2 == 0
        canvas.drawLine(
            x1: alPtX(cx, r * (major ? 0.80 : 0.88), dg), y1: alPtY(cy, r * (major ? 0.80 : 0.88), dg),
            x2: alPtX(cx, r * 0.955, dg), y2: alPtY(cy, r * 0.955, dg),
            color: withAlpha(ti >= 16 ? red : ink, major ? 0.95 : 0.50), width: major ? 2.6 : 1.3, cap: DashLineCap.butt
        )
        ti = ti + 1
    }

    var nv = 0
    while nv <= maxInt {
        let pct = toDouble(nv) / scaleMax
        let dg = -135.0 + pct * 270.0
        canvas.drawText(
            text: "\(nv)", x: alPtX(cx, r * 0.65, dg), y: alPtY(cy, r * 0.65, dg),
            size: maxInt >= 120 ? 15.5 : 18.0, weight: DashFontWeight.bold,
            color: pct >= 0.80 ? red : ink, align: DashTextAlign.center, monoDigits: true
        )
        nv = nv + nStep
    }

    canvas.drawText(text: "LANCIA STRATOS", x: cx, y: cy - r * 0.29, size: 12.0, weight: DashFontWeight.bold, color: rgba(168.0, 186.0, 178.0), align: DashTextAlign.center, kern: 2.0)

    let frac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let ang = -135.0 + frac * 270.0 + nm * 2.2 * dSin(t * 50.0)
    canvas.drawLine(
        x1: alPtX(cx, -r * 0.16, ang), y1: alPtY(cy, -r * 0.16, ang),
        x2: alPtX(cx, r * 0.78, ang), y2: alPtY(cy, r * 0.78, ang),
        color: alGearColor(mode), width: 5.0, cap: DashLineCap.round
    )
    canvas.fillCircle(cx: cx, cy: cy, radius: 11.5, color: chrome)
    canvas.fillCircle(cx: cx, cy: cy, radius: 4.5, color: rgba(12.0, 14.0, 16.0))

    let lock = alLockGlyph(mode)
    let mainText = lock != "" ? lock : "\(roundInt(dClamp(s.speedKmh, 0.0, 999.0)))"
    canvas.drawPill(
        rect: DashRect(x: cx - 72.0, y: cy + 26.0, width: 144.0, height: 82.0),
        fill: rgba(7.0, 9.0, 12.0, 0.94), stroke: withAlpha(alGearColor(mode), 0.90), radius: 12.0
    )
    canvas.drawText(
        text: mainText, x: cx, y: cy + 68.0, size: 70.0, weight: DashFontWeight.heavy,
        color: lock != "" ? alGearColor(mode) : ink, align: DashTextAlign.center, monoDigits: true,
        glowColor: withAlpha(alGearColor(mode), 0.50)
    )
    canvas.drawText(
        text: lock != "" ? alGearName(mode) : "KM/H", x: cx, y: cy + 122.0, size: 14.0,
        weight: DashFontWeight.bold, color: alGearColor(mode), align: DashTextAlign.center, kern: 2.4
    )
}

private func alDrawMusicCard(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, alpha: Double) {
    let x0 = 52.0
    let y0 = 104.0
    let w = 296.0
    let h = 304.0
    let green = rgba(0.0, 152.0, 78.0, alpha)
    let red = rgba(220.0, 32.0, 38.0, alpha)
    let white = rgba(248.0, 250.0, 252.0, alpha)
    let sub = rgba(164.0, 186.0, 178.0, alpha)

    canvas.drawPill(rect: DashRect(x: x0, y: y0, width: w, height: h), fill: rgba(12.0, 16.0, 15.0, 0.96 * alpha), stroke: withAlpha(green, 0.78 * alpha), radius: 14.0)
    let asz = 74.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: x0 + 16.0 + asz * 0.5, cy: y0 + 16.0 + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawPill(rect: DashRect(x: x0 + 16.0, y: y0 + 16.0, width: asz, height: asz), fill: rgba(0.0, 68.0, 36.0, alpha), stroke: red, radius: 8.0)
        canvas.drawText(text: "WRC", x: x0 + 16.0 + asz * 0.5, y: y0 + 16.0 + asz * 0.52, size: 20.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.center)
    }
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : s.mediaTitle
    canvas.drawText(text: strWrapLine(titleRaw, 10, 0), x: x0 + 102.0, y: y0 + 38.0, size: 18.0, weight: DashFontWeight.bold, color: white, align: DashTextAlign.left)
    canvas.drawText(text: strWrapLine(s.mediaArtist, 14, 0), x: x0 + 102.0, y: y0 + 64.0, size: 13.0, weight: DashFontWeight.medium, color: sub, align: DashTextAlign.left)

    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.drawPill(rect: DashRect(x: x0 + 102.0, y: y0 + 82.0, width: w - 118.0, height: 4.5), fill: rgba(255.0, 255.0, 255.0, 0.20 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.0)
    if prog > 0.01 {
        canvas.drawPill(rect: DashRect(x: x0 + 102.0, y: y0 + 82.0, width: dMax(6.0, (w - 118.0) * prog), height: 4.5), fill: red, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.0)
    }

    canvas.fillRect(rect: DashRect(x: x0 + 16.0, y: y0 + 110.0, width: w - 32.0, height: 1.0), color: rgba(255.0, 255.0, 255.0, 0.16 * alpha))
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.36, 0.0, 1.0))
    let l0 = strWrapLine(lyric, 11, 0)
    let l1 = strWrapLine(lyric, 11, 1)
    if strLen(l0) > 0 {
        canvas.drawText(text: l0, x: x0 + 16.0, y: y0 + 164.0, size: 25.0, weight: DashFontWeight.heavy, color: withAlpha(white, alpha * (0.3 + 0.7 * lFade)), align: DashTextAlign.left, glowColor: withAlpha(green, 0.36 * alpha))
    }
    if strLen(l1) > 0 {
        canvas.drawText(text: l1, x: x0 + 16.0, y: y0 + 206.0, size: 25.0, weight: DashFontWeight.heavy, color: withAlpha(white, 0.94 * alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

private func alCinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.32, 0.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(0.0, 88.0, 44.0, 0.95 * a))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 128.0, width: 1024.0 * p, height: 18.0), color: rgba(248.0, 248.0, 244.0, 0.96 * a))
    canvas.fillRect(rect: DashRect(x: 1024.0 * (1.0 - p), y: 340.0, width: 1024.0 * p, height: 18.0), color: rgba(220.0, 32.0, 38.0, 0.96 * a))
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 236.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, a), align: DashTextAlign.center, kern: 8.0)
    canvas.drawText(text: "ALITALIA · LANCIA STRATOS · WRC", x: 512.0, y: 304.0, size: 19.0, weight: DashFontWeight.bold, color: rgba(244.0, 248.0, 244.0, a), align: DashTextAlign.center, kern: 4.5)
}

public func drawAlitaliaStratosTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "alitalia_stratos", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let mode = alModeFromGear(ctx.effectiveGear)
    let gearName = alGearName(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isRegen = hasPower && kw < -0.03
    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)

    let ivory = rgba(247.0, 246.0, 241.0)
    let green = rgba(0.0, 122.0, 61.0)
    let greenHi = rgba(0.0, 168.0, 84.0)
    let red = rgba(220.0, 32.0, 38.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: ivory)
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

    // Iconic Alitalia White + Green/Red Wedge Chevrons
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: ivory)
    let slL = (88.0 - 178.0) / 480.0
    let slR = (936.0 - 846.0) / 480.0
    let dLt = slL * yTop
    let dLb = slL * (yBot - 480.0)
    let dRt = slR * yTop
    let dRb = slR * (yBot - 480.0)
    alPoly4(canvas, 0.0, yTop, 178.0 + dLt, yTop, 88.0 + dLb, yBot, 0.0, yBot, green)
    alPoly4(canvas, 178.0 + dLt, yTop, 206.0 + dLt, yTop, 116.0 + dLb, yBot, 88.0 + dLb, yBot, red)
    alPoly4(canvas, 846.0 + dRt, yTop, 1024.0, yTop, 1024.0, yBot, 936.0 + dRb, yBot, green)
    alPoly4(canvas, 818.0 + dRt, yTop, 846.0 + dRt, yTop, 936.0 + dRb, yBot, 908.0 + dRb, yBot, red)
    canvas.fillRect(rect: DashRect(x: 0.0, y: yBot - 18.0, width: 1024.0, height: 9.0), color: green)
    canvas.fillRect(rect: DashRect(x: 0.0, y: yBot - 9.0, width: 1024.0, height: 9.0), color: red)

    // Prominent Top Alitalia + Lancia Stratos Branding
    canvas.drawPill(rect: DashRect(x: 24.0, y: 14.0, width: 472.0, height: 46.0), fill: rgba(247.0, 246.0, 241.0, 0.96), stroke: green, radius: 10.0)
    canvas.drawText(text: "ALITALIA · LANCIA STRATOS", x: 42.0, y: 38.0, size: 21.0, weight: DashFontWeight.heavy, color: green, align: DashTextAlign.left, skew: 0.12, kern: 2.0)

    let gpCol = alGearColor(mode)
    canvas.drawPill(rect: DashRect(x: 526.0, y: 14.0, width: 224.0, height: 46.0), fill: gpCol, stroke: rgba(255.0, 255.0, 255.0), radius: 23.0)
    canvas.drawText(text: gearName, x: 638.0, y: 39.0, size: strLen(gearName) > 8 ? 17.5 : 21.0, weight: DashFontWeight.heavy, color: (mode == -1 || mode == 4) ? rgba(255.0, 255.0, 255.0) : rgba(12.0, 18.0, 14.0), align: DashTextAlign.center, kern: 1.8)

    canvas.drawPill(rect: DashRect(x: 774.0, y: 14.0, width: 226.0, height: 46.0), fill: rgba(247.0, 246.0, 241.0, 0.96), stroke: red, radius: 10.0)
    canvas.drawText(text: "WRC 74–76 · \(snapshotClockText(s))", x: 887.0, y: 38.0, size: 15.5, weight: DashFontWeight.heavy, color: rgba(22.0, 26.0, 30.0), align: DashTextAlign.center, monoDigits: true, kern: 1.2)

    // Recessed Matte-Black Stratos Rally Cockpit Pod
    canvas.drawPill(rect: DashRect(x: 34.0, y: 74.0, width: 956.0, height: 374.0), fill: rgba(12.0, 14.0, 17.0, 0.96), stroke: withAlpha(alGearColor(mode), 0.90), radius: 20.0)

    let aDial = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aDial > 0.02 {
        alDrawPowerDial(canvas, cx: 196.0, cy: 258.0, r: 126.0, kw: kw, isRegen: isRegen, alpha: aDial, nm: nm, t: t, mode: mode)
    }
    let aMus = smoothstep(dClamp((musicMix - 0.25) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        alDrawMusicCard(canvas, ctx, s, alpha: aMus)
    }

    // Center Hero Speed Dial
    alDrawCenterSpeed(canvas, s, cx: 512.0, cy: 260.0, r: 150.0, mode: mode, nm: nm, t: t)

    // Right Co-Driver High-Legibility Telemetry Card
    let rx = 696.0
    let ry = 98.0
    let rw = 268.0
    let rh = 324.0
    canvas.drawPill(rect: DashRect(x: rx, y: ry, width: rw, height: rh), fill: rgba(18.0, 22.0, 26.0), stroke: withAlpha(greenHi, 0.55), radius: 16.0)
    let batPct = ctx.battery.percent ?? 0
    let low = ctx.battery.hasData && batPct <= 20
    let batStr = ctx.battery.hasData ? "\(batPct)%" : "--"
    var rngStr = "-- km"
    if let rKm = s.vehicleRangeKm { rngStr = "\(roundInt(rKm)) km" }
    var voltStr = "-- V"
    if let v = ctx.battery.voltageVolts { voltStr = "\(fmt1(v)) V" }

    canvas.drawText(text: "BATTERY", x: rx + 22.0, y: ry + 32.0, size: 13.0, weight: DashFontWeight.bold, color: rgba(154.0, 178.0, 166.0), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: batStr, x: rx + 22.0, y: ry + 80.0, size: 54.0, weight: DashFontWeight.heavy, color: low ? red : rgba(248.0, 250.0, 252.0), align: DashTextAlign.left, monoDigits: true)
    canvas.drawPill(rect: DashRect(x: rx + 22.0, y: ry + 114.0, width: rw - 44.0, height: 12.0), fill: rgba(34.0, 42.0, 48.0), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 6.0)
    if ctx.battery.hasData && batPct > 0 {
        let bw = dMax(10.0, (rw - 44.0) * dClamp(toDouble(batPct) / 100.0, 0.0, 1.0))
        canvas.drawPill(rect: DashRect(x: rx + 22.0, y: ry + 114.0, width: bw, height: 12.0), fill: low ? red : greenHi, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 6.0)
    }

    canvas.drawText(text: "EST. RANGE", x: rx + 22.0, y: ry + 158.0, size: 13.0, weight: DashFontWeight.bold, color: rgba(154.0, 178.0, 166.0), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: rngStr, x: rx + 22.0, y: ry + 196.0, size: 36.0, weight: DashFontWeight.heavy, color: greenHi, align: DashTextAlign.left, monoDigits: true)

    canvas.fillRect(rect: DashRect(x: rx + 22.0, y: ry + 228.0, width: rw - 44.0, height: 1.2), color: rgba(255.0, 255.0, 255.0, 0.14))
    canvas.drawText(text: "VOLTAGE", x: rx + 22.0, y: ry + 256.0, size: 12.0, weight: DashFontWeight.bold, color: rgba(154.0, 178.0, 166.0), align: DashTextAlign.left, kern: 1.6)
    canvas.drawText(text: voltStr, x: rx + rw - 22.0, y: ry + 256.0, size: 22.0, weight: DashFontWeight.heavy, color: rgba(248.0, 250.0, 252.0), align: DashTextAlign.right, monoDigits: true)

    canvas.drawText(text: "TRIP", x: rx + 22.0, y: ry + 296.0, size: 12.0, weight: DashFontWeight.bold, color: rgba(154.0, 178.0, 166.0), align: DashTextAlign.left, kern: 1.6)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: rx + rw - 22.0, y: ry + 296.0, size: 22.0, weight: DashFontWeight.heavy, color: rgba(255.0, 210.0, 112.0), align: DashTextAlign.right, monoDigits: true)

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        alCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawAlitaliaStratosNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let green = rgba(0.0, 168.0, 84.0)
    let white = rgba(255.0, 255.0, 255.0)
    let red = rgba(220.0, 32.0, 38.0)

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

    // Tricolore shockwave arcs around center Stratos dial
    var k = 0
    while k < 3 {
        let ph = dRem(nt * 1.15 + toDouble(k) * 0.33, 1.0)
        let ra = nm * (1.0 - ph) * 0.85
        let c = k == 0 ? green : (k == 1 ? white : red)
        alArc(canvas, 512.0, 260.0, 158.0 + ph * 42.0, -135.0, 135.0, withAlpha(c, ra), 4.8, DashLineCap.round)
        k = k + 1
    }
    var i = 0
    while i < 9 {
        let ph = dRem(nt * 2.2 + hashUnit(i + 3, 13), 1.0)
        let y = 84.0 + toDouble(i) * 42.0
        let x = -180.0 + ph * 1380.0
        let c = i % 3 == 0 ? green : (i % 3 == 1 ? white : red)
        canvas.drawLine(x1: dMax(34.0, x), y1: y, x2: dMin(990.0, x + 150.0), y2: y, color: withAlpha(c, 0.72 * nm * dSin(alPi * ph)), width: 2.8, cap: DashLineCap.round)
        i = i + 1
    }
    canvas.restore()
}
