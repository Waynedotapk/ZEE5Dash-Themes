// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// RALLYE v1.0 — RALLYE · 70s 拉力指针 for ZEEHO AE5i (1024x480)
// centred dial (512,238) · 3+3 side columns · 90% dial in music · sweep-arc cinema · zero-pillar nitro

import Foundation

// @ninebot-theme
// id: rallye
// name: RALLYE
// shortTag: RALLYE
// subtitle: 70s 拉力赛车仪表 · 哑光石墨黑 + 白盘红区 · 橙针 · 03 门牌与三枚辅助灯
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: retro, pointer, rally, gear, music
// entry: drawRallyeTheme
// nitroEntry: drawRallyeNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let ryRad: Double = 0.017453292519943295
private let ryTau: Double = 6.283185307179586
private let ryPi: Double = 3.141592653589793

private let ryPalette = DashThemePalette(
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

private func ryModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func ryMode(_ ctx: DashThemeContext) -> Int {
    return ryModeFromGear(ctx.effectiveGear)
}

private func ryAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func ryName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func ryRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func ryLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func ryLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func ryLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func ryMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func ryMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func ryFmtMMSS(_ totalSec: Double) -> String {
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



private func ryPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func ryPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func rySeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func rySegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func ryDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func ryRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func ryTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func ryQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func ryQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func ryHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func rySegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        ryPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                ryPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            ryPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func rySegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        ryQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            ryQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func ryBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func ryBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        ryQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            ryQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            ryQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}



// ===========================================================================
// 数值右锚家族共享骨架（7 档主/副色、数据行、音乐态左条与中栏、主入口）
// ===========================================================================

private func ryC1(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148, 168, 192) }
    if (mode == 0 || mode == 5) { return rgba(56, 178, 255) }
    if mode == -1 { return rgba(255, 122, 28) }
    if mode == 1 { return rgba(154, 166, 182) }
    if mode == 2 { return rgba(34, 232, 188) }
    if mode == 3 { return rgba(255, 210, 63) }
    if mode == 4 { return rgba(255, 32, 62) }
    return rgba(255, 210, 63)
}

private func ryC2(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(120, 130, 145) }
    if (mode == 0 || mode == 5) { return rgba(150, 215, 255) }
    if mode == -1 { return rgba(255, 175, 95) }
    if mode == 1 { return rgba(185, 192, 202) }
    if mode == 2 { return rgba(125, 240, 205) }
    if mode == 3 { return rgba(255, 228, 140) }
    if mode == 4 { return rgba(255, 120, 135) }
    return rgba(255, 228, 140)
}

// 主字：正向档显示速度数字，锁止档显示 P / H / N / R
private func ryBig(_ s: TelemetrySnapshot, _ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return dashboardSpeedText(s)
}

private func ryBigCaption(_ mode: Int) -> String {
    if mode == -2 { return "PARK · LOCKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    return "KM/H"
}

private func ryRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double, _ ls: Double, _ vs: Double, _ kern: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: ls, weight: DashFontWeight.semibold, color: withAlpha(labCol, alpha), align: DashTextAlign.left, kern: kern)
    canvas.drawText(text: value, x: xr, y: y, size: vs, weight: DashFontWeight.bold, color: withAlpha(valCol, alpha), align: DashTextAlign.right)
}

private func ryPowerText(_ kw: Double) -> String {
    return "\(fmt1(kw)) kW"
}

private func ryRangeText(_ s: TelemetrySnapshot) -> String {
    var out: String = "--"
    if let rk = s.vehicleRangeKm { out = "\(fmt0(rk)) km" }
    return out
}

private func ryBattText(_ ctx: DashThemeContext) -> String {
    if !ctx.battery.hasData { return "--" }
    return ctx.battery.percentText
}

