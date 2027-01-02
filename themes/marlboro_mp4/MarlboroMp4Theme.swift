// Copyright (c) 2026 ZEE5Dash Contributors (GPL-3.0-only)
// Marlboro Mclaren Mp4 v1.0 — AYRTON SENNA #12 · MARLBORO McLAREN MP4/4 (1988 F1) for ZEEHO AE5i (1024x480)
// Full-bleed 604x390 F1 carbon telemetry cockpit (164px hero speed + 15 shift LEDs) + Brazilian helmet stripes

import Foundation

// @ninebot-theme
// id: marlboro_mp4
// name: Marlboro Mclaren Mp4
// shortTag: SENNA
// subtitle: MARLBORO · McLAREN MP4/4 · 塞纳 #12 致敬版 · 巴西头盔斜带 + 全幅碳纤 F1 大屏 · 七档映射
// author: Waynedotapk & MUSE
// appearance: light
// brands: all
// screens: all
// tags: racing, digital, gear, music
// entry: drawMarlboroMp4Theme
// nitroEntry: drawMarlboroMp4Nitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false

private let mpPi: Double = 3.141592653589793

private func mpModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func mpGearName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func mpGearShort(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HOLD" }
    if mode == 5 { return "NEUT" }
    if mode == -1 { return "REV" }
    if mode == 1 { return "ASST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "SPORT" }
    return "STREET"
}

private func mpGearAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148.0, 168.0, 192.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(252.0, 209.0, 22.0)
}

private func mpLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func mpPoly4(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ col: DashColor) {
    let p = DashPath()
    p.moveTo(x1, y1)
    p.lineTo(x2, y2)
    p.lineTo(x3, y3)
    p.lineTo(x4, y4)
    p.close()
    canvas.fillPath(path: p, color: col)
}

private func mpDrawMusicCard(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, alpha: Double) {
    let x0 = 16.0
    let y0 = 102.0
    let w = 298.0
    let h = 256.0
    let yl = rgba(252.0, 209.0, 22.0, alpha)
    let white = rgba(252.0, 252.0, 255.0, alpha)
    let sub = rgba(186.0, 196.0, 210.0, alpha)

    canvas.drawPill(rect: DashRect(x: x0, y: y0, width: w, height: h), fill: rgba(14.0, 12.0, 14.0, 0.94 * alpha), stroke: yl, radius: 14.0)
    let asz = 72.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: x0 + 14.0 + asz * 0.5, cy: y0 + 14.0 + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawPill(rect: DashRect(x: x0 + 14.0, y: y0 + 14.0, width: asz, height: asz), fill: rgba(34.0, 26.0, 14.0, alpha), stroke: yl, radius: 8.0)
        canvas.drawText(text: "#12", x: x0 + 14.0 + asz * 0.5, y: y0 + 14.0 + asz * 0.52, size: 22.0, weight: DashFontWeight.heavy, color: yl, align: DashTextAlign.center)
    }
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : s.mediaTitle
    canvas.drawText(text: strWrapLine(titleRaw, 10, 0), x: x0 + 98.0, y: y0 + 36.0, size: 17.5, weight: DashFontWeight.bold, color: white, align: DashTextAlign.left)
    canvas.drawText(text: strWrapLine(s.mediaArtist, 14, 0), x: x0 + 98.0, y: y0 + 62.0, size: 13.0, weight: DashFontWeight.medium, color: sub, align: DashTextAlign.left)

    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.drawPill(rect: DashRect(x: x0 + 98.0, y: y0 + 78.0, width: w - 114.0, height: 4.5), fill: rgba(255.0, 255.0, 255.0, 0.22 * alpha), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.0)
    if prog > 0.01 {
        canvas.drawPill(rect: DashRect(x: x0 + 98.0, y: y0 + 78.0, width: dMax(6.0, (w - 114.0) * prog), height: 4.5), fill: yl, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 2.0)
    }

    canvas.fillRect(rect: DashRect(x: x0 + 14.0, y: y0 + 102.0, width: w - 28.0, height: 1.0), color: rgba(255.0, 255.0, 255.0, 0.16 * alpha))
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.36, 0.0, 1.0))
    let l0 = strWrapLine(lyric, 11, 0)
    let l1 = strWrapLine(lyric, 11, 1)
    if strLen(l0) > 0 {
        canvas.drawText(text: l0, x: x0 + 14.0, y: y0 + 154.0, size: 24.0, weight: DashFontWeight.heavy, color: withAlpha(white, alpha * (0.3 + 0.7 * lFade)), align: DashTextAlign.left, glowColor: withAlpha(yl, 0.32 * alpha))
    }
    if strLen(l1) > 0 {
        canvas.drawText(text: l1, x: x0 + 14.0, y: y0 + 196.0, size: 24.0, weight: DashFontWeight.heavy, color: withAlpha(white, 0.94 * alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

private func mpCinema(canvas: DashCanvas, _ el: Double) {
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 0.96) / 0.24, 0.0, 1.0))
    let a = aIn * aOut
    let p = smoothstep(dClamp(el / 0.32, 0.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(212.0, 24.0, 32.0, 0.96 * a))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 122.0, width: 1024.0 * p, height: 14.0), color: rgba(252.0, 209.0, 22.0, 0.96 * a))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 138.0, width: 1024.0 * p, height: 8.0), color: rgba(0.0, 155.0, 58.0, 0.96 * a))
    canvas.fillRect(rect: DashRect(x: 1024.0 * (1.0 - p), y: 344.0, width: 1024.0 * p, height: 10.0), color: rgba(255.0, 255.0, 255.0, 0.94 * a))
    canvas.drawText(text: "ZEEHO SPORT", x: 512.0, y: 236.0, size: 96.0, weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0, a), align: DashTextAlign.center, kern: 8.0)
    canvas.drawText(text: "MARLBORO · McLAREN MP4/4 · AYRTON SENNA #12", x: 512.0, y: 306.0, size: 18.0, weight: DashFontWeight.bold, color: rgba(252.0, 209.0, 22.0, a), align: DashTextAlign.center, kern: 3.6)
}

