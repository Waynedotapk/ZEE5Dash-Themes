// Copyright (c) 2026 MUSE & ZEEHO AE5i contributors
// ASPHALT v1.0 — Road-Marking Cluster for ZEEHO AE5i (1024x480)
// top-down asphalt with grain + skid marks · 254px road-paint numeral · green route shield 03
// flowing lane dashes · music stage (90% numeral stays right) · hazard-band sport cinema · lane-streak nitro

import Foundation

// @ninebot-theme
// id: asphalt
// name: ASPHALT
// shortTag: ASPHALT
// subtitle: 路面标线 · 沥青黑 + 路漆白 + 交通黄 · 路线盾牌 · 车道虚线氮气
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: road, graphic, bold, gear, music
// entry: drawAsphaltTheme
// nitroEntry: drawAsphaltNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let asRad: Double = 0.017453292519943295
private let asTau: Double = 6.283185307179586
private let asPi: Double = 3.141592653589793

private let asPalette = DashThemePalette(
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

private func asModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func asMode(_ ctx: DashThemeContext) -> Int {
    return asModeFromGear(ctx.effectiveGear)
}

private func asAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func asName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func asRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func asLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func asLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func asLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func asMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func asMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func asFmtMMSS(_ totalSec: Double) -> String {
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



private func asPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func asPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func asSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func asSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func asDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func asRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func asTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func asQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func asQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func asHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func asSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        asPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                asPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            asPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func asSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        asQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            asQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func asBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func asBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        asQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            asQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            asQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}



// ===========================================================================
// 数值右锚家族共享骨架（7 档主/副色、数据行、音乐态左条与中栏、主入口）
// ===========================================================================

private func asC1(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148, 168, 192) }
    if (mode == 0 || mode == 5) { return rgba(56, 178, 255) }
    if mode == -1 { return rgba(255, 122, 28) }
    if mode == 1 { return rgba(154, 166, 182) }
    if mode == 2 { return rgba(34, 232, 188) }
    if mode == 3 { return rgba(255, 210, 63) }
    if mode == 4 { return rgba(255, 32, 62) }
    return rgba(255, 210, 63)
}

private func asC2(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(120, 130, 142) }
    if (mode == 0 || mode == 5) { return rgba(150, 215, 255) }
    if mode == -1 { return rgba(255, 175, 95) }
    if mode == 1 { return rgba(198, 205, 214) }
    if mode == 2 { return rgba(125, 240, 205) }
    if mode == 3 { return rgba(255, 225, 140) }
    if mode == 4 { return rgba(255, 120, 135) }
    return rgba(255, 225, 140)
}

// 主字：正向档显示速度数字，锁止档显示 P / H / N / R
private func asBig(_ s: TelemetrySnapshot, _ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return dashboardSpeedText(s)
}

private func asBigCaption(_ mode: Int) -> String {
    if mode == -2 { return "PARK · LOCKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    return "KM/H"
}

private func asRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double, _ ls: Double, _ vs: Double, _ kern: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: ls, weight: DashFontWeight.semibold, color: withAlpha(labCol, alpha), align: DashTextAlign.left, kern: kern)
    canvas.drawText(text: value, x: xr, y: y, size: vs, weight: DashFontWeight.bold, color: withAlpha(valCol, alpha), align: DashTextAlign.right)
}

private func asPowerText(_ kw: Double) -> String {
    return "\(fmt1(kw)) kW"
}

private func asRangeText(_ s: TelemetrySnapshot) -> String {
    var out: String = "--"
    if let rk = s.vehicleRangeKm { out = "\(fmt0(rk)) km" }
    return out
}

private func asBattText(_ ctx: DashThemeContext) -> String {
    if !ctx.battery.hasData { return "--" }
    return ctx.battery.percentText
}

