// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// TRANSIT v1.0 — Night Transit Network Cluster for ZEEHO AE5i (1024x480)
// near-black network map · three transit lines + station rings + route badge · right-anchored 238px numeral
// music stage (90% numeral stays right) · line-sweep sport cinema · express-line nitro

import Foundation

// @ninebot-theme
// id: transit
// name: TRANSIT
// shortTag: TRANSIT
// subtitle: 夜间线路图 · 03 号线主干 · 站点圆点 · 线路徽章 · 干线冲刺氮气
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: transit, network, graphic, gear, music
// entry: drawTransitTheme
// nitroEntry: drawTransitNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let trRad: Double = 0.017453292519943295
private let trTau: Double = 6.283185307179586
private let trPi: Double = 3.141592653589793

private let trPalette = DashThemePalette(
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

// MARK: - 7 档解析（逐项显式判断：-3=P / -2=H / -1=R / 0=N / 1=ASSIST / 2=ECO / 3=STREET / 4=ZEEHO SPORT）
// 返回内部 mode：-2=PARK, 0=HILL HOLD, 5=NEUTRAL, -1=REVERSE, 1..4=正向档

private func trModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func trMode(_ ctx: DashThemeContext) -> Int {
    return trModeFromGear(ctx.effectiveGear)
}

private func trAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func trName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func trRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func trLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func trLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func trLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func trMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func trMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func trFmtMMSS(_ totalSec: Double) -> String {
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



private func trPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func trPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func trSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func trSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func trDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func trRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func trTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func trQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func trQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func trHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func trSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        trPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                trPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            trPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func trSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        trQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            trQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func trBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        canvas.fillRect(rect: DashRect(x: x + toDouble(i) * (sw + gap), y: y, width: sw, height: h), color: rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            if halo > 0.01 {
                canvas.fillRect(rect: DashRect(x: bx - 0.6, y: y - 1.5, width: sw + 1.2, height: h + 3.0), color: withAlpha(negCol, 0.20 * alpha * halo))
            }
            canvas.fillRect(rect: DashRect(x: bx, y: y, width: sw, height: h), color: withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.50 * t * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            if halo > 0.01 {
                canvas.fillRect(rect: DashRect(x: bx - 0.6, y: y - 1.5, width: sw + 1.2, height: h + 3.0), color: withAlpha(col, 0.18 * alpha * halo))
            }
            canvas.fillRect(rect: DashRect(x: bx, y: y, width: sw, height: h), color: withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}

// 斜切双极条
private func trBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        trQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            trQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            trQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}



// ===========================================================================
// 数值右锚家族共享骨架（7 档主/副色、数据行、音乐态左条与中栏、主入口）
// ===========================================================================

private func trC1(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148, 168, 192) }
    if (mode == 0 || mode == 5) { return rgba(56, 178, 255) }
    if mode == -1 { return rgba(255, 122, 28) }
    if mode == 1 { return rgba(154, 166, 182) }
    if mode == 2 { return rgba(34, 232, 188) }
    if mode == 3 { return rgba(255, 75, 62) }
    if mode == 4 { return rgba(139, 108, 255) }
    return rgba(255, 75, 62)
}

private func trC2(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(130, 145, 170) }
    if (mode == 0 || mode == 5) { return rgba(150, 215, 255) }
    if mode == -1 { return rgba(255, 175, 95) }
    if mode == 1 { return rgba(185, 192, 202) }
    if mode == 2 { return rgba(125, 240, 205) }
    if mode == 3 { return rgba(255, 140, 120) }
    if mode == 4 { return rgba(175, 150, 255) }
    return rgba(255, 140, 120)
}

// 主字：正向档显示速度数字，锁止档显示 P / H / N / R
private func trBig(_ s: TelemetrySnapshot, _ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return dashboardSpeedText(s)
}

private func trBigCaption(_ mode: Int) -> String {
    if mode == -2 { return "PARK · LOCKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    return "KM/H"
}

private func trRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double, _ ls: Double, _ vs: Double, _ kern: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: ls, weight: DashFontWeight.semibold, color: withAlpha(labCol, alpha), align: DashTextAlign.left, kern: kern)
    canvas.drawText(text: value, x: xr, y: y, size: vs, weight: DashFontWeight.bold, color: withAlpha(valCol, alpha), align: DashTextAlign.right)
}

private func trPowerText(_ kw: Double) -> String {
    return "\(fmt1(kw)) kW"
}

private func trRangeText(_ s: TelemetrySnapshot) -> String {
    var out: String = "--"
    if let rk = s.vehicleRangeKm { out = "\(fmt0(rk)) km" }
    return out
}

private func trBattText(_ ctx: DashThemeContext) -> String {
    if !ctx.battery.hasData { return "--" }
    return ctx.battery.percentText
}