// ---------- 音乐态左条（保留 电量% / 续航 / 功率 / 电压 / 行程 / 时钟） ----------
private func ryMusicStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, panel: DashColor, stroke: DashColor, ink: DashColor, sub: DashColor) {
    let x0 = 22.0 - (1.0 - alpha) * 22.0
    let y0 = 24.0
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    if panel.a > 0.01 {
        canvas.drawSolidCard(rect: DashRect(x: x0, y: y0, width: 214.0, height: 432.0), fill: withAlpha(panel, panel.a * alpha), stroke: withAlpha(stroke, stroke.a * alpha), radius: 12.0)
    }
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 22.0, width: 4.0, height: 14.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: "NOW PLAYING", x: x0 + 30.0, y: y0 + 29.0, size: 10.0, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.2)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: ryName(mode), x: x0 + 18.0, y: y0 + 58.0, size: 22.0, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.left, kern: 0.8)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "GEAR \(fmtInt2(gearRaw)) · LYRIC", x: x0 + 18.0, y: y0 + 84.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 100.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))

    let pct = toDouble(ctx.battery.percent ?? 0.0)
    let low = ctx.battery.hasData && pct <= 15.0
    let pctCol = low ? rgba(255.0, 74.0, 88.0) : ink
    canvas.drawText(text: "BATTERY", x: x0 + 18.0, y: y0 + 120.0, size: 10.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: ryBattText(ctx), x: x0 + 18.0, y: y0 + 150.0, size: 30.0, weight: DashFontWeight.heavy, color: withAlpha(pctCol, alpha), align: DashTextAlign.left, kern: 0.4)
    canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: 178.0, height: 4.0), fill: withAlpha(sub, 0.30 * alpha), stroke: noCol, radius: 2.0)
    if pct > 1.0 {
        let fw = dMax(4.0, 178.0 * dClamp(pct / 100.0, 0.0, 1.0))
        canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: fw, height: 4.0), fill: withAlpha(accent, alpha), stroke: noCol, radius: 2.0)
    }

    ryRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 208.0, "RANGE", ryRangeText(s), sub, ink, alpha, 10.0, 16.0, 1.6)
    ryRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 238.0, "POWER", ryPowerText(kw), sub, isRegen ? accent : ink, alpha, 10.0, 16.0, 1.6)
    ryRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 268.0, "VOLT", ctx.battery.voltageText ?? "--", sub, ink, alpha, 10.0, 16.0, 1.6)
    ryRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 298.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", sub, ink, alpha, 10.0, 16.0, 1.6)

    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 326.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0 + 18.0, y: y0 + 402.0, size: 20.0, weight: DashFontWeight.heavy, color: withAlpha(ink, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8)
}

// ---------- 音乐态中栏（封面 / 歌名 / 大字歌词 / 进度；style 0 无板 1 圆角卡 2 直角板） ----------
private func ryMusicStage(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, accent: DashColor, accent2: DashColor, alpha: Double, t: Double, wrapU: Int, ink: DashColor, sub: DashColor, panel: DashColor, stroke: DashColor, style: Int) {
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
    canvas.drawText(text: ryFmtMMSS(s.mediaDurationSec * prog), x: px0, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.5)
    canvas.drawText(text: ryFmtMMSS(s.mediaDurationSec), x: px0 + pwid, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.5)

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
public func drawRallyeTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "rallye", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let u = dMin(sx, sy)
    let mode = ryMode(ctx)
    let accent = ryC1(mode)
    let accent2 = ryC2(mode)
    let gearName = ryName(mode)
    let gearRaw = ryRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(19.0, 20.0, 22.0))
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

    ryBg(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearRaw, kw, isRegen, musicMix, t, nm, sFrac)
    ryNumeral(canvas, s, mode, accent, accent2, musicMix, t, nm)

    let aR = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aR > 0.01 {
        ryLeft(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearName, gearRaw, kw, isRegen, aR, t)
    }
    let aM = smoothstep(dClamp(musicMix / 0.7, 0.0, 1.0))
    if aM > 0.01 {
        ryStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearName, gearRaw, kw, isRegen, aM, t)
        ryLyric(canvas, ctx, s, sx, sy, u, mode, accent, accent2, aM, t)
    }

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        ryCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

// ---------- 轨道 / 圆弧小工具（指针与弧线共用） ----------
private func ryRad2(_ deg: Double) -> Double {
    return deg * 0.017453292519943295
}

private func ryPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos(ryRad2(deg))
}

private func ryPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin(ryRad2(deg))
}

private func ryFrac(_ v: Double) -> Double {
    return v - toDouble(floorInt(v))
}

private func ryHash(_ i: Int) -> Double {
    return hashUnit(i, 7)
}

private func ryArcLine(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0, endDeg: a1, color: col, lineWidth: w, cap: cap)
}


// ===========================================================================
// RALLYE · 70s 拉力指针 — centred retro-car pointer cluster (dial 512,238 · 90% in music)
// 哑光石墨黑仪表台 + 白盘 + 橙针 + 03 拉力门牌 + 三枚辅助灯
// ===========================================================================

// ---------- 几何工具（12 点方向为 0°，顺时针为正） ----------
private func ryAng(_ v: Double) -> Double {
    return -135.0 + v * 2.7
}

private func ryX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dSin(deg * 0.017453292519943295)
}

private func ryY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy - r * dCos(deg * 0.017453292519943295)
}

private func ryArc(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ d0: Double, _ d1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: d0 - 90.0, endDeg: d1 - 90.0, color: col, lineWidth: w, cap: cap)
}

private func ryRadial(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r0: Double, _ r1: Double, _ deg: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawLine(x1: ryX(cx, r0, deg), y1: ryY(cy, r0, deg), x2: ryX(cx, r1, deg), y2: ryY(cy, r1, deg), color: col, width: w, cap: cap)
}