public func drawMarlboroMp4Theme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "marlboro_mp4", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let mode = mpModeFromGear(ctx.effectiveGear)
    let gearName = mpGearName(mode)
    let gearCol = mpGearAccent(mode)
    let gearShort = mpGearShort(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawW = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let kw = hasPower ? (ctx.fx.powerDialWattsSmooth + ((rawW - ctx.fx.powerDialWattsSmooth) * 0.4)) / 1000.0 : 0.0
    let isRegen = hasPower && kw < -0.05
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let frac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)

    let rd = rgba(218.0, 26.0, 34.0)
    let yl = rgba(252.0, 209.0, 22.0)
    let gr = rgba(0.0, 155.0, 58.0)
    let bl = rgba(0.0, 39.0, 118.0)
    let ivory = rgba(245.0, 243.0, 238.0)
    let white = rgba(255.0, 255.0, 255.0)
    let kwCol = isRegen ? rgba(56.0, 189.0, 248.0) : gearCol
    let kwStr = isRegen ? "-\(fmt1(dAbs(kw))) kW" : "\(fmt1(dMax(0.0, kw))) kW"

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

    // Classic Marlboro Ivory-White + Steep Marlboro Red Left Wing + Ayrton Senna Brazilian Helmet Stripes
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: ivory)
    let slope = (318.0 - 356.0) / 480.0
    let dt = slope * yTop
    let db = slope * (yBot - 480.0)
    mpPoly4(canvas, 0.0, yTop, 356.0 + dt, yTop, 318.0 + db, yBot, 0.0, yBot, rd)
    mpPoly4(canvas, 356.0 + dt, yTop, 372.0 + dt, yTop, 334.0 + db, yBot, 318.0 + db, yBot, yl)
    mpPoly4(canvas, 372.0 + dt, yTop, 380.0 + dt, yTop, 342.0 + db, yBot, 334.0 + db, yBot, gr)
    mpPoly4(canvas, 380.0 + dt, yTop, 386.0 + dt, yTop, 348.0 + db, yBot, 342.0 + db, yBot, bl)
    canvas.fillRect(rect: DashRect(x: 0.0, y: yBot - 14.0, width: 1024.0, height: 14.0), color: rd)

    // Top Left Branding (100% inside red zone, zero stripe collision)
    canvas.drawPill(rect: DashRect(x: 18.0, y: 16.0, width: 52.0, height: 52.0), fill: yl, stroke: rgba(16.0, 18.0, 22.0), radius: 10.0)
    canvas.drawText(text: "12", x: 44.0, y: 44.0, size: 30.0, weight: DashFontWeight.heavy, color: rgba(16.0, 18.0, 22.0), align: DashTextAlign.center, skew: 0.14)
    canvas.drawText(text: "MARLBORO", x: 82.0, y: 31.0, size: 22.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.left, skew: 0.14, kern: 1.2)
    canvas.drawText(text: "McLAREN MP4/4", x: 82.0, y: 56.0, size: 15.5, weight: DashFontWeight.heavy, color: yl, align: DashTextAlign.left, skew: 0.14, kern: 1.4)
    canvas.drawText(text: "AYRTON SENNA · 1988 CHAMPION", x: 20.0, y: 84.0, size: 11.5, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.92), align: DashTextAlign.left, kern: 1.0)

    let batPct = ctx.battery.percent ?? 0
    let batStr = ctx.battery.hasData ? "\(batPct)%" : "--"
    var rngStr = "-- km"
    if let rKm = s.vehicleRangeKm { rngStr = "\(roundInt(rKm)) km" }
    var voltStr = "-- V"
    if let v = ctx.battery.voltageVolts { voltStr = "\(fmt1(v)) V" }
    let tripStr = "\(fmt1(s.displayedTripDistanceKm)) km"

    // Left Zone Riding Telemetry <-> Music Stage
    let aRide = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aRide > 0.02 {
        canvas.drawText(
            text: gearName, x: 20.0, y: 128.0,
            size: strLen(gearName) > 8 ? 30.0 : 40.0,
            weight: DashFontWeight.heavy, color: withAlpha(white, aRide),
            align: DashTextAlign.left, skew: 0.14
        )
        canvas.fillRect(rect: DashRect(x: 20.0, y: 152.0, width: 142.0, height: 5.0), color: withAlpha(gearCol, aRide))
        canvas.fillRect(rect: DashRect(x: 166.0, y: 152.0, width: 52.0, height: 5.0), color: withAlpha(gr, aRide))

        var ri = 0
        while ri < 5 {
            let y = 194.0 + toDouble(ri) * 43.0
            let lbl = ri == 0 ? "BATTERY" : (ri == 1 ? "RANGE" : (ri == 2 ? "POWER" : (ri == 3 ? "VOLTAGE" : "TRIP")))
            let vStr = ri == 0 ? batStr : (ri == 1 ? rngStr : (ri == 2 ? kwStr : (ri == 3 ? voltStr : tripStr)))
            let vCol = ri == 2 ? kwCol : white
            canvas.fillRect(rect: DashRect(x: 20.0, y: y - 4.0, width: 8.0, height: 8.0), color: withAlpha(ri == 2 ? kwCol : white, aRide))
            canvas.drawText(text: lbl, x: 38.0, y: y, size: 13.5, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.90 * aRide), align: DashTextAlign.left, kern: 1.2)
            canvas.drawText(text: vStr, x: 300.0, y: y, size: 24.5, weight: DashFontWeight.heavy, color: withAlpha(vCol, aRide), align: DashTextAlign.right, monoDigits: true, skew: 0.12)
            ri = ri + 1
        }
    }
    let aMus = smoothstep(dClamp((musicMix - 0.25) / 0.65, 0.0, 1.0))
    if aMus > 0.02 {
        mpDrawMusicCard(canvas, ctx, s, alpha: aMus)
        canvas.drawText(text: "BAT \(batStr) · \(rngStr)", x: 20.0, y: 384.0, size: 20.0, weight: DashFontWeight.heavy, color: withAlpha(white, aMus), align: DashTextAlign.left, monoDigits: true)
        canvas.drawText(text: "\(kwStr) · \(voltStr)", x: 20.0, y: 410.0, size: 17.5, weight: DashFontWeight.bold, color: withAlpha(kwCol, aMus), align: DashTextAlign.left, monoDigits: true)
    }

    // 2-Line Senna Tribute Quote (Strictly inside red zone!)
    canvas.drawText(text: "\"IF YOU NO LONGER GO FOR A GAP", x: 20.0, y: 434.0, size: 11.2, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.95), align: DashTextAlign.left, skew: 0.10, kern: 0.5)
    canvas.drawText(text: "THAT EXISTS...\" — AYRTON SENNA", x: 20.0, y: 452.0, size: 11.2, weight: DashFontWeight.bold, color: yl, align: DashTextAlign.left, skew: 0.10, kern: 0.5)

    // Top-Right Ivory Header
    canvas.drawText(text: "AYRTON SENNA · #12", x: 412.0, y: 36.0, size: 22.0, weight: DashFontWeight.heavy, color: rd, align: DashTextAlign.left, skew: 0.14, kern: 1.8)
    canvas.drawText(text: "\(snapshotClockText(s)) · 15/16 WINS", x: 1004.0, y: 36.0, size: 17.5, weight: DashFontWeight.heavy, color: rgba(24.0, 28.0, 36.0), align: DashTextAlign.right, monoDigits: true, kern: 1.0)

    // MASSIVE FULL-BLEED 604x390 F1 CARBON TELEMETRY COCKPIT POD
    canvas.drawPill(rect: DashRect(x: 404.0, y: 64.0, width: 604.0, height: 390.0), fill: rgba(18.0, 20.0, 26.0), stroke: gearCol, radius: 22.0)
    // Senna Yellow 12-o'clock Racing Tab
    canvas.drawPill(rect: DashRect(x: 652.0, y: 60.0, width: 108.0, height: 10.0), fill: yl, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 4.0)
    // 4 Machined Cockpit Hex Bolts
    canvas.fillCircle(cx: 424.0, cy: 84.0, radius: 5.5, color: rgba(62.0, 70.0, 88.0))
    canvas.fillCircle(cx: 988.0, cy: 84.0, radius: 5.5, color: rgba(62.0, 70.0, 88.0))
    canvas.fillCircle(cx: 424.0, cy: 434.0, radius: 5.5, color: rgba(62.0, 70.0, 88.0))
    canvas.fillCircle(cx: 988.0, cy: 434.0, radius: 5.5, color: rgba(62.0, 70.0, 88.0))

    // 15 Wide High-Visibility F1 Shift LEDs
    canvas.drawPill(rect: DashRect(x: 434.0, y: 84.0, width: 544.0, height: 38.0), fill: rgba(7.0, 8.0, 11.0), stroke: rgba(46.0, 52.0, 66.0), radius: 19.0)
    let loadFrac = dMax(dClamp(dMax(0.0, kw) / 5.5, 0.0, 1.0), frac * 0.92)
    let lit = nm > 0.3 ? 15 : (isRegen ? roundInt(dClamp(-kw / 2.5, 0.0, 1.0) * 15.0) : roundInt(loadFrac * 15.0))
    var li = 0
    while li < 15 {
        let lx = 460.0 + toDouble(li) * 35.1
        let baseCol = isRegen ? rgba(56.0, 189.0, 248.0) : gearCol
        if li < lit {
            canvas.fillCircle(cx: lx, cy: 103.0, radius: 13.0, color: withAlpha(baseCol, 0.24))
            canvas.fillCircle(cx: lx, cy: 103.0, radius: 8.8, color: baseCol)
        } else {
            canvas.fillCircle(cx: lx, cy: 103.0, radius: 8.5, color: withAlpha(baseCol, 0.18))
        }
        li = li + 1
    }

    // GIANT 560x270 INNER TELEMETRY DISPLAY
    canvas.drawPill(rect: DashRect(x: 426.0, y: 136.0, width: 560.0, height: 270.0), fill: rgba(5.0, 7.0, 10.0), stroke: withAlpha(gearCol, 0.70), radius: 16.0)
    canvas.drawText(text: "TAG / McLAREN TELEMETRY · MAX \(roundInt(scaleMax)) KM/H", x: 450.0, y: 160.0, size: 14.0, weight: DashFontWeight.bold, color: rgba(156.0, 163.0, 175.0), align: DashTextAlign.left, monoDigits: true, kern: 1.6)
    canvas.drawText(text: "HONDA V6 TURBO", x: 964.0, y: 160.0, size: 14.0, weight: DashFontWeight.heavy, color: yl, align: DashTextAlign.right, kern: 1.4)
    canvas.fillRect(rect: DashRect(x: 448.0, y: 178.0, width: 516.0, height: 1.4), color: rgba(255.0, 255.0, 255.0, 0.12))

    // MASSIVE 164px HERO SPEED NUMERAL
    let lock = mpLockGlyph(mode)
    let mainText = lock != "" ? lock : "\(roundInt(dClamp(s.speedKmh, 0.0, 999.0)))"
    canvas.drawText(
        text: mainText, x: 448.0, y: 274.0, size: 164.0, weight: DashFontWeight.heavy,
        color: lock != "" ? mpGearAccent(mode) : white, align: DashTextAlign.left, monoDigits: true,
        glowColor: withAlpha(gearCol, 0.50)
    )

    // Right Column: Unit + Gear Pill + Live Power
    canvas.drawText(text: lock != "" ? gearName : "KM/H", x: 962.0, y: 220.0, size: 28.0, weight: DashFontWeight.heavy, color: gearCol, align: DashTextAlign.right, kern: 2.0)
    canvas.drawPill(rect: DashRect(x: 812.0, y: 248.0, width: 150.0, height: 44.0), fill: gearCol, stroke: yl, radius: 10.0)
    canvas.drawText(text: gearShort, x: 887.0, y: 272.0, size: 22.0, weight: DashFontWeight.heavy, color: (mode == -1 || mode == 4) ? white : rgba(14.0, 16.0, 20.0), align: DashTextAlign.center, kern: 1.6)
    canvas.drawText(text: kwStr, x: 962.0, y: 324.0, size: 26.0, weight: DashFontWeight.heavy, color: kwCol, align: DashTextAlign.right, monoDigits: true)

    // Wide 516px 12-Segment Speed / Throttle Bar
    canvas.drawPill(rect: DashRect(x: 448.0, y: 362.0, width: 516.0, height: 22.0), fill: rgba(20.0, 24.0, 33.0), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 8.0)
    if frac > 0.005 {
        canvas.drawPill(rect: DashRect(x: 448.0, y: 362.0, width: dMax(14.0, 516.0 * frac), height: 22.0), fill: gearCol, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 8.0)
    }
    var si = 1
    while si < 12 {
        let lx = 448.0 + toDouble(si) * (516.0 / 12.0)
        canvas.drawLine(x1: lx, y1: 362.0, x2: lx, y2: 384.0, color: rgba(5.0, 7.0, 10.0), width: 2.5, cap: DashLineCap.butt)
        si = si + 1
    }

    canvas.drawText(text: "McLAREN HONDA · MP4/4", x: 706.0, y: 432.0, size: 15.5, weight: DashFontWeight.heavy, color: rgba(209.0, 213.0, 219.0), align: DashTextAlign.center, kern: 4.5)

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        mpCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