// ---------- 音乐态左条（保留 电量% / 续航 / 功率 / 电压 / 行程 / 时钟） ----------
private func trMusicStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, panel: DashColor, stroke: DashColor, ink: DashColor, sub: DashColor) {
    let x0 = 22.0 - (1.0 - alpha) * 22.0
    let y0 = 24.0
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    if panel.a > 0.01 {
        canvas.drawSolidCard(rect: DashRect(x: x0, y: y0, width: 214.0, height: 432.0), fill: withAlpha(panel, panel.a * alpha), stroke: withAlpha(stroke, stroke.a * alpha), radius: 12.0)
    }
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 22.0, width: 4.0, height: 14.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: "NOW PLAYING", x: x0 + 30.0, y: y0 + 29.0, size: 10.0, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.2)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: trName(mode), x: x0 + 18.0, y: y0 + 58.0, size: 22.0, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.left, kern: 0.8)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "GEAR \(fmtInt2(gearRaw)) · LYRIC", x: x0 + 18.0, y: y0 + 84.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 100.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))

    let pct = toDouble(ctx.battery.percent ?? 0.0)
    let low = ctx.battery.hasData && pct <= 15.0
    let pctCol = low ? rgba(255.0, 74.0, 88.0) : ink
    canvas.drawText(text: "BATTERY", x: x0 + 18.0, y: y0 + 120.0, size: 10.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: trBattText(ctx), x: x0 + 18.0, y: y0 + 150.0, size: 30.0, weight: DashFontWeight.heavy, color: withAlpha(pctCol, alpha), align: DashTextAlign.left, kern: 0.4)
    canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: 178.0, height: 4.0), fill: withAlpha(sub, 0.30 * alpha), stroke: noCol, radius: 2.0)
    if pct > 1.0 {
        let fw = dMax(4.0, 178.0 * dClamp(pct / 100.0, 0.0, 1.0))
        canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: fw, height: 4.0), fill: withAlpha(accent, alpha), stroke: noCol, radius: 2.0)
    }

    trRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 208.0, "RANGE", trRangeText(s), sub, ink, alpha, 10.0, 16.0, 1.6)
    trRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 238.0, "POWER", trPowerText(kw), sub, isRegen ? accent : ink, alpha, 10.0, 16.0, 1.6)
    trRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 268.0, "VOLT", ctx.battery.voltageText ?? "--", sub, ink, alpha, 10.0, 16.0, 1.6)
    trRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 298.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", sub, ink, alpha, 10.0, 16.0, 1.6)

    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 326.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0 + 18.0, y: y0 + 402.0, size: 20.0, weight: DashFontWeight.heavy, color: withAlpha(ink, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8)
}