private func rySpd(_ s: TelemetrySnapshot, _ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return roundInt(dClamp(s.speedKmh, 0.0, 999.0)) }
    return 0
}

private func ryGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func ryD1(_ v: Int) -> Int {
    return v % 10
}

private func ryD2(_ v: Int) -> Int {
    return (v / 10) % 10
}

private func ryD3(_ v: Int) -> Int {
    return (v / 100) % 10
}

private func ryDigit(_ d: Int) -> String {
    if d == 0 { return "0" }
    if d == 1 { return "1" }
    if d == 2 { return "2" }
    if d == 3 { return "3" }
    if d == 4 { return "4" }
    if d == 5 { return "5" }
    if d == 6 { return "6" }
    if d == 7 { return "7" }
    if d == 8 { return "8" }
    return "9"
}

// ---------- 玻璃高光 ----------
private func ryGlass(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ FR: Double, _ ds: Double, _ alpha: Double, _ acc: DashColor) {
    ryArc(canvas, cx, cy, FR * 0.88, -76.0, -18.0, rgba(255.0, 255.0, 255.0, 0.16 * alpha), 11.0 * ds, DashLineCap.round)
    ryArc(canvas, cx, cy, FR * 0.895, -66.0, -50.0, rgba(255.0, 255.0, 255.0, 0.30 * alpha), 4.0 * ds, DashLineCap.round)
    ryArc(canvas, cx, cy, FR * 0.90, 20.0, 58.0, withAlpha(acc, 0.26 * alpha), 2.6 * ds, DashLineCap.round)
}

private func ryBg(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, musicMix: Double, t: Double, nm: Double, sFrac: Double) {
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(19.0, 20.0, 22.0, 1.0))
    canvas.drawRadialGradient(cx: 512.0, cy: 220.0, radius: 580.0, colors: [rgba(33.0, 35.0, 39.0, 1.0), rgba(19.0, 20.0, 22.0, 1.0), rgba(8.0, 9.0, 10.0, 1.0)], locations: [0.0, 0.55, 1.0])
    var hy = -360.0
    while hy < 380.0 {
        canvas.drawLine(x1: hy, y1: 0.0, x2: hy + 104.0, y2: 480.0, color: rgba(255.0, 255.0, 255.0, 0.045), width: 1.0, cap: DashLineCap.butt)
        hy = hy + 46.0
    }
    canvas.fillRect(rect: DashRect(x: 0.0, y: 468.0, width: 1024.0, height: 12.0), color: rgba(255.0, 210.0, 63.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 468.0, width: 300.0, height: 12.0), color: rgba(226.0, 51.0, 42.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 724.0, y: 468.0, width: 300.0, height: 12.0), color: rgba(226.0, 51.0, 42.0, 1.0))
    let ds = dLerp(1.0, 0.9, musicMix)
    ryDial(canvas, s, mode, ds, 1.0, t, nm)
}

