// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// LIVERY v1.0 — Racing-Livery Plate Cluster for ZEEHO AE5i (1024x480)
// deep navy + signal-orange diagonal band + white number plate with skewed navy numeral
// scrolling checkered flag bottom · music stage (plate shrinks, 90% numeral) · diagonal band cinema · slanted-band nitro

import Foundation

// @ninebot-theme
// id: livery
// name: LIVERY
// shortTag: LIVERY
// subtitle: 赛车涂装 · 深海军蓝 + 信号橙斜带 · 白色号牌 + 斜切速度字 · 方格旗
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: racing, livery, gear, music, bold
// entry: drawLiveryTheme
// nitroEntry: drawLiveryNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let lvRad: Double = 0.017453292519943295
private let lvTau: Double = 6.283185307179586
private let lvPi: Double = 3.141592653589793

private let lvPalette = DashThemePalette(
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

private func lvModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func lvMode(_ ctx: DashThemeContext) -> Int {
    return lvModeFromGear(ctx.effectiveGear)
}

private func lvAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func lvName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func lvRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func lvLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func lvLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func lvLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func lvMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func lvMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func lvFmtMMSS(_ totalSec: Double) -> String {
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



private func lvPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func lvPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func lvSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func lvSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func lvDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func lvRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func lvTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func lvQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func lvQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func lvHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func lvSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        lvPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                lvPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            lvPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func lvSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        lvQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            lvQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func lvBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func lvBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        lvQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            lvQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            lvQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}



// ===========================================================================
// 数值右锚家族共享骨架（7 档主/副色、数据行、音乐态左条与中栏、主入口）
// ===========================================================================

private func lvC1(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148, 168, 192) }
    if (mode == 0 || mode == 5) { return rgba(56, 178, 255) }
    if mode == -1 { return rgba(255, 122, 28) }
    if mode == 1 { return rgba(130, 142, 158) }
    if mode == 2 { return rgba(34, 232, 188) }
    if mode == 3 { return rgba(255, 90, 31) }
    if mode == 4 { return rgba(255, 32, 62) }
    return rgba(255, 90, 31)
}

private func lvC2(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(120, 130, 145) }
    if (mode == 0 || mode == 5) { return rgba(150, 215, 255) }
    if mode == -1 { return rgba(255, 175, 95) }
    if mode == 1 { return rgba(185, 192, 202) }
    if mode == 2 { return rgba(125, 240, 205) }
    if mode == 3 { return rgba(255, 165, 95) }
    if mode == 4 { return rgba(255, 120, 135) }
    return rgba(255, 165, 95)
}

// 主字：正向档显示速度数字，锁止档显示 P / H / N / R
private func lvBig(_ s: TelemetrySnapshot, _ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return dashboardSpeedText(s)
}

private func lvBigCaption(_ mode: Int) -> String {
    if mode == -2 { return "PARK · LOCKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    return "KM/H"
}

private func lvRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double, _ ls: Double, _ vs: Double, _ kern: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: ls, weight: DashFontWeight.semibold, color: withAlpha(labCol, alpha), align: DashTextAlign.left, kern: kern)
    canvas.drawText(text: value, x: xr, y: y, size: vs, weight: DashFontWeight.bold, color: withAlpha(valCol, alpha), align: DashTextAlign.right)
}

private func lvPowerText(_ kw: Double) -> String {
    return "\(fmt1(kw)) kW"
}

private func lvRangeText(_ s: TelemetrySnapshot) -> String {
    var out: String = "--"
    if let rk = s.vehicleRangeKm { out = "\(fmt0(rk)) km" }
    return out
}

private func lvBattText(_ ctx: DashThemeContext) -> String {
    if !ctx.battery.hasData { return "--" }
    return ctx.battery.percentText
}