// ---------- 音乐态中栏（封面 / 歌名 / 大字歌词 / 进度；style 0 无板 1 圆角卡 2 直角板） ----------
private func trMusicStage(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, accent: DashColor, accent2: DashColor, alpha: Double, t: Double, wrapU: Int, ink: DashColor, sub: DashColor, panel: DashColor, stroke: DashColor, style: Int) {
    let px = 256.0
    let pw = 462.0
    let x0 = 274.0
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    if style != 0 {
        canvas.drawSolidCard(rect: DashRect(x: px, y: 24.0, width: pw, height: 432.0), fill: withAlpha(panel, alpha), stroke: withAlpha(stroke, alpha), radius: style == 1 ? 14.0 : 2.0)
    }
    canvas.fillRect(rect: DashRect(x: x0, y: 42.0, width: 4.0, height: 14.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: "NOW PLAYING", x: x0 + 12.0, y: 49.0, size: 10.0, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.4)
    canvas.drawText(text: "BLUETOOTH · LYRIC", x: x0 + 430.0, y: 49.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, 0.9 * alpha), align: DashTextAlign.right, kern: 1.8)

    // 封面
    let asz = 92.0 * u
    let ax = x0
    let ay = 70.0
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: ax + asz * 0.5, cy: ay + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawSolidCard(rect: DashRect(x: ax, y: ay, width: asz, height: asz), fill: withAlpha(mixColor(panel, accent2, 0.24), alpha), stroke: withAlpha(stroke, alpha), radius: 8.0)
        canvas.drawArc(cx: ax + asz * 0.5, cy: ay + asz * 0.5, radius: asz * 0.30, startDeg: 0.0, endDeg: 360.0, color: withAlpha(accent, 0.80 * alpha), lineWidth: 2.0 * u, cap: DashLineCap.butt)
        canvas.drawArc(cx: ax + asz * 0.5, cy: ay + asz * 0.5, radius: asz * 0.19, startDeg: 0.0, endDeg: 360.0, color: withAlpha(ink, 0.30 * alpha), lineWidth: 1.2 * u, cap: DashLineCap.butt)
        canvas.fillCircle(cx: ax + asz * 0.5, cy: ay + asz * 0.5, radius: asz * 0.05, color: withAlpha(accent, alpha))
    }

    // 歌名 / 歌手
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let titleLine = strWrapLine(titleRaw, 12, 0)
    let artistLine = strWrapLine(s.mediaArtist, 16, 0)
    if strLen(titleLine) > 0 {
        canvas.drawText(text: titleLine, x: x0 + 106.0, y: 96.0, size: 19.0 * u, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.left)
    }
    if strLen(artistLine) > 0 {
        canvas.drawText(text: artistLine, x: x0 + 106.0, y: 124.0, size: 12.0 * u, weight: DashFontWeight.medium, color: withAlpha(sub, alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
    // 律动条
    var ei = 0
    while ei < 5 {
        let eh = 4.0 + 12.0 * dAbs(dSin(t * 3.3 + toDouble(ei) * 1.3))
        canvas.fillRect(rect: DashRect(x: x0 + 388.0 + toDouble(ei) * 7.0, y: 124.0 - eh, width: 3.0, height: eh), color: withAlpha(accent, 0.85 * alpha))
        ei = ei + 1
    }

    // 进度
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    let px0 = x0 + 106.0
    let pwid = 322.0
    let py = 150.0
    canvas.drawPill(rect: DashRect(x: px0, y: py, width: pwid, height: 3.0), fill: withAlpha(sub, 0.34 * alpha), stroke: noCol, radius: 1.5)
    if prog > 0.004 {
        canvas.drawPill(rect: DashRect(x: px0, y: py, width: dMax(3.0, pwid * prog), height: 3.0), fill: withAlpha(accent, alpha), stroke: noCol, radius: 1.5)
        canvas.fillCircle(cx: px0 + pwid * prog, cy: py + 1.5, radius: 3.2 * u, color: withAlpha(ink, alpha))
    }
    canvas.drawText(text: trFmtMMSS(s.mediaDurationSec * prog), x: px0, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.5)
    canvas.drawText(text: trFmtMMSS(s.mediaDurationSec), x: px0 + pwid, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.5)

    canvas.fillRect(rect: DashRect(x: x0, y: 190.0, width: 430.0, height: 1.0), color: withAlpha(sub, 0.28 * alpha))

    // 上一句 + 当前歌词
    let prev = ctx.fx.previousMediaTitle
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lyricFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.40, 0.0, 1.0))
    let lyricY = (1.0 - lyricFade) * 10.0
    let lyricA = alpha * (0.25 + 0.75 * lyricFade)
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 24, 0), x: x0, y: 214.0, size: 12.5 * u, weight: DashFontWeight.medium, color: withAlpha(sub, 0.62 * alpha), align: DashTextAlign.left)
    }
    let line0 = strWrapLine(lyric, wrapU, 0)
    let line1 = strWrapLine(lyric, wrapU, 1)
    canvas.setFontDesign(design: DashFontDesign.standard)
    if strLen(line0) > 0 {
        canvas.drawText(text: line0, x: x0, y: 278.0 + lyricY, size: 27.0 * u, weight: DashFontWeight.heavy, color: withAlpha(ink, lyricA), align: DashTextAlign.left, glowColor: withAlpha(accent, 0.34 * lyricA))
    }
    if strLen(line1) > 0 {
        canvas.drawText(text: line1, x: x0, y: 320.0 + lyricY, size: 27.0 * u, weight: DashFontWeight.heavy, color: withAlpha(ink, 0.94 * alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)

    canvas.fillRect(rect: DashRect(x: x0, y: 376.0, width: 430.0, height: 1.0), color: withAlpha(sub, 0.28 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0, y: 406.0, size: 20.0 * u, weight: DashFontWeight.heavy, color: withAlpha(ink, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "行程 \(fmt1(s.displayedTripDistanceKm)) km · 均速 \(roundInt(s.avgSpeedKmh)) km/h", x: x0 + 430.0, y: 406.0, size: 12.0 * u, weight: DashFontWeight.medium, color: withAlpha(sub, 0.92 * alpha), align: DashTextAlign.right)
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

// ---------- 主入口 ----------
public func drawTransitTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "transit", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let u = dMin(sx, sy)
    let mode = trMode(ctx)
    let accent = trC1(mode)
    let accent2 = trC2(mode)
    let gearName = trName(mode)
    let gearRaw = trRaw(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawWatts = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let activeWatts = hasPower ? rawWatts : 0.0
    let smoothWatts = hasPower ? ctx.fx.powerDialWattsSmooth + (activeWatts - ctx.fx.powerDialWattsSmooth) * 0.4 : 0.0
    let kw = smoothWatts / 1000.0
    let isRegen = hasPower && kw < -0.03
    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let sFrac = dClamp(s.speedKmh / dMax(25.0, s.maxScaleKmh), 0.0, 1.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(11.0, 14.0, 19.0))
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

    trBg(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearRaw, kw, isRegen, musicMix, t, nm, sFrac)
    trNumeral(canvas, s, mode, accent, accent2, musicMix, t, nm)

    let aR = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aR > 0.01 {
        trLeft(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearName, gearRaw, kw, isRegen, aR, t)
    }
    let aM = smoothstep(dClamp(musicMix / 0.7, 0.0, 1.0))
    if aM > 0.01 {
        trStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearName, gearRaw, kw, isRegen, aM, t)
        trLyric(canvas, ctx, s, sx, sy, u, mode, accent, accent2, aM, t)
    }

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        trCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

// ---------- 轨道 / 圆弧小工具（指针与弧线共用） ----------
private func trRad2(_ deg: Double) -> Double {
    return deg * 0.017453292519943295
}

private func trPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos(trRad2(deg))
}

private func trPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin(trRad2(deg))
}

private func trFrac(_ v: Double) -> Double {
    return v - toDouble(floorInt(v))
}

private func trHash(_ i: Int) -> Double {
    return hashUnit(i, 7)
}

private func trArcLine(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0, endDeg: a1, color: col, lineWidth: w, cap: cap)
}


// ===========================================================================
// TRANSIT · 线路图 — 夜间交通线路网 / 彩色线路 + 站点圆点 + 线路徽章
// 右侧 238px 巨型速度字（音乐态 90% 仍居右）· 1.2s 线路展开过场 · 干线冲刺氮气
// ===========================================================================


private func trSeg4(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ col: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: col, width: w, cap: DashLineCap.round)
    canvas.drawLine(x1: x2, y1: y2, x2: x3, y2: y3, color: col, width: w, cap: DashLineCap.round)
    canvas.fillCircle(cx: x2, cy: y2, radius: w * 0.5, color: col)
    canvas.drawLine(x1: x3, y1: y3, x2: x4, y2: y4, color: col, width: w, cap: DashLineCap.round)
    canvas.fillCircle(cx: x3, cy: y3, radius: w * 0.5, color: col)
}