// ---------- 主表盘（居中，ds = 音乐态 0.9） ----------
private func ryDial(canvas: DashCanvas, s: TelemetrySnapshot, mode: Int, ds: Double, alpha: Double, t: Double, nm: Double) {
    let cx = 512.0
    let cy = 238.0
    let R = 214.0 * ds
    let FR = 194.0 * ds
    let ink = rgba(20.0, 20.0, 22.0, alpha)
    let red = rgba(226.0, 51.0, 42.0, alpha)
    let spd = rySpd(s, mode)
    let glyph = ryGlyph(mode)

    // 投影
    canvas.fillCircle(cx: cx + 3.0, cy: cy + 9.0 * ds, radius: R + 4.0, color: rgba(0.0, 0.0, 0.0, 0.72 * alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: R, color: rgba(74.0, 79.0, 85.0, alpha))
    canvas.fillCircle(cx: cx - 1.6 * ds, cy: cy - 1.6 * ds, radius: R - 2.6 * ds, color: rgba(120.0, 126.0, 132.0, alpha))
    ryArc(canvas, cx, cy, R - 4.2 * ds, -132.0, -28.0, rgba(190.0, 197.0, 204.0, 0.55 * alpha), 4.0 * ds, DashLineCap.round)
    ryArc(canvas, cx, cy, R - 4.4 * ds, 30.0, 140.0, rgba(10.0, 12.0, 14.0, 0.65 * alpha), 5.0 * ds, DashLineCap.round)
    canvas.fillCircle(cx: cx, cy: cy, radius: R - 13.0 * ds, color: rgba(12.0, 13.0, 14.0, alpha))
    // 表盘面
    canvas.fillCircle(cx: cx, cy: cy, radius: FR, color: rgba(244.0, 241.0, 232.0, alpha))
    canvas.drawArc(cx: cx, cy: cy, radius: FR, startDeg: 0.0, endDeg: 360.0, color: rgba(34.0, 36.0, 39.0, alpha), lineWidth: 2.0 * ds, cap: DashLineCap.butt)
    ryArc(canvas, cx, cy, FR - 8.0 * ds, 0.0, 360.0, rgba(34.0, 36.0, 39.0, 0.45 * alpha), 0.8 * ds, DashLineCap.butt)
    // 刻度（5 一格，10 一大格；区间末段变红）
    var v = 0.0
    while v <= 100.0 {
        let major = roundInt(v) % 10 == 0
        let dg = ryAng(v)
        let r1 = (major ? 170.0 : 180.0) * ds
        let r2 = 190.0 * ds
        let isRed = v >= 80.0
        let col = isRed ? red : ink
        let w = (major ? 2.8 : 1.2) * ds
        canvas.drawLine(x1: ryX(cx, r1, dg), y1: ryY(cy, r1, dg), x2: ryX(cx, r2, dg), y2: ryY(cy, r2, dg), color: withAlpha(col, (major ? 0.92 : 0.62) * alpha), width: w, cap: DashLineCap.butt)
        v = v + 5.0
    }
    // 刻度数字（动态映射 App 速度表满刻度）
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 65 ? 15 : 20)
    var nv = 0
    while nv <= maxInt {
        let pct = toDouble(nv) * 100.0 / scaleMax
        let dg = ryAng(pct)
        let nx = ryX(cx, 148.0 * ds, dg)
        let ny = ryY(cy, 148.0 * ds, dg)
        let isRed = pct >= 80.0
        let col = isRed ? red : ink
        canvas.drawText(text: "\(nv)", x: nx, y: ny, size: 25.0 * ds, weight: DashFontWeight.bold, color: withAlpha(col, alpha), align: DashTextAlign.center)
        nv = nv + nStep
    }
    
    // 红区弧
    ryArc(canvas, cx, cy, 191.0 * ds, ryAng(82.0), ryAng(100.0), withAlpha(red, 0.94 * alpha), 6.0 * ds, DashLineCap.butt)
    // 盘面字标
    
    canvas.drawText(text: "RALLYE", x: cx, y: cy - 106.0 * ds, size: 15.0 * ds, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.center, kern: 5.0)
    canvas.drawText(text: "AE5i · 1974 · GROUP 4", x: cx, y: cy - 88.0 * ds, size: 8.5 * ds, weight: DashFontWeight.bold, color: rgba(107.0, 107.0, 107.0, alpha), align: DashTextAlign.center, kern: 3.0)
    
    // 速度读数（窗 / 大字）
        if glyph != "" {
        canvas.drawText(text: glyph, x: cx, y: cy + 92.0 * ds, size: 48.0 * ds, weight: DashFontWeight.bold, color: withAlpha(ryC1(mode), alpha), align: DashTextAlign.center)
    } else {
        canvas.drawText(text: "\(spd)", x: cx, y: cy + 92.0 * ds, size: 48.0 * ds, weight: DashFontWeight.bold, color: withAlpha(ryC1(mode), alpha), align: DashTextAlign.center)
    }
    canvas.drawText(text: "KM/H", x: cx, y: cy + 117.0 * ds, size: 12.0 * ds, weight: DashFontWeight.bold, color: withAlpha(ryC1(mode), alpha), align: DashTextAlign.center, kern: 5.0)

    // 指针
    let frac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let ang = -135.0 + frac * 270.0 + nm * 1.8 * dSin(t * 47.0)
    let tipR = 180.0 * ds
    let tailR = -32.0 * ds
        canvas.drawLine(x1: ryX(cx, tailR, ang), y1: ryY(cy, tailR, ang), x2: ryX(cx, tipR, ang), y2: ryY(cy, tipR, ang), color: withAlpha(ryC1(mode), alpha), width: 5.0 * ds, cap: DashLineCap.round)
    // 中心帽
        canvas.fillCircle(cx: cx, cy: cy, radius: 14.0 * ds, color: rgba(23.0, 24.0, 26.0, alpha))
    canvas.drawArc(cx: cx, cy: cy, radius: 14.0 * ds, startDeg: 0.0, endDeg: 360.0, color: rgba(92.0, 97.0, 103.0, alpha), lineWidth: 1.6 * ds, cap: DashLineCap.butt)
    canvas.fillCircle(cx: cx, cy: cy, radius: 5.0 * ds, color: withAlpha(ryC1(mode), alpha))
    // 玻璃高光
    if 1.0 > 0.01 {
        ryGlass(canvas, cx, cy, FR, ds, 1.0, rgba(255.0, 255.0, 255.0, 0.4))
    }
}