// ---------- 音乐态左条（保留 电量% / 续航 / 功率 / 电压 / 行程 / 时钟） ----------
private func lvMusicStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, panel: DashColor, stroke: DashColor, ink: DashColor, sub: DashColor) {
    let x0 = 22.0 - (1.0 - alpha) * 22.0
    let y0 = 24.0
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    if panel.a > 0.01 {
        canvas.drawSolidCard(rect: DashRect(x: x0, y: y0, width: 214.0, height: 432.0), fill: withAlpha(panel, panel.a * alpha), stroke: withAlpha(stroke, stroke.a * alpha), radius: 12.0)
    }
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 22.0, width: 4.0, height: 14.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: "NOW PLAYING", x: x0 + 30.0, y: y0 + 29.0, size: 10.0, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.2)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: lvName(mode), x: x0 + 18.0, y: y0 + 58.0, size: 22.0, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.left, kern: 0.8)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "GEAR \(fmtInt2(gearRaw)) · LYRIC", x: x0 + 18.0, y: y0 + 84.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 100.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))

    let pct = toDouble(ctx.battery.percent ?? 0.0)
    let low = ctx.battery.hasData && pct <= 15.0
    let pctCol = low ? rgba(255.0, 74.0, 88.0) : ink
    canvas.drawText(text: "BATTERY", x: x0 + 18.0, y: y0 + 120.0, size: 10.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: lvBattText(ctx), x: x0 + 18.0, y: y0 + 150.0, size: 30.0, weight: DashFontWeight.heavy, color: withAlpha(pctCol, alpha), align: DashTextAlign.left, kern: 0.4)
    canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: 178.0, height: 4.0), fill: withAlpha(sub, 0.30 * alpha), stroke: noCol, radius: 2.0)
    if pct > 1.0 {
        let fw = dMax(4.0, 178.0 * dClamp(pct / 100.0, 0.0, 1.0))
        canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: fw, height: 4.0), fill: withAlpha(accent, alpha), stroke: noCol, radius: 2.0)
    }

    lvRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 208.0, "RANGE", lvRangeText(s), sub, ink, alpha, 10.0, 16.0, 1.6)
    lvRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 238.0, "POWER", lvPowerText(kw), sub, isRegen ? accent : ink, alpha, 10.0, 16.0, 1.6)
    lvRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 268.0, "VOLT", ctx.battery.voltageText ?? "--", sub, ink, alpha, 10.0, 16.0, 1.6)
    lvRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 298.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", sub, ink, alpha, 10.0, 16.0, 1.6)

    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 326.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0 + 18.0, y: y0 + 402.0, size: 20.0, weight: DashFontWeight.heavy, color: withAlpha(ink, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8)
}

// ---------- 音乐态中栏（封面 / 歌名 / 大字歌词 / 进度；style 0 无板 1 圆角卡 2 直角板） ----------
private func lvMusicStage(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, accent: DashColor, accent2: DashColor, alpha: Double, t: Double, wrapU: Int, ink: DashColor, sub: DashColor, panel: DashColor, stroke: DashColor, style: Int) {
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
    canvas.drawText(text: lvFmtMMSS(s.mediaDurationSec * prog), x: px0, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.5)
    canvas.drawText(text: lvFmtMMSS(s.mediaDurationSec), x: px0 + pwid, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.5)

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
public func drawLiveryTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "livery", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let u = dMin(sx, sy)
    let mode = lvMode(ctx)
    let accent = lvC1(mode)
    let accent2 = lvC2(mode)
    let gearName = lvName(mode)
    let gearRaw = lvRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(11.0, 18.0, 48.0))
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

    lvBg(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearRaw, kw, isRegen, musicMix, t, nm, sFrac)
    lvNumeral(canvas, s, mode, accent, accent2, musicMix, t, nm)

    let aR = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aR > 0.01 {
        lvLeft(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearName, gearRaw, kw, isRegen, aR, t)
    }
    let aM = smoothstep(dClamp(musicMix / 0.7, 0.0, 1.0))
    if aM > 0.01 {
        lvStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearName, gearRaw, kw, isRegen, aM, t)
        lvLyric(canvas, ctx, s, sx, sy, u, mode, accent, accent2, aM, t)
    }

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        lvCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

// ---------- 轨道 / 圆弧小工具（指针与弧线共用） ----------
private func lvRad2(_ deg: Double) -> Double {
    return deg * 0.017453292519943295
}

private func lvPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos(lvRad2(deg))
}

private func lvPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin(lvRad2(deg))
}

private func lvFrac(_ v: Double) -> Double {
    return v - toDouble(floorInt(v))
}

private func lvHash(_ i: Int) -> Double {
    return hashUnit(i, 7)
}

private func lvArcLine(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0, endDeg: a1, color: col, lineWidth: w, cap: cap)
}


// ===========================================================================
// LIVERY · 涂装 — 赛车涂装 / 深海军蓝 + 信号橙斜带 + 白色号牌
// 右侧白色号牌（230px 斜切深蓝速度字）；底边黑白方格旗；零灯柱氮气
// ===========================================================================