private func trSeg3(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ col: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: col, width: w, cap: DashLineCap.round)
    canvas.drawLine(x1: x2, y1: y2, x2: x3, y2: y3, color: col, width: w, cap: DashLineCap.round)
    canvas.fillCircle(cx: x2, cy: y2, radius: w * 0.5, color: col)
}

private func trStation(canvas: DashCanvas, _ x: Double, _ y: Double, _ bg: DashColor, _ col: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: 8.0, color: bg)
    canvas.drawArc(cx: x, cy: y, radius: 8.0, startDeg: 0.0, endDeg: 360.0, color: col, lineWidth: 3.2, cap: DashLineCap.butt)
}

private func trLegend(canvas: DashCanvas, _ x: Double, _ y: Double, _ col: DashColor, _ text: String, _ on: Bool, _ alpha: Double) {
    canvas.fillCircle(cx: x, cy: y, radius: 5.0, color: withAlpha(col, (on ? 1.0 : 0.55) * alpha))
    let c = on ? rgba(226.0, 232.0, 242.0, alpha) : rgba(139.0, 150.0, 168.0, alpha)
    canvas.drawText(text: text, x: x + 13.0, y: y, size: 11.5, weight: DashFontWeight.semibold, color: c, align: DashTextAlign.left, kern: 2.0)
}