// ---------- 骑行态左右数据（3 + 3）与饰件 ----------
private func ryLeft(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    let ink = rgba(244.0, 241.0, 232.0, alpha)
    let lab = rgba(169.0, 173.0, 178.0, alpha)
    let hAcc = ryC1(mode)
    let hAcc2 = ryC2(mode)
    let dim = rgba(139.0, 144.0, 150.0, alpha)
    let xL = 42.0 - (1.0 - alpha) * 16.0
    let xR = 982.0 + (1.0 - alpha) * 16.0
    let spd = rySpd(s, mode)
    let glyph = ryGlyph(mode)

    // 左：题头 / 档位名 / 下划线 / 三行
    
    canvas.drawText(text: "RALLYE · 1974", x: xL, y: 54.0, size: 12.5, weight: DashFontWeight.semibold, color: rgba(255.0, 210.0, 63.0, alpha), align: DashTextAlign.left, kern: 4.2)
    let gs = gearName == "ZEEHO SPORT" ? 42.0 : 58.0
    canvas.drawText(text: gearName, x: xL - 4.0, y: 122.0, size: gs * u, weight: DashFontWeight.bold, color: ink, align: DashTextAlign.left, kern: 3.0)
    canvas.fillRect(rect: DashRect(x: xL, y: 150.0, width: 104.0, height: 6.0), color: withAlpha(hAcc, alpha))
        canvas.fillRect(rect: DashRect(x: xL + 108.0, y: 150.0, width: 26.0, height: 6.0), color: rgba(226.0, 51.0, 42.0, alpha))
    var rli = 0
    while rli < 3 {
        let rly = 196.0 + toDouble(rli) * 34.0
        canvas.drawLine(x1: 150.0, y1: rly, x2: 208.0, y2: rly, color: rgba(244.0, 241.0, 232.0, 0.20 * alpha), width: 1.0, cap: DashLineCap.round)
        canvas.drawLine(x1: 856.0, y1: rly, x2: 914.0, y2: rly, color: rgba(244.0, 241.0, 232.0, 0.20 * alpha), width: 1.0, cap: DashLineCap.round)
        rli = rli + 1
    }

    ryRow(canvas, xL, 276.0, 200.0, "BATTERY", ryBattText(ctx), lab, ink, alpha, 13.0, 21.0, 2.4)
    ryRow(canvas, xL, 276.0, 234.0, "RANGE", ryRangeText(s), lab, ink, alpha, 13.0, 21.0, 2.4)
    ryRow(canvas, xL, 276.0, 268.0, "POWER", ryPowerText(kw), lab, ink, alpha, 13.0, 21.0, 2.4)
    canvas.drawText(text: "STAGE · 03/07", x: xR, y: 54.0, size: 12.5, weight: DashFontWeight.semibold, color: rgba(255.0, 210.0, 63.0, alpha), align: DashTextAlign.right, kern: 4.2)
    let topTxt = glyph != "" ? glyph : "\(spd)"
    canvas.drawText(text: topTxt, x: xR, y: 122.0, size: 58.0 * u, weight: DashFontWeight.bold, color: withAlpha(hAcc2, alpha), align: DashTextAlign.right, kern: 3.0)
    canvas.fillRect(rect: DashRect(x: 878.0, y: 150.0, width: 104.0, height: 6.0), color: withAlpha(hAcc2, alpha))
    ryRow(canvas, 748.0, xR, 200.0, "VOLT", ctx.battery.voltageText ?? "--", lab, ink, alpha, 13.0, 21.0, 2.4)
    ryRow(canvas, 748.0, xR, 234.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", lab, ink, alpha, 13.0, 21.0, 2.4)
    ryRow(canvas, 748.0, xR, 268.0, "CLOCK", snapshotClockText(s), lab, ink, alpha, 13.0, 21.0, 2.4)
    canvas.setFontDesign(design: DashFontDesign.serifOS)
    canvas.drawText(text: "EAST AFRICAN · 4-SPEED · 53 KM/H", x: xL, y: 444.0, size: 10.0, weight: DashFontWeight.medium, color: dim, align: DashTextAlign.left, kern: 2.2, skew: 0.18)
    canvas.drawText(text: "53 KM/H · RALLYE · 1974", x: xR, y: 444.0, size: 10.0, weight: DashFontWeight.medium, color: dim, align: DashTextAlign.right, kern: 2.2, skew: 0.18)
    
    // 03 拉力门牌
    canvas.drawPill(rect: DashRect(x: 42.0, y: 322.0, width: 112.0, height: 72.0), fill: rgba(244.0, 241.0, 232.0, alpha), stroke: rgba(20.0, 20.0, 22.0, alpha), radius: 4.0)
    canvas.drawPill(rect: DashRect(x: 47.0, y: 336.0, width: 102.0, height: 53.0), fill: rgba(244.0, 241.0, 232.0, alpha), stroke: rgba(20.0, 20.0, 22.0, 0.9 * alpha), radius: 2.0)
    canvas.fillRect(rect: DashRect(x: 42.0, y: 322.0, width: 112.0, height: 14.0), color: rgba(226.0, 51.0, 42.0, alpha))
    canvas.fillRect(rect: DashRect(x: 42.0, y: 322.0, width: 37.0, height: 14.0), color: rgba(255.0, 210.0, 63.0, alpha))
    canvas.drawText(text: "03", x: 98.0, y: 370.0, size: 44.0, weight: DashFontWeight.bold, color: rgba(20.0, 20.0, 22.0, alpha), align: DashTextAlign.center, kern: 1.0)
    // 三枚辅助灯
    ryLamp(canvas, 880.0, 360.0, rgba(255.0, 226.0, 122.0, alpha), alpha)
    ryLamp(canvas, 924.0, 360.0, rgba(255.0, 226.0, 122.0, alpha), alpha)
    ryLamp(canvas, 968.0, 360.0, rgba(246.0, 242.0, 224.0, alpha), alpha)
}

// ---------- 音乐态：左条 + 右侧歌词卡（表盘保持居中 90%） ----------
private func ryStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    ryMusicStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearRaw, kw, isRegen, alpha, rgba(14.0, 15.0, 17.0, 0.94), rgba(255.0, 210.0, 63.0, 0.26), rgba(244.0, 241.0, 232.0, alpha), rgba(169.0, 173.0, 178.0, alpha))
}