private func lvCode(_ mode: Int, _ gearRaw: Int) -> String {
    if gearRaw > 0 { return fmtInt2(gearRaw) }
    return lvLetter(mode)
}

private func lvChecker(canvas: DashCanvas, _ y: Double, _ t: Double, _ alpha: Double) {
    let off = lvFrac(t * 0.45) * 32.0
    var i = 0
    while i < 33 {
        let x = -32.0 + off + toDouble(i) * 16.0
        if i % 2 == 0 {
            canvas.fillRect(rect: DashRect(x: x, y: y, width: 16.0, height: 14.0), color: rgba(244.0, 246.0, 251.0, 0.92 * alpha))
        } else {
            canvas.fillRect(rect: DashRect(x: x, y: y, width: 16.0, height: 14.0), color: rgba(11.0, 18.0, 48.0, 0.96 * alpha))
        }
        i = i + 1
    }
}

private func lvDiag(canvas: DashCanvas, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    lvQuad(canvas, x0, y0, x1, y1, x2, y2, x3, y3, fill)
}

private func lvBg(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, musicMix: Double, t: Double, nm: Double, sFrac: Double) {
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(11.0, 18.0, 48.0))
    canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), x1: 0.0, y1: 0.0, x2: 1024.0, y2: 480.0, colors: [rgba(16.0, 26.0, 60.0), rgba(11.0, 18.0, 48.0), rgba(7.0, 12.0, 32.0)], locations: [0.0, 0.55, 1.0])
    // 左上细斜线（装饰）
    lvDiag(canvas, 620.0, 0.0, 660.0, 0.0, 320.0, 480.0, 280.0, 480.0, rgba(34.0, 211.0, 238.0, 0.11))
    lvDiag(canvas, 676.0, 0.0, 690.0, 0.0, 350.0, 480.0, 336.0, 480.0, rgba(255.0, 90.0, 31.0, 0.20))
    // 信号橙斜带（随氮气上下加宽）
    let wv = 3.0 * nm * dSin(t * 9.0)
    lvDiag(canvas, 0.0, 420.0 - wv, 1024.0, 244.0 - wv, 1024.0, 318.0, 0.0, 494.0, withAlpha(accent, 0.98))
    lvDiag(canvas, 0.0, 406.0, 1024.0, 230.0, 1024.0, 237.0, 0.0, 413.0, rgba(244.0, 246.0, 251.0, 0.95))
    lvDiag(canvas, 0.0, 501.0, 1024.0, 325.0, 1024.0, 332.0, 0.0, 508.0, rgba(34.0, 211.0, 238.0, 0.92))
    // 底边方格旗
    lvChecker(canvas, 466.0, t, 1.0)
}