// ---------- 背景 ----------
private func trBg(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, musicMix: Double, t: Double, nm: Double, sFrac: Double) {
    let bg = rgba(11.0, 14.0, 19.0)
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: bg)
    var gx = 0
    while gx < 26 {
        canvas.fillRect(rect: DashRect(x: 24.0 + toDouble(gx) * 40.0, y: 0.0, width: 1.0, height: 480.0), color: rgba(128.0, 148.0, 178.0, 0.045))
        gx = gx + 1
    }
    var gy = 0
    while gy < 12 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: toDouble(gy) * 40.0, width: 1024.0, height: 1.0), color: rgba(128.0, 148.0, 178.0, 0.045))
        gy = gy + 1
    }
    canvas.drawRadialGradient(cx: 890.0, cy: 236.0, radius: 330.0, colors: [withAlpha(accent, 0.115 + 0.08 * nm), rgba(11.0, 14.0, 19.0, 0.0)], locations: [0.0, 1.0])
    canvas.drawRadialGradient(cx: 60.0, cy: 440.0, radius: 300.0, colors: [withAlpha(accent2, 0.06), rgba(11.0, 14.0, 19.0, 0.0)], locations: [0.0, 1.0])

    let dimA = 1.0 - 0.55 * musicMix
    let teal = rgba(46.0, 211.0, 198.0)
    let yellow = rgba(255.0, 210.0, 63.0)
    let violet = rgba(139.0, 108.0, 255.0)
    // 三条夜间线路
    trSeg4(canvas, 470.0, 430.0, 690.0, 430.0, 770.0, 350.0, 1040.0, 350.0, withAlpha(mixColor(yellow, accent2, 0.35), 0.92 * dimA), 8.0)
    trSeg4(canvas, 520.0, 58.0, 812.0, 58.0, 890.0, 136.0, 1040.0, 136.0, withAlpha(mixColor(teal, accent, 0.25), 0.85 * dimA), 8.0)
    trSeg3(canvas, 600.0, 492.0, 730.0, 386.0, 892.0, 386.0, withAlpha(violet, 0.72 * dimA), 6.0)
    // 站点
    trStation(canvas, 690.0, 430.0, bg, mixColor(yellow, accent2, 0.35))
    trStation(canvas, 770.0, 350.0, bg, mixColor(yellow, accent2, 0.35))
    trStation(canvas, 560.0, 58.0, bg, mixColor(teal, accent, 0.25))
    trStation(canvas, 812.0, 58.0, bg, mixColor(teal, accent, 0.25))
    trStation(canvas, 890.0, 136.0, bg, mixColor(teal, accent, 0.25))
    trStation(canvas, 730.0, 386.0, bg, violet)
    // 线路上的夜班车光点（环境律动）
    let ph = trFrac(t * 0.085)
    let tx = 530.0 + ph * 282.0
    let tOn = (ph > 0.02 && ph < 0.98) ? 1.0 : 0.0
    canvas.fillCircle(cx: tx, cy: 58.0, radius: 5.0 * tOn, color: withAlpha(bg, tOn))
    canvas.drawArc(cx: tx, cy: 58.0, radius: 5.0 * tOn, startDeg: 0.0, endDeg: 360.0, color: withAlpha(rgba(255.0, 255.0, 255.0), 0.95 * dimA * tOn), lineWidth: 3.0, cap: DashLineCap.butt)
    let ph2 = trFrac(t * 0.06 + 0.4)
    let dy = 430.0 - ph2 * 80.0
    let dx2 = 690.0 + ph2 * 80.0
    let tOn2 = (ph2 > 0.03 && ph2 < 0.35) ? 1.0 : 0.0
    canvas.fillCircle(cx: dx2, cy: dy, radius: 4.6 * tOn2, color: withAlpha(bg, tOn2))
    canvas.drawArc(cx: dx2, cy: dy, radius: 4.6 * tOn2, startDeg: 0.0, endDeg: 360.0, color: withAlpha(rgba(255.0, 255.0, 255.0), 0.9 * dimA * tOn2), lineWidth: 2.6, cap: DashLineCap.butt)
}

// ---------- 巨型速度字（右锚 238px → 音乐态 214px） ----------
private func trNumeral(canvas: DashCanvas, s: TelemetrySnapshot, mode: Int, accent: DashColor, accent2: DashColor, musicMix: Double, t: Double, nm: Double) {
    let big = trBig(s, mode)
    let size = 238.0 * dLerp(1.0, 0.9, musicMix)
    let xR = 980.0
    let yC = 210.0
    let paper = rgba(246.0, 248.0, 251.0, 1.0)
    let bgc = rgba(11.0, 14.0, 19.0, 1.0)
    let dx = nm * 4.0 * dSin(t * 21.0)
    if nm > 0.02 {
        canvas.drawText(text: big, x: xR + 9.0 * nm - dx, y: yC, size: size, weight: DashFontWeight.heavy, color: withAlpha(accent2, 0.55 * nm), align: DashTextAlign.right, kern: -4.0, glowColor: withAlpha(accent2, 0.5 * nm))
        canvas.drawText(text: big, x: xR - 9.0 * nm - dx, y: yC, size: size, weight: DashFontWeight.heavy, color: withAlpha(accent, 0.55 * nm), align: DashTextAlign.right, kern: -4.0, glowColor: withAlpha(accent, 0.5 * nm))
    }
    canvas.drawText(text: big, x: xR + dx, y: yC, size: size, weight: DashFontWeight.heavy, color: bgc, align: DashTextAlign.right, kern: -4.0, strokeColor: bgc, strokeWidthPercent: -9.0)
    canvas.drawText(text: big, x: xR + dx, y: yC, size: size, weight: DashFontWeight.heavy, color: paper, align: DashTextAlign.right, kern: -4.0, glowColor: withAlpha(accent, 0.30 + 0.35 * nm))

    if mode >= 1 && mode <= 4 {
        canvas.drawPill(rect: DashRect(x: 852.0, y: 330.0, width: 124.0, height: 34.0), fill: bgc, stroke: withAlpha(accent, 0.95), radius: 17.0)
        canvas.drawText(text: "KM/H", x: 914.0, y: 347.0, size: 14.0, weight: DashFontWeight.bold, color: withAlpha(accent, 1.0), align: DashTextAlign.center, kern: 4.0)
    } else {
        canvas.drawPill(rect: DashRect(x: 742.0, y: 330.0, width: 234.0, height: 34.0), fill: bgc, stroke: withAlpha(accent, 0.95), radius: 17.0)
        canvas.drawText(text: trBigCaption(mode), x: 859.0, y: 347.0, size: 13.0, weight: DashFontWeight.bold, color: withAlpha(accent, 1.0), align: DashTextAlign.center, kern: 3.0)
    }
    // 速度刻度短线（右缘）
    let n = 14
    let lit = roundInt(dClamp(s.speedKmh / dMax(25.0, s.maxScaleKmh), 0.0, 1.0) * toDouble(n))
    var i = 0
    while i < n {
        let hh = i < lit ? 12.0 : 7.0
        let col = i < lit ? withAlpha(accent, 0.95) : rgba(120.0, 134.0, 156.0, 0.45)
        canvas.fillRect(rect: DashRect(x: 994.0, y: 392.0 + toDouble(i) * 5.6 - hh * 0.5, width: hh * 0.5 + 4.0, height: 3.0), color: col)
        i = i + 1
    }
}