// ---------- 音乐态左条（保留 电量% / 续航 / 功率 / 电压 / 行程 / 时钟） ----------
private func asMusicStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, panel: DashColor, stroke: DashColor, ink: DashColor, sub: DashColor) {
    let x0 = 22.0 - (1.0 - alpha) * 22.0
    let y0 = 24.0
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    if panel.a > 0.01 {
        canvas.drawSolidCard(rect: DashRect(x: x0, y: y0, width: 214.0, height: 432.0), fill: withAlpha(panel, panel.a * alpha), stroke: withAlpha(stroke, stroke.a * alpha), radius: 12.0)
    }
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 22.0, width: 4.0, height: 14.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: "NOW PLAYING", x: x0 + 30.0, y: y0 + 29.0, size: 10.0, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.2)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: asName(mode), x: x0 + 18.0, y: y0 + 58.0, size: 22.0, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.left, kern: 0.8)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "GEAR \(fmtInt2(gearRaw)) · LYRIC", x: x0 + 18.0, y: y0 + 84.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 100.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))

    let pct = toDouble(ctx.battery.percent ?? 0.0)
    let low = ctx.battery.hasData && pct <= 15.0
    let pctCol = low ? rgba(255.0, 74.0, 88.0) : ink
    canvas.drawText(text: "BATTERY", x: x0 + 18.0, y: y0 + 120.0, size: 10.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: asBattText(ctx), x: x0 + 18.0, y: y0 + 150.0, size: 30.0, weight: DashFontWeight.heavy, color: withAlpha(pctCol, alpha), align: DashTextAlign.left, kern: 0.4)
    canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: 178.0, height: 4.0), fill: withAlpha(sub, 0.30 * alpha), stroke: noCol, radius: 2.0)
    if pct > 1.0 {
        let fw = dMax(4.0, 178.0 * dClamp(pct / 100.0, 0.0, 1.0))
        canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: fw, height: 4.0), fill: withAlpha(accent, alpha), stroke: noCol, radius: 2.0)
    }

    asRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 208.0, "RANGE", asRangeText(s), sub, ink, alpha, 10.0, 16.0, 1.6)
    asRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 238.0, "POWER", asPowerText(kw), sub, isRegen ? accent : ink, alpha, 10.0, 16.0, 1.6)
    asRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 268.0, "VOLT", ctx.battery.voltageText ?? "--", sub, ink, alpha, 10.0, 16.0, 1.6)
    asRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 298.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", sub, ink, alpha, 10.0, 16.0, 1.6)

    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 326.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0 + 18.0, y: y0 + 402.0, size: 20.0, weight: DashFontWeight.heavy, color: withAlpha(ink, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8)
}

// ---------- 音乐态中栏（封面 / 歌名 / 大字歌词 / 进度；style 0 无板 1 圆角卡 2 直角板） ----------
private func asMusicStage(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, accent: DashColor, accent2: DashColor, alpha: Double, t: Double, wrapU: Int, ink: DashColor, sub: DashColor, panel: DashColor, stroke: DashColor, style: Int) {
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
    canvas.drawText(text: asFmtMMSS(s.mediaDurationSec * prog), x: px0, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.5)
    canvas.drawText(text: asFmtMMSS(s.mediaDurationSec), x: px0 + pwid, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.5)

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
public func drawAsphaltTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "asphalt", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let u = dMin(sx, sy)
    let mode = asMode(ctx)
    let accent = asC1(mode)
    let accent2 = asC2(mode)
    let gearName = asName(mode)
    let gearRaw = asRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(18.0, 20.0, 22.0))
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

    asBg(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearRaw, kw, isRegen, musicMix, t, nm, sFrac)
    asNumeral(canvas, s, mode, accent, accent2, musicMix, t, nm)

    let aR = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aR > 0.01 {
        asLeft(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearName, gearRaw, kw, isRegen, aR, t)
    }
    let aM = smoothstep(dClamp(musicMix / 0.7, 0.0, 1.0))
    if aM > 0.01 {
        asStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearName, gearRaw, kw, isRegen, aM, t)
        asLyric(canvas, ctx, s, sx, sy, u, mode, accent, accent2, aM, t)
    }

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        asCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

// ---------- 轨道 / 圆弧小工具（指针与弧线共用） ----------
private func asRad2(_ deg: Double) -> Double {
    return deg * 0.017453292519943295
}