private func lvNumeral(canvas: DashCanvas, s: TelemetrySnapshot, mode: Int, accent: DashColor, accent2: DashColor, musicMix: Double, t: Double, nm: Double) {
    let px = dLerp(656.0, 700.0, musicMix)
    let py = dLerp(56.0, 84.0, musicMix)
    let pw = dLerp(352.0, 314.0, musicMix)
    let ph = dLerp(342.0, 302.0, musicMix)
    let ivory = rgba(244.0, 246.0, 251.0, 1.0)
    let navy = rgba(11.0, 18.0, 48.0, 1.0)
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)

    // 号牌投影 + 白板
    canvas.drawSolidCard(rect: DashRect(x: px + 11.0, y: py + 13.0, width: pw, height: ph), fill: rgba(4.0, 8.0, 23.0, 0.66), stroke: noCol, radius: 20.0)
    canvas.drawSolidCard(rect: DashRect(x: px, y: py, width: pw, height: ph), fill: ivory, stroke: noCol, radius: 20.0)
    // 顶部色带（上圆下方）
    canvas.drawPill(rect: DashRect(x: px, y: py, width: pw, height: 56.0), fill: withAlpha(accent, 0.98), stroke: noCol, radius: 20.0)
    canvas.fillRect(rect: DashRect(x: px, y: py + 30.0, width: pw, height: 26.0), color: withAlpha(accent, 0.98))
    // 底部色带（下方圆）
    canvas.drawPill(rect: DashRect(x: px, y: py + ph - 28.0, width: pw, height: 28.0), fill: withAlpha(accent, 0.98), stroke: noCol, radius: 20.0)
    canvas.fillRect(rect: DashRect(x: px, y: py + ph - 28.0, width: pw, height: 20.0), color: withAlpha(accent, 0.98))
    // 号牌头字
    canvas.drawText(text: "ZEEHO RACING", x: px + 22.0, y: py + 28.0, size: 15.0, weight: DashFontWeight.heavy, color: ivory, align: DashTextAlign.left, kern: 3.2)
    canvas.drawText(text: lvCode(mode, lvRawOf(mode)), x: px + pw - 22.0, y: py + 28.0, size: 16.0, weight: DashFontWeight.heavy, color: ivory, align: DashTextAlign.right, kern: 1.8)

    // 号牌上的大号速度字（深蓝渐变 + 斜切）
    let big = lvBig(s, mode)
    let size = 228.0 * dLerp(1.0, 0.9, musicMix)
    let cx = px + pw * 0.5
    let cy = py + ph * 0.47
    let dx = nm * 3.0 * dSin(t * 33.0)
    canvas.drawGradientText(text: big, x: cx + dx, y: cy, size: size, colors: [rgba(22.0, 34.0, 74.0), rgba(8.0, 13.0, 34.0)], glowColor: rgba(0.0, 0.0, 0.0, 0.0), skew: 0.14, align: DashTextAlign.center, kern: -4.0, horizontal: false)
    // KM/H 或锁止说明
    if mode >= 1 && mode <= 4 {
        canvas.drawText(text: "KM/H", x: cx, y: py + ph * 0.47 + 102.0 * dLerp(1.0, 0.9, musicMix), size: 14.0 * dLerp(1.0, 0.92, musicMix), weight: DashFontWeight.heavy, color: navy, align: DashTextAlign.center, kern: 9.0)
    } else {
        canvas.drawText(text: lvBigCaption(mode), x: cx, y: py + ph * 0.47 + 102.0 * dLerp(1.0, 0.9, musicMix), size: 12.0, weight: DashFontWeight.heavy, color: navy, align: DashTextAlign.center, kern: 2.8)
    }
    canvas.drawText(text: "AE5i · 1024×480", x: cx, y: py + ph - 14.0, size: 10.5, weight: DashFontWeight.heavy, color: ivory, align: DashTextAlign.center, kern: 3.2)
}

private func lvRawOf(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func lvLeft(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    let ink = rgba(244.0, 246.0, 251.0, alpha)
    let sub = rgba(159.0, 176.0, 208.0, alpha)
    let dim = rgba(140.0, 158.0, 194.0, alpha)
    let xL = 46.0 - (1.0 - alpha) * 14.0

    canvas.drawText(text: "LIVERY · \(lvCode(mode, gearRaw))", x: xL, y: 52.0, size: 12.0, weight: DashFontWeight.heavy, color: rgba(34.0, 211.0, 238.0, alpha), align: DashTextAlign.left, kern: 4.4)

    let gs = gearName == "ZEEHO SPORT" ? 44.0 : 62.0
    canvas.drawText(text: gearName, x: xL - 4.0, y: 122.0, size: gs * u, weight: DashFontWeight.heavy, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 5.0)
    canvas.fillRect(rect: DashRect(x: xL, y: 162.0, width: 128.0, height: 7.0), color: withAlpha(accent, alpha))

    var i = 0
    while i < 5 {
        let y = 194.0 + toDouble(i) * 29.0
        canvas.fillRect(rect: DashRect(x: xL, y: y - 4.0, width: 7.0, height: 7.0), color: rgba(255.0, 90.0, 31.0, alpha))
        canvas.fillRect(rect: DashRect(x: 190.0, y: y, width: 146.0, height: 1.0), color: rgba(244.0, 246.0, 251.0, 0.22 * alpha))
        if i == 0 {
            lvLineRow(canvas, xL + 18.0, 448.0, y, "BATTERY", lvBattText(ctx), sub, ink, alpha)
        }
        if i == 1 {
            lvLineRow(canvas, xL + 18.0, 448.0, y, "RANGE", lvRangeText(s), sub, ink, alpha)
        }
        if i == 2 {
            lvLineRow(canvas, xL + 18.0, 448.0, y, "POWER", lvPowerText(kw), sub, isRegen ? accent2 : withAlpha(accent, alpha), alpha)
        }
        if i == 3 {
            lvLineRow(canvas, xL + 18.0, 448.0, y, "VOLT", ctx.battery.voltageText ?? "--", sub, ink, alpha)
        }
        if i == 4 {
            lvLineRow(canvas, xL + 18.0, 448.0, y, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", sub, ink, alpha)
        }
        i = i + 1
    }
    canvas.drawText(text: "ZEEHO RACING · 7-SPEED · PIT LANE 03", x: xL, y: 438.0, size: 11.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left, kern: 3.2)
}

private func lvLineRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: 12.5, weight: DashFontWeight.semibold, color: labCol, align: DashTextAlign.left, kern: 2.4)
    canvas.drawText(text: value, x: xr, y: y, size: 20.0, weight: DashFontWeight.heavy, color: valCol, align: DashTextAlign.right)
}