// ---------- 骑行态左栏：03 号线主干（徽章 + 档位 + 五站数据 + 底部图例） ----------
private func trLeft(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    let paper = rgba(246.0, 248.0, 251.0, alpha)
    let sub = rgba(152.0, 163.0, 181.0, alpha)
    let dim = rgba(124.0, 135.0, 152.0, alpha)
    let xL = 48.0 - (1.0 - alpha) * 18.0
    let teal = rgba(46.0, 211.0, 198.0)
    let yellow = rgba(255.0, 210.0, 63.0)
    let violet = rgba(139.0, 108.0, 255.0)

    canvas.drawText(text: "MUSE TRANSIT · AE5i NETWORK / NIGHT SERVICE", x: xL, y: 40.0, size: 11.5, weight: DashFontWeight.semibold, color: dim, align: DashTextAlign.left, kern: 3.0)

    // 线路徽章
    let bx = 72.0
    let by = 94.0
    canvas.fillCircle(cx: bx, cy: by, radius: 21.0 * u, color: withAlpha(accent, alpha))
    canvas.drawArc(cx: bx, cy: by, radius: 25.0 * u, startDeg: 0.0, endDeg: 360.0, color: withAlpha(accent, 0.35 * alpha), lineWidth: 1.6, cap: DashLineCap.butt)
    let code = gearRaw > 0 ? fmtInt2(gearRaw) : trLetter(mode)
    canvas.drawText(text: code, x: bx, y: by, size: 18.0 * u, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, alpha), align: DashTextAlign.center, kern: 0.6)
    canvas.drawLine(x1: bx + 25.0, y1: by, x2: 100.0, y2: by, color: withAlpha(accent, alpha), width: 4.0, cap: DashLineCap.round)

    // 档位名
    canvas.setFontDesign(design: DashFontDesign.standard)
    let gs = gearName == "ZEEHO SPORT" ? 38.0 : 46.0
    canvas.drawText(text: gearName, x: 106.0, y: 96.0, size: gs * u, weight: DashFontWeight.heavy, color: paper, align: DashTextAlign.left, kern: 2.4)
    canvas.setFontDesign(design: DashFontDesign.mecha)

    // 主干线 + 站点
    canvas.drawLine(x1: 72.0, y1: 136.0, x2: 72.0, y2: 402.0, color: withAlpha(accent, alpha), width: 9.0, cap: DashLineCap.round)
    let bgc = rgba(11.0, 14.0, 19.0, alpha)
    var i = 0
    while i < 5 {
        let y = 178.0 + toDouble(i) * 52.0
        trStation(canvas, 72.0, y, bgc, paper)
        if i == 0 {
            canvas.drawText(text: "BATTERY", x: 100.0, y: y, size: 12.5, weight: DashFontWeight.semibold, color: sub, align: DashTextAlign.left, kern: 2.4)
            canvas.drawText(text: trBattText(ctx), x: 440.0, y: y, size: 22.0, weight: DashFontWeight.bold, color: paper, align: DashTextAlign.right)
        }
        if i == 1 {
            canvas.drawText(text: "RANGE", x: 100.0, y: y, size: 12.5, weight: DashFontWeight.semibold, color: sub, align: DashTextAlign.left, kern: 2.4)
            canvas.drawText(text: trRangeText(s), x: 440.0, y: y, size: 22.0, weight: DashFontWeight.bold, color: paper, align: DashTextAlign.right)
        }
        if i == 2 {
            canvas.drawText(text: "POWER", x: 100.0, y: y, size: 12.5, weight: DashFontWeight.semibold, color: sub, align: DashTextAlign.left, kern: 2.4)
            canvas.drawText(text: trPowerText(kw), x: 440.0, y: y, size: 22.0, weight: DashFontWeight.bold, color: isRegen ? teal : paper, align: DashTextAlign.right)
        }
        if i == 3 {
            canvas.drawText(text: "VOLT", x: 100.0, y: y, size: 12.5, weight: DashFontWeight.semibold, color: sub, align: DashTextAlign.left, kern: 2.4)
            canvas.drawText(text: ctx.battery.voltageText ?? "--", x: 440.0, y: y, size: 22.0, weight: DashFontWeight.bold, color: paper, align: DashTextAlign.right)
        }
        if i == 4 {
            canvas.drawText(text: "TRIP", x: 100.0, y: y, size: 12.5, weight: DashFontWeight.semibold, color: sub, align: DashTextAlign.left, kern: 2.4)
            canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: 440.0, y: y, size: 22.0, weight: DashFontWeight.bold, color: paper, align: DashTextAlign.right)
        }
        i = i + 1
    }

    // 底部档位图例
    trLegend(canvas, 54.0, 442.0, rgba(154.0, 166.0, 182.0), "01 ASSIST", gearRaw == 1, alpha)
    trLegend(canvas, 176.0, 442.0, rgba(34.0, 232.0, 188.0), "02 ECO", gearRaw == 2, alpha)
    trLegend(canvas, 280.0, 442.0, withAlpha(accent, 1.0), "03 STREET", gearRaw == 3, alpha)
    trLegend(canvas, 402.0, 442.0, violet, "04 SPORT", gearRaw == 4, alpha)
}