private func asPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos(asRad2(deg))
}

private func asPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin(asRad2(deg))
}

private func asFrac(_ v: Double) -> Double {
    return v - toDouble(floorInt(v))
}

private func asHash(_ i: Int) -> Double {
    return hashUnit(i, 7)
}

private func asArcLine(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0, endDeg: a1, color: col, lineWidth: w, cap: cap)
}


// ===========================================================================
// ASPHALT · 路面 — 道路标线 / 沥青黑 + 路漆白 + 交通黄
// 右侧 254px 路漆白速度字（音乐态 228px 仍右锚）；03 绿色路线盾牌；流动车道虚线
// ===========================================================================

private func asRand(_ i: Int, _ salt: Int) -> Double {
    return hashUnit(i, salt)
}

private func asGrain(canvas: DashCanvas) {
    var i = 0
    while i < 230 {
        let x = asRand(i * 7 + 1, 3) * 1024.0
        let y = asRand(i * 7 + 2, 5) * 480.0
        let r = 0.5 + asRand(i * 7 + 3, 7) * 1.5
        let a = 0.03 + asRand(i + 9, 11) * 0.07
        if i % 3 == 0 {
            canvas.fillCircle(cx: x, cy: y, radius: r, color: rgba(255.0, 255.0, 255.0, a))
        } else {
            canvas.fillCircle(cx: x, cy: y, radius: r, color: rgba(0.0, 0.0, 0.0, a + 0.03))
        }
        i = i + 1
    }
}

// 二次贝塞尔采样成折线（胎痕 / 弯道）
private func asBez(canvas: DashCanvas, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ col: DashColor, _ w: Double) {
    var px = x0
    var py = y0
    var i = 1
    while i <= 12 {
        let tt = toDouble(i) / 12.0
        let u = 1.0 - tt
        let nx = u * u * x0 + 2.0 * u * tt * x1 + tt * tt * x2
        let ny = u * u * y0 + 2.0 * u * tt * y1 + tt * tt * y2
        canvas.drawLine(x1: px, y1: py, x2: nx, y2: ny, color: col, width: w, cap: DashLineCap.round)
        px = nx
        py = ny
        i = i + 1
    }
}

private func asBg(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, musicMix: Double, t: Double, nm: Double, sFrac: Double) {
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(18.0, 20.0, 22.0))
    canvas.drawRadialGradient(cx: 300.0, cy: 96.0, radius: 1080.0, colors: [rgba(38.0, 41.0, 45.0), rgba(26.0, 28.0, 31.0), rgba(18.0, 20.0, 22.0)], locations: [0.0, 0.55, 1.0])
    asGrain(canvas)
    // 路缘白线
    canvas.fillRect(rect: DashRect(x: 0.0, y: 24.0, width: 1024.0, height: 3.0), color: rgba(239.0, 236.0, 224.0, 0.32))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 468.0, width: 1024.0, height: 3.0), color: rgba(239.0, 236.0, 224.0, 0.38))
    // 胎痕（宽晕 + 芯）
    let dim = 1.0 - 0.4 * musicMix
    asBez(canvas, 652.0, 492.0, 782.0, 328.0, 1014.0, 262.0, rgba(8.0, 9.0, 11.0, 0.34 * dim), 30.0)
    asBez(canvas, 652.0, 492.0, 782.0, 328.0, 1014.0, 262.0, rgba(8.0, 9.0, 11.0, 0.60 * dim), 15.0)
    asBez(canvas, 732.0, 498.0, 842.0, 380.0, 1018.0, 314.0, rgba(8.0, 9.0, 11.0, 0.30 * dim), 22.0)
    asBez(canvas, 732.0, 498.0, 842.0, 380.0, 1018.0, 314.0, rgba(8.0, 9.0, 11.0, 0.52 * dim), 10.0)
    // 滚动车道虚线（底部）
    let off = asFrac(t * 0.32) * 96.0
    var x = -80.0 + off
    while x < 1060.0 {
        canvas.drawPill(rect: DashRect(x: x, y: 444.0, width: 58.0, height: 9.0), fill: rgba(255.0, 210.0, 63.0, 0.92), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 4.5)
        x = x + 96.0
    }
}