private func lvStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    lvMusicStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearRaw, kw, isRegen, alpha, rgba(11.0, 18.0, 48.0, 0.94), rgba(244.0, 246.0, 251.0, 0.20), rgba(244.0, 246.0, 251.0, 1.0), rgba(159.0, 176.0, 208.0, 1.0))
}

private func lvLyric(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, alpha: Double, t: Double) {
    lvMusicStage(canvas, ctx, s, sx, sy, u, accent, accent2, alpha, t, 18, rgba(244.0, 246.0, 251.0, 1.0), rgba(159.0, 176.0, 208.0, 1.0), rgba(11.0, 18.0, 48.0, 0.95), rgba(34.0, 211.0, 238.0, 0.30), 1)
}

// ---------- SPORT 过场（1.2s）：斜带扫过 → 方格旗横幅 + ZEEHO SPORT → 斜带退出 ----------
private func lvCinema(canvas: DashCanvas, _ el: Double) {
    let bg = rgba(7.0, 12.0, 32.0)
    let orange = rgba(255.0, 90.0, 31.0)
    let cyan = rgba(34.0, 211.0, 238.0)
    let ivory = rgba(244.0, 246.0, 251.0)
    let aIn = smoothstep(dClamp(el / 0.12, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 1.0) / 0.2, 0.0, 1.0))
    let a = aIn * aOut
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: withAlpha(bg, 0.90 * a))

    // 三条斜带扫过
    let p1 = smoothstep(dClamp(el / 0.3, 0.0, 1.0))
    let pOut = smoothstep(dClamp((el - 0.98) / 0.22, 0.0, 1.0))
    let sx = (1.0 - p1) * 1500.0 + pOut * 1700.0
    // 斜带：沿 x 方向平移，斜率为 -0.17（高 480 偏移 82）
    // 以中心为基准绘制三条平行斜带
    var k = 0
    while k < 3 {
        let bx = sx + 512.0 + toDouble(k) * 86.0 - 130.0
        let yA = 120.0 + toDouble(k % 2) * 30.0
        let yB = yA + (k == 1 ? 70.0 : 36.0)
        let col = k == 0 ? ivory : (k == 1 ? orange : cyan)
        lvDiag(canvas, bx, yA, bx + 150.0, yA, bx + 150.0 - 110.0, yB + 130.0, bx - 110.0, yB + 130.0, withAlpha(col, 0.92 * aOut))
        k = k + 1
    }

    // 中央横幅（深蓝底 + 方格旗上下沿）
    let p2 = smoothstep(dClamp((el - 0.18) / 0.24, 0.0, 1.0))
    let bw = 620.0 * p2
    let bx0 = 512.0 - bw * 0.5
    if bw > 8.0 {
        canvas.fillRect(rect: DashRect(x: bx0, y: 148.0, width: bw, height: 184.0), color: rgba(7.0, 12.0, 32.0, 0.92 * aOut))
        canvas.fillRect(rect: DashRect(x: bx0, y: 148.0, width: bw, height: 6.0), color: withAlpha(orange, aOut))
        canvas.fillRect(rect: DashRect(x: bx0, y: 326.0, width: bw, height: 6.0), color: withAlpha(cyan, aOut))
        // 横幅内的小方格旗条
        var c = 0
        while c < 12 {
            let cxx = bx0 + toDouble(c) * 14.0
            if cxx + 14.0 < bx0 + bw {
                canvas.fillRect(rect: DashRect(x: cxx, y: 156.0, width: 14.0, height: 10.0), color: c % 2 == 0 ? rgba(244.0, 246.0, 251.0, 0.9 * aOut) : rgba(7.0, 12.0, 32.0, 0.2 * aOut))
            }
            c = c + 1
        }
    }
    let ta = smoothstep(dClamp((el - 0.24) / 0.2, 0.0, 1.0)) * aOut
    canvas.drawText(text: "ZEEHO", x: 512.0, y: 206.0, size: 74.0, weight: DashFontWeight.heavy, color: rgba(244.0, 246.0, 251.0, ta), align: DashTextAlign.center, kern: 16.0)
    canvas.drawText(text: "SPORT", x: 512.0, y: 280.0, size: 108.0, weight: DashFontWeight.heavy, color: withAlpha(orange, ta), align: DashTextAlign.center, kern: 10.0, glowColor: withAlpha(orange, 0.40 * ta))
    let p3 = smoothstep(dClamp((el - 0.3) / 0.2, 0.0, 1.0)) * aOut
    canvas.drawText(text: "GEAR 04 · ZEEHO SPORT · RACE LIVERY", x: 512.0, y: 392.0, size: 13.0, weight: DashFontWeight.heavy, color: rgba(200.0, 212.0, 236.0, 0.92 * p3), align: DashTextAlign.center, kern: 3.8)
}