private func ryMusicRight(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, alpha: Double, t: Double) {
    let x0 = 792.0 - (1.0 - alpha) * 20.0
    let ink = rgba(244.0, 241.0, 232.0, alpha)
    let sub = rgba(169.0, 173.0, 178.0, alpha)
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    canvas.drawSolidCard(rect: DashRect(x: 778.0, y: 24.0, width: 224.0, height: 432.0), fill: rgba(14.0, 15.0, 17.0, 0.94), stroke: rgba(255.0, 210.0, 63.0, 0.26), radius: 12.0)
    canvas.fillRect(rect: DashRect(x: x0, y: 44.0, width: 4.0, height: 12.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: "LYRIC", x: x0 + 10.0, y: 50.0, size: 9.5, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.4)
    // 封面 / 标题
    let asz = 54.0 * u
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: x0 + asz * 0.5, cy: 76.0 + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawSolidCard(rect: DashRect(x: x0, y: 76.0, width: asz, height: asz), fill: withAlpha(mixColor(rgba(14.0, 15.0, 17.0, 0.94), accent2, 0.26), alpha), stroke: withAlpha(sub, 0.5 * alpha), radius: 6.0)
        canvas.drawArc(cx: x0 + asz * 0.5, cy: 76.0 + asz * 0.5, radius: asz * 0.28, startDeg: 0.0, endDeg: 360.0, color: withAlpha(accent, 0.85 * alpha), lineWidth: 1.8 * u, cap: DashLineCap.butt)
        canvas.fillCircle(cx: x0 + asz * 0.5, cy: 76.0 + asz * 0.5, radius: asz * 0.05, color: withAlpha(accent, alpha))
    }
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let titleLine = strWrapLine(titleRaw, 10, 0)
    let artistLine = strWrapLine(s.mediaArtist, 14, 0)
    if strLen(titleLine) > 0 {
        canvas.drawText(text: titleLine, x: x0 + 62.0, y: 92.0, size: 12.5 * u, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.left)
    }
    if strLen(artistLine) > 0 {
        canvas.drawText(text: artistLine, x: x0 + 62.0, y: 112.0, size: 9.5 * u, weight: DashFontWeight.medium, color: withAlpha(sub, alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.fillRect(rect: DashRect(x: x0, y: 148.0, width: 196.0, height: 1.0), color: withAlpha(sub, 0.3 * alpha))
    // 上一句
    let prev = ctx.fx.previousMediaTitle
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 16, 0), x: x0, y: 166.0, size: 10.5 * u, weight: DashFontWeight.medium, color: withAlpha(sub, 0.65 * alpha), align: DashTextAlign.left)
    }
    // 当前歌词
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lyricFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.40, 0.0, 1.0))
    let lyricY = (1.0 - lyricFade) * 8.0
    let lyricA = alpha * (0.25 + 0.75 * lyricFade)
    let line0 = strWrapLine(lyric, 18, 0)
    let line1 = strWrapLine(lyric, 18, 1)
    canvas.setFontDesign(design: DashFontDesign.standard)
    if strLen(line0) > 0 {
        canvas.drawText(text: line0, x: x0, y: 232.0 + lyricY, size: 20.0 * u, weight: DashFontWeight.heavy, color: withAlpha(ink, lyricA), align: DashTextAlign.left, glowColor: withAlpha(accent, 0.32 * lyricA))
    }
    if strLen(line1) > 0 {
        canvas.drawText(text: line1, x: x0, y: 266.0 + lyricY, size: 20.0 * u, weight: DashFontWeight.heavy, color: withAlpha(ink, 0.94 * alpha), align: DashTextAlign.left)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
    // 进度
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.drawPill(rect: DashRect(x: x0, y: 316.0, width: 194.0, height: 3.0), fill: withAlpha(sub, 0.34 * alpha), stroke: noCol, radius: 1.5)
    if prog > 0.004 {
        canvas.drawPill(rect: DashRect(x: x0, y: 316.0, width: dMax(3.0, 194.0 * prog), height: 3.0), fill: withAlpha(accent, alpha), stroke: noCol, radius: 1.5)
        canvas.fillCircle(cx: x0 + 194.0 * prog, cy: 317.5, radius: 3.0 * u, color: withAlpha(ink, alpha))
    }
    canvas.drawText(text: ryFmtMMSS(s.mediaDurationSec * prog), x: x0, y: 332.0, size: 9.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: ryFmtMMSS(s.mediaDurationSec), x: x0 + 194.0, y: 332.0, size: 9.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.right, monoDigits: true)
    canvas.fillRect(rect: DashRect(x: x0, y: 356.0, width: 196.0, height: 1.0), color: withAlpha(sub, 0.3 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0, y: 398.0, size: 19.0 * u, weight: DashFontWeight.heavy, color: withAlpha(ink, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8)
    canvas.drawText(text: "\(ryGlyph(mode) == "" ? "" : "ryGlyph(mode) · ")\(fmt1(s.displayedTripDistanceKm)) km", x: x0 + 196.0, y: 398.0, size: 10.5 * u, weight: DashFontWeight.semibold, color: withAlpha(sub, 0.92 * alpha), align: DashTextAlign.right)
}

private func ryLyric(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, alpha: Double, t: Double) {
    ryMusicRight(canvas, ctx, s, sx, sy, u, mode, accent, accent2, alpha, t)
}

// 数值钩子（本家族无数值右锚字，保留空实现）
private func ryNumeral(canvas: DashCanvas, s: TelemetrySnapshot, mode: Int, accent: DashColor, accent2: DashColor, musicMix: Double, t: Double, nm: Double) {
    let unused = accent.a + accent2.a
    if unused < -1.0 { return }
}

// ---------- SPORT 过场（1.2s） ----------
private func ryCinema(canvas: DashCanvas, _ el: Double) {
    let alpha = 1.0
    let bg = rgba(8.0, 9.0, 10.0, alpha)
    let cA = rgba(244.0, 241.0, 232.0, alpha)
    let cB = rgba(255.0, 210.0, 63.0, alpha)
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 1.0) / 0.2, 0.0, 1.0))
    let a = aIn * aOut
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: withAlpha(bg, 0.90 * a))
    // 高速扫过弧线（表针扫速感）
    let p1 = smoothstep(dClamp(el / 0.32, 0.0, 1.0)) * aOut
    ryArc(canvas, 512.0, 240.0, 214.0, -135.0, -135.0 + 270.0 * p1, withAlpha(cA, 0.85 * aOut), 4.0, DashLineCap.round)
    ryArc(canvas, 512.0, 240.0, 198.0, -135.0, -135.0 + 270.0 * p1, withAlpha(cB, 0.55 * aOut), 2.0, DashLineCap.round)
    // 横向色带
    let p0 = smoothstep(dClamp(el / 0.22, 0.0, 1.0))
    let bw = 860.0 * p0 * (1.0 - 0.0 * p1)
    canvas.fillRect(rect: DashRect(x: 512.0 - bw * 0.5, y: 166.0, width: bw, height: 3.0), color: withAlpha(cA, 0.9 * aOut))
    canvas.fillRect(rect: DashRect(x: 512.0 - bw * 0.5, y: 330.0, width: bw, height: 3.0), color: withAlpha(cB, 0.9 * aOut))
    // 大字
    let p2 = smoothstep(dClamp((el - 0.16) / 0.24, 0.0, 1.0)) * aOut
    let slide = (1.0 - p2) * 36.0
    
    canvas.drawText(text: "ZEEHO", x: 512.0 - slide, y: 206.0, size: 76.0, weight: DashFontWeight.bold, color: withAlpha(cA, p2), align: DashTextAlign.center, kern: 14.0)
    canvas.drawText(text: "SPORT", x: 512.0 + slide, y: 290.0, size: 118.0, weight: DashFontWeight.bold, color: withAlpha(cB, p2), align: DashTextAlign.center, kern: 10.0, glowColor: withAlpha(cB, 0.36 * p2))
    canvas.drawText(text: "GEAR 04 · ZEEHO SPORT · SPECIAL STAGE", x: 512.0, y: 396.0, size: 13.0, weight: DashFontWeight.semibold, color: withAlpha(cA, 0.92 * p2), align: DashTextAlign.center, kern: 4.0)
    

}