private func asNumeral(canvas: DashCanvas, s: TelemetrySnapshot, mode: Int, accent: DashColor, accent2: DashColor, musicMix: Double, t: Double, nm: Double) {
    let big = asBig(s, mode)
    let size = 254.0 * dLerp(1.0, 0.9, musicMix)
    let xR = 980.0
    let yC = 208.0
    let dx = nm * 3.6 * dSin(t * 37.0)
    let dy = nm * 2.2 * dSin(t * 29.0 + 1.0)
    let paint = rgba(244.0, 240.0, 226.0)
    // 喷涂投影
    canvas.drawText(text: big, x: xR + 5.0 + dx, y: yC + 5.0 + dy, size: size, weight: DashFontWeight.heavy, color: rgba(12.0, 13.0, 15.0, 0.58), align: DashTextAlign.right, kern: -2.0)
    // 路漆白
    canvas.drawText(text: big, x: xR + dx, y: yC + dy, size: size, weight: DashFontWeight.heavy, color: accent, align: DashTextAlign.right, kern: -2.0, glowColor: withAlpha(accent, 0.40 + 0.30 * nm))
    // 黄色实线
    let bw = 266.0 * dLerp(1.0, 0.9, musicMix)
    canvas.drawPill(rect: DashRect(x: xR - bw, y: 334.0, width: bw, height: 9.0), fill: withAlpha(accent, 0.96), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: 4.5)
    if mode >= 1 && mode <= 4 {
        canvas.drawText(text: "KM/H", x: 978.0, y: 366.0, size: 20.0, weight: DashFontWeight.bold, color: withAlpha(accent, 1.0), align: DashTextAlign.right, kern: 11.0)
    } else {
        canvas.drawText(text: asBigCaption(mode), x: 978.0, y: 366.0, size: 17.0, weight: DashFontWeight.bold, color: withAlpha(accent, 1.0), align: DashTextAlign.right, kern: 3.0)
    }
}

private func asChev(canvas: DashCanvas, _ x: Double, _ y: Double, _ col: DashColor, _ w: Double) {
    canvas.drawLine(x1: x, y1: y - 16.0, x2: x + 19.0, y2: y, color: col, width: w, cap: DashLineCap.round)
    canvas.drawLine(x1: x + 19.0, y1: y, x2: x, y2: y + 16.0, color: col, width: w, cap: DashLineCap.round)
}