// ---------- 氮气：三条斜带冲刺 + 方格旗频闪 + 斜向速度线（零灯柱） ----------
public func drawLiveryNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let mode = lvModeFromGear(ctx.s.vehicleGear)
    let acc = lvC1(mode)
    let nt = ctx.fx.effectTime
    let orange = rgba(255.0, 90.0, 31.0)
    let cyan = rgba(34.0, 211.0, 238.0)
    let ivory = rgba(244.0, 246.0, 251.0)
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

    // 斜带冲刺（右上 → 左下方向）
    var k = 0
    while k < 3 {
        let ph = trFR(nt * 1.5 + toDouble(k) * 0.33)
        let bx = -420.0 + ph * 1500.0
        let yA = 60.0 + toDouble(k) * 120.0
        let col = k == 0 ? orange : (k == 1 ? ivory : cyan)
        let w0 = k == 1 ? 46.0 : 26.0
        let sl = 170.0
        lvDiag(canvas, bx, yA, bx + sl, yA, bx + sl - 74.0, yA + w0 + 30.0, bx - 74.0, yA + w0 + 30.0, withAlpha(col, 0.62 * nm))
        k = k + 1
    }
    // 斜向速度线
    var i = 0
    while i < 12 {
        let ph = trFR(nt * (1.3 + asHR(i + 3, 7) * 0.9) + asHR(i + 11, 5))
        let y = 30.0 + asHR(i + 5, 13) * 420.0
        let len = 90.0 + 190.0 * asHR(i + 8, 17)
        let x = 1060.0 - ph * 1300.0
        let a = nm * 0.72 * dSin(pi * ph)
        if a > 0.02 {
            let col = i % 3 == 0 ? ivory : (i % 3 == 1 ? orange : cyan)
            canvas.drawLine(x1: x, y1: y, x2: x + len, y2: y - len * 0.17, color: withAlpha(col, a), width: i % 4 == 0 ? 4.0 : 2.0, cap: DashLineCap.round)
        }
        i = i + 1
    }
    // 底部方格旗频闪
    let flash = 0.55 + 0.45 * dSin(nt * 22.0)
    var c = 0
    while c < 64 {
        let x = toDouble(c) * 16.0
        let on = c % 2 == 0
        canvas.fillRect(rect: DashRect(x: x, y: 464.0, width: 16.0, height: 12.0), color: withAlpha(on ? ivory : rgba(7.0, 12.0, 32.0), (on ? 0.85 : 0.9) * flash * nm))
        c = c + 1
    }
    // 上下边线
    canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: 8.0), x1: 0.0, y1: 0.0, x2: 1024.0, y2: 0.0, colors: [withAlpha(orange, 0.9 * nm), withAlpha(cyan, 0.9 * nm)], locations: [0.0, 1.0])
    if nt >= 0.0 && nt < 0.14 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(244.0, 246.0, 251.0, (1.0 - nt / 0.14) * 0.28))
    }
    canvas.restore()
}

private func trFR(_ v: Double) -> Double {
    return v - toDouble(floorInt(v))
}

private func asHR(_ i: Int, _ salt: Int) -> Double {
    return hashUnit(i, salt)
}