public func drawMarlboroMp4Nitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let sx = (sp.width - sp.leftInset - sp.rightInset) / 1024.0
    let sy = (sp.height - sp.topInset - sp.bottomInset) / 480.0
    let nt = ctx.fx.effectTime
    let rd = rgba(255.0, 41.0, 54.0)
    let yl = rgba(252.0, 209.0, 22.0)
    let gr = rgba(0.0, 185.0, 72.0)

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

    // F1 Cockpit Frame Overdrive Pulse + Senna Helmet Speed Streaks
    let pulse = 0.55 + 0.45 * dSin(nt * 24.0)
    canvas.drawPill(rect: DashRect(x: 404.0, y: 64.0, width: 604.0, height: 390.0), fill: rgba(0.0, 0.0, 0.0, 0.0), stroke: withAlpha(rd, 0.90 * nm * pulse), radius: 22.0)
    var i = 0
    while i < 10 {
        let ph = dRem(nt * (2.0 + hashUnit(i + 2, 11)) + hashUnit(i + 6, 17), 1.0)
        let y = 76.0 + toDouble(i) * 38.0
        let x = 404.0 + ph * 640.0 - 120.0
        let c = i % 3 == 0 ? yl : (i % 3 == 1 ? rd : gr)
        canvas.drawLine(x1: dMax(416.0, x), y1: y, x2: dMin(996.0, x + 130.0), y2: y, color: withAlpha(c, 0.72 * nm * dSin(mpPi * ph)), width: 2.8, cap: DashLineCap.round)
        i = i + 1
    }
    canvas.restore()
}