// ---------- 氮气：表盘脉冲环 + 边缘速度划痕 + 指针抖动（零灯柱） ----------
public func drawRallyeNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let mode = ryModeFromGear(ctx.s.vehicleGear)
    let accent = ryC1(mode)
    let accent2 = ryC2(mode)
    let nt = ctx.fx.effectTime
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

    // 表盘背后辉光
    canvas.drawRadialGradient(cx: 512.0, cy: 238.0, radius: 340.0, colors: [withAlpha(accent, 0.26 * nm), withAlpha(accent2, 0.12 * nm), withAlpha(accent, 0.0)], locations: [0.0, 0.5, 1.0])
    // 表圈外的扩散脉冲弧（270° 扫角带）
    var k = 0
    while k < 3 {
        let ph = ryFrac(nt * 0.85 + toDouble(k) * 0.33)
        let rr = 214.0 + 10.0 + toDouble(k) * 26.0 + ph * 34.0
        let ra = nm * (1.0 - ph) * 0.72
        ryArc(canvas, 512.0, 238.0, rr, -135.0, 135.0, withAlpha(k % 2 == 0 ? accent : accent2, ra), k == 0 ? 4.0 : 2.2, DashLineCap.round)
        k = k + 1
    }
    // 上下边缘速度划痕
    var i = 0
    while i < 14 {
        let ph = ryFrac(nt * (1.5 + ryHash(i + 3) * 1.2) + ryHash(i + 17))
        let y = i < 7 ? 14.0 + toDouble(i) * 7.0 : 418.0 + toDouble(i - 7) * 7.0
        let len = 90.0 + 200.0 * ryHash(i + 7)
        let x = -220.0 + ph * 1480.0
        let a = nm * 0.78 * dSin(pi * ph)
        if a > 0.02 {
            let col = i % 3 == 0 ? accent2 : accent
            canvas.drawLine(x1: dMax(0.0, x), y1: y, x2: dMin(1024.0, x + len), y2: y, color: withAlpha(col, a), width: i % 4 == 0 ? 3.2 : 1.6, cap: DashLineCap.round)
        }
        i = i + 1
    }
    // 边线
    canvas.fillRect(rect: DashRect(x: 0.0, y: 6.0, width: 1024.0 * nm, height: 2.4), color: withAlpha(accent, 0.9 * nm))
    canvas.fillRect(rect: DashRect(x: 1024.0 - 1024.0 * nm, y: 471.0, width: 1024.0 * nm, height: 2.4), color: withAlpha(accent2, 0.9 * nm))
    // 三枚辅助灯全亮并射出光锥
    var li = 0
    while li < 3 {
        let lx = 880.0 + toDouble(li) * 44.0
        let lc = li == 2 ? rgba(246.0, 242.0, 224.0) : rgba(255.0, 226.0, 122.0)
        let fl = 0.6 + 0.4 * dSin(nt * 16.0 + toDouble(li) * 0.9)
        canvas.drawRadialGradient(cx: lx, cy: 360.0, radius: 44.0, colors: [withAlpha(lc, 0.65 * nm * fl), withAlpha(lc, 0.0)], locations: [0.0, 1.0])
        ryTri(canvas, lx - 9.0, 360.0, lx + 9.0, 360.0, lx + 66.0, 252.0, withAlpha(lc, 0.16 * nm * fl))
        ryTri(canvas, lx - 12.0, 360.0, lx + 12.0, 360.0, lx + 114.0, 282.0, withAlpha(lc, 0.08 * nm * fl))
        li = li + 1
    }
    if nt >= 0.0 && nt < 0.14 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(255.0, 250.0, 240.0, (1.0 - nt / 0.14) * 0.24))
    }
    canvas.restore()
}

private func ryLamp(canvas: DashCanvas, _ x: Double, _ y: Double, _ col: DashColor, _ alpha: Double) {
    canvas.fillCircle(cx: x, cy: y, radius: 15.0, color: rgba(34.0, 36.0, 40.0, alpha))
    canvas.drawArc(cx: x, cy: y, radius: 15.0, startDeg: 0.0, endDeg: 360.0, color: rgba(111.0, 116.0, 122.0, alpha), lineWidth: 2.5, cap: DashLineCap.butt)
    canvas.fillCircle(cx: x, cy: y, radius: 10.0, color: col)
    canvas.fillCircle(cx: x - 3.0, cy: y - 3.0, radius: 3.0, color: rgba(255.0, 255.0, 255.0, 0.55 * alpha))
}