// ---------- 骑行态左栏 ----------
private func asLeft(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    let paint = rgba(242.0, 239.0, 226.0, alpha)
    let sub = rgba(217.0, 213.0, 199.0, alpha)
    let dim = rgba(169.0, 165.0, 152.0, alpha)
    let xL = 46.0 - (1.0 - alpha) * 16.0
    // 路线盾牌
    canvas.drawPill(rect: DashRect(x: xL, y: 48.0, width: 68.0, height: 54.0), fill: withAlpha(accent, alpha), stroke: rgba(239.0, 236.0, 224.0, 0.95 * alpha), radius: 9.0)
    let code = gearRaw > 0 ? fmtInt2(gearRaw) : asLetter(mode)
    canvas.drawText(text: code, x: xL + 34.0, y: 75.0, size: 26.0, weight: DashFontWeight.heavy, color: (mode == 1 || mode == 2 || mode == 0 || mode == -2) ? rgba(10.0, 14.0, 12.0, alpha) : rgba(244.0, 241.0, 230.0, alpha), align: DashTextAlign.center, kern: 0.6)
    canvas.drawText(text: "MUSE ROUTE · AE5i", x: xL + 82.0, y: 62.0, size: 11.5, weight: DashFontWeight.semibold, color: sub, align: DashTextAlign.left, kern: 3.2)
    canvas.drawText(text: "LANE 03 / PRIORITY", x: xL + 82.0, y: 84.0, size: 11.0, weight: DashFontWeight.semibold, color: dim, align: DashTextAlign.left, kern: 2.2)

    // 刷在路面上的档位名
    let gs = gearName == "ZEEHO SPORT" ? 46.0 : 62.0
    canvas.drawText(text: gearName, x: xL - 4.0, y: 142.0, size: gs * u, weight: DashFontWeight.heavy, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 5.0)
    // 白色标线 + 档位色短标
    canvas.drawLine(x1: xL, y1: 176.0, x2: 464.0, y2: 176.0, color: rgba(239.0, 236.0, 224.0, 0.42 * alpha), width: 1.8, cap: DashLineCap.butt)
    canvas.drawLine(x1: xL, y1: 176.0, x2: xL + 132.0, y2: 176.0, color: withAlpha(accent, alpha), width: 3.6, cap: DashLineCap.butt)

    var i = 0
    while i < 5 {
        let y = 208.0 + toDouble(i) * 29.0
        // 虚线引导（沥青上画白虚线）
        canvas.fillRect(rect: DashRect(x: 176.0, y: y - 0.8, width: 10.0, height: 1.6), color: rgba(242.0, 239.0, 226.0, 0.32 * alpha))
        canvas.fillRect(rect: DashRect(x: 194.0, y: y - 0.8, width: 10.0, height: 1.6), color: rgba(242.0, 239.0, 226.0, 0.32 * alpha))
        canvas.fillRect(rect: DashRect(x: 212.0, y: y - 0.8, width: 10.0, height: 1.6), color: rgba(242.0, 239.0, 226.0, 0.32 * alpha))
        if i == 0 {
            asLineRow(canvas, xL, 440.0, y, "BATTERY", asBattText(ctx), sub, withAlpha(accent, alpha), alpha)
        }
        if i == 1 {
            asLineRow(canvas, xL, 440.0, y, "RANGE", asRangeText(s), sub, withAlpha(accent, alpha), alpha)
        }
        if i == 2 {
            asLineRow(canvas, xL, 440.0, y, "POWER", asPowerText(kw), sub, withAlpha(accent, alpha), alpha)
        }
        if i == 3 {
            asLineRow(canvas, xL, 440.0, y, "VOLT", ctx.battery.voltageText ?? "--", sub, withAlpha(accent, alpha), alpha)
        }
        if i == 4 {
            asLineRow(canvas, xL, 440.0, y, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", sub, withAlpha(accent, alpha), alpha)
        }
        i = i + 1
    }
    canvas.drawText(text: "ASPHALT · KEEP LANE · PAINTED 53", x: xL, y: 362.0, size: 10.5, weight: DashFontWeight.semibold, color: dim, align: DashTextAlign.left, kern: 3.0)
    // 三枚导向箭头（依次呼吸）
    var k = 0
    while k < 3 {
        let ph = asFrac(t * 0.9 - toDouble(k) * 0.18)
        let glowA = 0.55 + 0.45 * dSin(6.283185307 * ph)
        asChev(canvas, 58.0 + toDouble(k) * 34.0, 404.0, withAlpha(accent, glowA * alpha), 7.0)
        k = k + 1
    }
}

private func asLineRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: 12.5, weight: DashFontWeight.semibold, color: labCol, align: DashTextAlign.left, kern: 2.4)
    canvas.drawText(text: value, x: xr, y: y, size: 20.0, weight: DashFontWeight.bold, color: valCol, align: DashTextAlign.right)
}

private func asStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    asMusicStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearRaw, kw, isRegen, alpha, rgba(26.0, 28.0, 31.0, 0.93), rgba(242.0, 239.0, 226.0, 0.24), rgba(242.0, 239.0, 226.0, 1.0), rgba(190.0, 186.0, 168.0, 1.0))
}

private func asLyric(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, alpha: Double, t: Double) {
    asMusicStage(canvas, ctx, s, sx, sy, u, accent, accent2, alpha, t, 18, rgba(242.0, 239.0, 226.0, 1.0), rgba(190.0, 186.0, 168.0, 1.0), rgba(22.0, 24.0, 27.0, 0.94), rgba(242.0, 239.0, 226.0, 0.26), 1)
}