private func trStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    trMusicStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearRaw, kw, isRegen, alpha, rgba(13.0, 17.0, 24.0, 0.94), rgba(128.0, 148.0, 178.0, 0.24), rgba(246.0, 248.0, 251.0, 1.0), rgba(140.0, 152.0, 172.0, 1.0))
}

private func trLyric(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, alpha: Double, t: Double) {
    trMusicStage(canvas, ctx, s, sx, sy, u, accent, accent2, alpha, t, 18, rgba(246.0, 248.0, 251.0, 1.0), rgba(140.0, 152.0, 172.0, 1.0), rgba(13.0, 17.0, 24.0, 0.95), rgba(128.0, 148.0, 178.0, 0.26), 1)
}

// ---------- SPORT 切档过场（1.2s）：三条线路展开 → 站徽 + ZEEHO SPORT → 收束 ----------
private func trCinema(canvas: DashCanvas, _ el: Double) {
    let bg = rgba(8.0, 10.0, 14.0)
    let red = rgba(255.0, 75.0, 62.0)
    let teal = rgba(46.0, 211.0, 198.0)
    let yellow = rgba(255.0, 210.0, 63.0)
    let violet = rgba(139.0, 108.0, 255.0)
    let paper = rgba(246.0, 248.0, 251.0)
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 1.0) / 0.2, 0.0, 1.0))
    let a = aIn * aOut
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: withAlpha(bg, 0.88 * a))

    let p1 = smoothstep(dClamp(el / 0.34, 0.0, 1.0)) * aOut
    let w1 = 1024.0 * p1
    canvas.fillRect(rect: DashRect(x: 0.0, y: 152.0, width: w1, height: 9.0), color: withAlpha(teal, 0.95))
    canvas.fillRect(rect: DashRect(x: 1024.0 - w1, y: 320.0, width: w1, height: 9.0), color: withAlpha(yellow, 0.95))
    canvas.fillRect(rect: DashRect(x: 512.0 - 512.0 * p1, y: 236.0, width: 1024.0 * p1, height: 7.0), color: withAlpha(violet, 0.9))

    let p2 = smoothstep(dClamp((el - 0.18) / 0.26, 0.0, 1.0)) * aOut
    let slide = (1.0 - p2) * 54.0
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "ZEEHO", x: 512.0 - slide, y: 198.0, size: 92.0, weight: DashFontWeight.heavy, color: rgba(246.0, 248.0, 251.0, p2), align: DashTextAlign.center, kern: 16.0, glowColor: withAlpha(teal, 0.35 * p2))
    canvas.drawText(text: "SPORT", x: 512.0 + slide, y: 294.0, size: 126.0, weight: DashFontWeight.heavy, color: withAlpha(red, p2), align: DashTextAlign.center, kern: 12.0, glowColor: withAlpha(red, 0.42 * p2))
    canvas.setFontDesign(design: DashFontDesign.mecha)

    let p3 = smoothstep(dClamp((el - 0.26) / 0.22, 0.0, 1.0)) * aOut
    var i = 0
    while i < 6 {
        let sx2 = 137.0 + toDouble(i) * 150.0
        canvas.fillCircle(cx: sx2, cy: 152.0, radius: 8.5, color: withAlpha(bg, p3))
        canvas.drawArc(cx: sx2, cy: 152.0, radius: 8.5, startDeg: 0.0, endDeg: 360.0, color: withAlpha(teal, p3), lineWidth: 3.2, cap: DashLineCap.butt)
        canvas.fillCircle(cx: sx2, cy: 320.0, radius: 8.5, color: withAlpha(bg, p3))
        canvas.drawArc(cx: sx2, cy: 320.0, radius: 8.5, startDeg: 0.0, endDeg: 360.0, color: withAlpha(yellow, p3), lineWidth: 3.2, cap: DashLineCap.butt)
        i = i + 1
    }
    canvas.fillCircle(cx: 512.0, cy: 240.0, radius: 31.0, color: withAlpha(bg, p3))
    canvas.drawArc(cx: 512.0, cy: 240.0, radius: 31.0, startDeg: 0.0, endDeg: 360.0, color: withAlpha(red, p3), lineWidth: 4.0, cap: DashLineCap.butt)
    canvas.drawText(text: "04", x: 512.0, y: 240.0, size: 24.0, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, p3), align: DashTextAlign.center)

    canvas.drawText(text: "GEAR 04 · ZEEHO SPORT · NEXT STOP", x: 512.0, y: 392.0, size: 14.0, weight: DashFontWeight.semibold, color: rgba(246.0, 248.0, 251.0, 0.92 * p3), align: DashTextAlign.center, kern: 4.0)
}