// ---------- SPORT 过场（1.2s）：车道虚线拉丝 → 黄黑警示带 + ZEEHO SPORT → 滑出 ----------
private func asCinema(canvas: DashCanvas, _ el: Double) {
    let bg = rgba(10.0, 11.0, 13.0)
    let yellow = rgba(255.0, 210.0, 63.0)
    let paint = rgba(244.0, 240.0, 226.0)
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 1.0) / 0.2, 0.0, 1.0))
    let a = aIn * aOut
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: withAlpha(bg, 0.86 * a))

    // 车道虚线拉丝（底部）
    let p1 = smoothstep(dClamp(el / 0.26, 0.0, 1.0)) * aOut
    var k = 0
    while k < 9 {
        let y = 420.0 + toDouble(k) * 6.0
        let len = 300.0 + 620.0 * p1
        let x0 = 1080.0 - asFrac(el * (1.6 + toDouble(k) * 0.12) + toDouble(k) * 0.17) * 1560.0
        let s0 = dMax(0.0, x0 - len)
        let s1 = dMin(1024.0, x0)
        if s1 > s0 + 2.0 {
            canvas.drawLine(x1: s0, y1: y, x2: s1, y2: y, color: withAlpha(yellow, (0.55 + 0.1 * toDouble(k % 3)) * aOut), width: 2.4, cap: DashLineCap.round)
        }
        k = k + 1
    }

    // 斜切警示带从左侧滑入
    let pIn = smoothstep(dClamp((el - 0.14) / 0.26, 0.0, 1.0))
    let pOut = smoothstep(dClamp((el - 0.96) / 0.2, 0.0, 1.0))
    let shift = (1.0 - pIn) * -1180.0 + pOut * 1260.0
    let bx0 = shift
    let bx1 = shift + 1024.0
    // 带体（斜切四边形）
    canvas.fillRect(rect: DashRect(x: dMax(0.0, bx0), y: 150.0, width: dMin(1024.0, bx1) - dMax(0.0, bx0), height: 180.0), color: rgba(9.0, 10.0, 12.0, 0.96 * aOut))
    canvas.fillRect(rect: DashRect(x: dMax(0.0, bx0), y: 150.0, width: dMin(1024.0, bx1) - dMax(0.0, bx0), height: 8.0), color: withAlpha(yellow, aOut))
    canvas.fillRect(rect: DashRect(x: dMax(0.0, bx0), y: 322.0, width: dMin(1024.0, bx1) - dMax(0.0, bx0), height: 8.0), color: withAlpha(yellow, aOut))
    // 黄黑斜纹块
    var sIdx = 0
    while sIdx < 7 {
        let sx0 = bx0 + 26.0 + toDouble(sIdx) * 34.0
        let cA = bx0 + 26.0 + toDouble(sIdx) * 34.0
        let cB = cA + 18.0
        let cC = cB - 16.0
        let cD = cA - 16.0
        let vis = sx0 > -60.0 && sx0 < 1100.0
        if vis {
                asQuad(canvas, dClamp(cA + 24.0, -20.0, 1100.0), 162.0, dClamp(cB + 24.0, -20.0, 1100.0), 162.0, dClamp(cC + 24.0, -20.0, 1100.0), 318.0, dClamp(cD + 24.0, -20.0, 1100.0), 318.0, withAlpha(yellow, 0.9 * aOut))
        }
        sIdx = sIdx + 1
    }
    // 大字
    let tx = shift + 512.0
    let ta = smoothstep(dClamp((el - 0.2) / 0.2, 0.0, 1.0)) * aOut
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "ZEEHO", x: tx, y: 206.0, size: 78.0, weight: DashFontWeight.heavy, color: rgba(244.0, 240.0, 226.0, ta), align: DashTextAlign.center, kern: 16.0)
    canvas.drawText(text: "SPORT", x: tx, y: 286.0, size: 118.0, weight: DashFontWeight.heavy, color: withAlpha(yellow, ta), align: DashTextAlign.center, kern: 10.0, glowColor: withAlpha(yellow, 0.35 * ta))
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let p3 = smoothstep(dClamp((el - 0.28) / 0.2, 0.0, 1.0)) * aOut
    canvas.drawText(text: "GEAR 04 · ZEEHO SPORT · RIGHT LANE OPEN", x: tx, y: 372.0, size: 13.0, weight: DashFontWeight.semibold, color: withAlpha(paint, 0.92 * p3), align: DashTextAlign.center, kern: 3.6)
}

// ---------- 氮气：车道虚线拉丝 + 导向箭头全亮 + 胎痕加深 + 路面碎屑（零灯柱） ----------
public func drawAsphaltNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let mode = asModeFromGear(ctx.s.vehicleGear)
    let acc = asC1(mode)
    let nt = ctx.fx.effectTime
    let yellow = rgba(255.0, 210.0, 63.0)
    let paint = rgba(244.0, 240.0, 226.0)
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

    // 底部胎痕黑烟
    canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: 392.0, width: 1024.0, height: 88.0), x1: 0.0, y1: 392.0, x2: 0.0, y2: 480.0, colors: [rgba(0.0, 0.0, 0.0, 0.0), rgba(0.0, 0.0, 0.0, 0.42 * nm)], locations: [0.0, 1.0])

    // 车道虚线拉丝（底部两行）
    var k = 0
    while k < 12 {
        let ph = asFrac(nt * (1.9 + asRand(k + 3, 7) * 1.1) + asRand(k + 17, 7))
        let y = 432.0 + toDouble(k % 3) * 12.0
        let len = 120.0 + 260.0 * asRand(k + 7, 7)
        let xr = -220.0 + ph * 1460.0
        let a = nm * 0.85 * dSin(pi * ph)
        if a > 0.02 {
            canvas.drawLine(x1: dMax(0.0, xr - len), y1: y, x2: dMin(1024.0, xr), y2: y, color: withAlpha(k % 4 == 0 ? paint : yellow, a), width: k % 3 == 0 ? 5.0 : 3.0, cap: DashLineCap.round)
        }
        k = k + 1
    }
    // 导向箭头全亮 + 向右流星
    var c = 0
    while c < 5 {
        let ph = asFrac(nt * 1.5 - toDouble(c) * 0.16)
        let a = nm * (0.35 + 0.65 * dSin(pi * ph))
        let cx2 = 62.0 + toDouble(c) * 46.0
        let cy2 = 404.0
        canvas.drawLine(x1: cx2, y1: cy2 - 16.0, x2: cx2 + 19.0, y2: cy2, color: withAlpha(yellow, a), width: 7.0, cap: DashLineCap.round)
        canvas.drawLine(x1: cx2 + 19.0, y1: cy2, x2: cx2, y2: cy2 + 16.0, color: withAlpha(yellow, a), width: 7.0, cap: DashLineCap.round)
        c = c + 1
    }
    // 路面碎屑（逆向飞溅）
    var d = 0
    while d < 14 {
        let ph = asFrac(nt * (1.2 + asRand(d + 5, 7) * 0.9) + asRand(d + 9, 11))
        let x = 1024.0 - ph * 1120.0
        let y = 396.0 - ph * 120.0 * asRand(d + 12, 13) + 40.0 * asRand(d + 3, 17)
        let a = nm * (1.0 - ph) * 0.8
        if a > 0.02 {
            canvas.fillCircle(cx: x, cy: y, radius: 1.4 + 2.0 * asRand(d + 21, 19), color: withAlpha(yellow, a))
        }
        d = d + 1
    }
    // 上下路缘闪白
    canvas.fillRect(rect: DashRect(x: 0.0, y: 24.0, width: 1024.0 * nm, height: 3.0), color: withAlpha(paint, 0.8 * nm))
    canvas.fillRect(rect: DashRect(x: 1024.0 - 1024.0 * nm, y: 468.0, width: 1024.0 * nm, height: 3.0), color: withAlpha(yellow, 0.85 * nm))
    if nt >= 0.0 && nt < 0.14 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(244.0, 240.0, 226.0, (1.0 - nt / 0.14) * 0.26))
    }
    canvas.restore()
}