// ---------- 氮气：三条干线冲刺 + 站环脉冲 + 速度光条（零灯柱） ----------
public func drawTransitNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let mode = trModeFromGear(ctx.s.vehicleGear)
    let acc = trC1(mode)
    let acc2 = trC2(mode)
    let nt = ctx.fx.effectTime
    let violet = rgba(139.0, 108.0, 255.0)
    let paper = rgba(246.0, 248.0, 251.0)
    let pi = 3.141592653589793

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

    // 三条干线向右冲刺
    var k = 0
    while k < 3 {
        let yy = k == 0 ? 54.0 : (k == 1 ? 236.0 : 428.0)
        let col = k == 0 ? acc2 : (k == 1 ? acc : violet)
        let w = k == 1 ? 12.0 : 7.0
        let ph = trFrac(nt * 1.55 + toDouble(k) * 0.31)
        let xr = -380.0 + ph * 1420.0
        let xl = xr - 560.0
        let c0 = k == 1 ? dMax(462.0, xl) : dMax(0.0, xl)
        let c1 = dMin(1024.0, xr)
        if c1 > c0 + 2.0 {
            canvas.drawLine(x1: c0, y1: yy, x2: c1, y2: yy, color: withAlpha(col, 0.92 * nm), width: w, cap: DashLineCap.round)
        }
        k = k + 1
    }

    // 右区站点圆环脉冲
    var r = 0
    while r < 4 {
        let rr = 82.0 + toDouble(r) * 62.0 + trFrac(nt * 0.85) * 34.0
        let ra = nm * (1.0 - toDouble(r) * 0.19) * 0.5
        canvas.drawArc(cx: 900.0, cy: 238.0, radius: rr, startDeg: 0.0, endDeg: 360.0, color: withAlpha(paper, ra), lineWidth: 2.0, cap: DashLineCap.butt)
        r = r + 1
    }

    // 车辆光条
    var i = 0
    while i < 10 {
        let ph = trFrac(nt * (1.1 + trHash(i + 2) * 1.15) + trHash(i + 9))
        let y = 80.0 + toDouble(i) * 34.0 + (trHash(i + 4) - 0.5) * 14.0
        let x = -120.0 + ph * 1280.0
        let len = 90.0 + 160.0 * trHash(i + 5)
        let a = nm * 0.62 * dSin(pi * ph)
        if a > 0.02 {
            let col = i % 3 == 0 ? paper : (i % 3 == 1 ? acc : acc2)
            canvas.fillRect(rect: DashRect(x: x, y: y, width: len, height: i % 4 == 0 ? 3.2 : 1.8), color: withAlpha(col, a))
        }
        i = i + 1
    }

    // 上下灯带
    canvas.fillRect(rect: DashRect(x: 24.0, y: 10.0, width: 976.0 * nm, height: 3.0), color: withAlpha(acc, 0.95 * nm))
    canvas.fillRect(rect: DashRect(x: 24.0, y: 467.0, width: 976.0 * nm, height: 3.0), color: withAlpha(acc2, 0.95 * nm))

    if nt >= 0.0 && nt < 0.14 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(246.0, 248.0, 251.0, (1.0 - nt / 0.14) * 0.24))
    }
    canvas.restore()
}
