// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// MINI v1.0 — MINI · 60s 英国小车指针 for ZEEHO AE5i (1024x480)
// centred dial (512,238) · 3+3 side columns · 90% dial in music · sweep-arc cinema · zero-pillar nitro

import Foundation

// @ninebot-theme
// id: mini
// name: MINI
// shortTag: MINI
// subtitle: 60s 英国小车仪表 · 淡蓝车漆仪表台 + 黑盘白字大表 · 白针红尖
// author: MUSE
// appearance: light
// brands: all
// screens: all
// tags: retro, pointer, light, gear, music
// entry: drawMiniTheme
// nitroEntry: drawMiniNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let mnRad: Double = 0.017453292519943295
private let mnTau: Double = 6.283185307179586
private let mnPi: Double = 3.141592653589793

private let mnPalette = DashThemePalette(
    isDark: false,
    bgPrimary: rgba(126.0, 167.0, 191.0, 1.0),
    surfaceFill: rgba(244.0, 245.0, 246.0, 1.0),
    surfaceStroke: rgba(15.0, 34.0, 48.0, 0.85),
    trackFill: rgba(15.0, 34.0, 48.0, 0.16),
    textPrimary: rgba(15.0, 34.0, 48.0, 1.0),
    textSecondary: rgba(38.0, 66.0, 88.0, 1.0),
    textMuted: rgba(70.0, 100.0, 120.0, 1.0),
    accentPrimary: rgba(210.0, 74.0, 42.0, 1.0),
    accentSecondary: rgba(15.0, 34.0, 48.0, 1.0),
    accentWarn: rgba(255.0, 180.0, 50.0, 1.0),
    accentDanger: rgba(190.0, 50.0, 40.0, 1.0),
    accentRegen: rgba(30.0, 120.0, 170.0, 1.0)
)

// MARK: - 7 档解析（逐项显式判断：-3=P / -2=H / -1=R / 0=N / 1=ASSIST / 2=ECO / 3=STREET / 4=ZEEHO SPORT）
// 返回内部 mode：-2=PARK, 0=HILL HOLD, 5=NEUTRAL, -1=REVERSE, 1..4=正向档

private func mnModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func mnMode(_ ctx: DashThemeContext) -> Int {
    return mnModeFromGear(ctx.effectiveGear)
}

private func mnAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func mnName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func mnRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func mnLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func mnLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func mnLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func mnMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func mnMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func mnFmtMMSS(_ totalSec: Double) -> String {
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



private func mnPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func mnPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func mnSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func mnSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func mnDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func mnRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func mnTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func mnQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func mnQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func mnHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func mnSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        mnPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                mnPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            mnPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func mnSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        mnQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            mnQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func mnBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func mnBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        mnQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            mnQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            mnQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}



// ===========================================================================
// 数值右锚家族共享骨架（7 档主/副色、数据行、音乐态左条与中栏、主入口）
// ===========================================================================

private func mnC1(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148, 168, 192) }
    if (mode == 0 || mode == 5) { return rgba(56, 178, 255) }
    if mode == -1 { return rgba(255, 122, 28) }
    if mode == 1 { return rgba(154, 166, 182) }
    if mode == 2 { return rgba(34, 232, 188) }
    if mode == 3 { return rgba(255, 182, 48) }
    if mode == 4 { return rgba(255, 32, 62) }
    return rgba(255, 182, 48)
}

private func mnC2(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(95, 110, 135) }
    if (mode == 0 || mode == 5) { return rgba(35, 120, 200) }
    if mode == -1 { return rgba(220, 110, 35) }
    if mode == 1 { return rgba(105, 115, 130) }
    if mode == 2 { return rgba(20, 160, 120) }
    if mode == 3 { return rgba(200, 140, 35) }
    if mode == 4 { return rgba(210, 35, 55) }
    return rgba(200, 140, 35)
}

// 主字：正向档显示速度数字，锁止档显示 P / H / N / R
private func mnBig(_ s: TelemetrySnapshot, _ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return dashboardSpeedText(s)
}

private func mnBigCaption(_ mode: Int) -> String {
    if mode == -2 { return "PARK · LOCKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    return "KM/H"
}

private func mnRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double, _ ls: Double, _ vs: Double, _ kern: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: ls, weight: DashFontWeight.semibold, color: withAlpha(labCol, alpha), align: DashTextAlign.left, kern: kern)
    canvas.drawText(text: value, x: xr, y: y, size: vs, weight: DashFontWeight.bold, color: withAlpha(valCol, alpha), align: DashTextAlign.right)
}

private func mnPowerText(_ kw: Double) -> String {
    return "\(fmt1(kw)) kW"
}

private func mnRangeText(_ s: TelemetrySnapshot) -> String {
    var out: String = "--"
    if let rk = s.vehicleRangeKm { out = "\(fmt0(rk)) km" }
    return out
}

private func mnBattText(_ ctx: DashThemeContext) -> String {
    if !ctx.battery.hasData { return "--" }
    return ctx.battery.percentText
}

// ---------- 音乐态左条（保留 电量% / 续航 / 功率 / 电压 / 行程 / 时钟） ----------
private func mnMusicStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, panel: DashColor, stroke: DashColor, ink: DashColor, sub: DashColor) {
    let x0 = 22.0 - (1.0 - alpha) * 22.0
    let y0 = 24.0
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    if panel.a > 0.01 {
        canvas.drawSolidCard(rect: DashRect(x: x0, y: y0, width: 214.0, height: 432.0), fill: withAlpha(panel, panel.a * alpha), stroke: withAlpha(stroke, stroke.a * alpha), radius: 12.0)
    }
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 22.0, width: 4.0, height: 14.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: "NOW PLAYING", x: x0 + 30.0, y: y0 + 29.0, size: 10.0, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.2)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: mnName(mode), x: x0 + 18.0, y: y0 + 58.0, size: 22.0, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.left, kern: 0.8)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "GEAR \(fmtInt2(gearRaw)) · LYRIC", x: x0 + 18.0, y: y0 + 84.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 100.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))

    let pct = toDouble(ctx.battery.percent ?? 0.0)
    let low = ctx.battery.hasData && pct <= 15.0
    let pctCol = low ? rgba(255.0, 74.0, 88.0) : ink
    canvas.drawText(text: "BATTERY", x: x0 + 18.0, y: y0 + 120.0, size: 10.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: mnBattText(ctx), x: x0 + 18.0, y: y0 + 150.0, size: 30.0, weight: DashFontWeight.heavy, color: withAlpha(pctCol, alpha), align: DashTextAlign.left, kern: 0.4)
    canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: 178.0, height: 4.0), fill: withAlpha(sub, 0.30 * alpha), stroke: noCol, radius: 2.0)
    if pct > 1.0 {
        let fw = dMax(4.0, 178.0 * dClamp(pct / 100.0, 0.0, 1.0))
        canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: fw, height: 4.0), fill: withAlpha(accent, alpha), stroke: noCol, radius: 2.0)
    }

    mnRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 208.0, "RANGE", mnRangeText(s), sub, ink, alpha, 10.0, 16.0, 1.6)
    mnRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 238.0, "POWER", mnPowerText(kw), sub, isRegen ? accent : ink, alpha, 10.0, 16.0, 1.6)
    mnRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 268.0, "VOLT", ctx.battery.voltageText ?? "--", sub, ink, alpha, 10.0, 16.0, 1.6)
    mnRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 298.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", sub, ink, alpha, 10.0, 16.0, 1.6)

    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 326.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0 + 18.0, y: y0 + 402.0, size: 20.0, weight: DashFontWeight.heavy, color: withAlpha(ink, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8)
}

// ---------- 音乐态中栏（封面 / 歌名 / 大字歌词 / 进度；style 0 无板 1 圆角卡 2 直角板） ----------
private func mnMusicStage(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, accent: DashColor, accent2: DashColor, alpha: Double, t: Double, wrapU: Int, ink: DashColor, sub: DashColor, panel: DashColor, stroke: DashColor, style: Int) {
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
    canvas.drawText(text: mnFmtMMSS(s.mediaDurationSec * prog), x: px0, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.5)
    canvas.drawText(text: mnFmtMMSS(s.mediaDurationSec), x: px0 + pwid, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.5)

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
public func drawMiniTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "mini", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let u = dMin(sx, sy)
    let mode = mnMode(ctx)
    let accent = mnC1(mode)
    let accent2 = mnC2(mode)
    let gearName = mnName(mode)
    let gearRaw = mnRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(126.0, 167.0, 191.0))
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

    mnBg(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearRaw, kw, isRegen, musicMix, t, nm, sFrac)
    mnNumeral(canvas, s, mode, accent, accent2, musicMix, t, nm)

    let aR = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aR > 0.01 {
        mnLeft(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearName, gearRaw, kw, isRegen, aR, t)
    }
    let aM = smoothstep(dClamp(musicMix / 0.7, 0.0, 1.0))
    if aM > 0.01 {
        mnStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearName, gearRaw, kw, isRegen, aM, t)
        mnLyric(canvas, ctx, s, sx, sy, u, mode, accent, accent2, aM, t)
    }

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        mnCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

// ---------- 轨道 / 圆弧小工具（指针与弧线共用） ----------
private func mnRad2(_ deg: Double) -> Double {
    return deg * 0.017453292519943295
}

private func mnPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos(mnRad2(deg))
}

private func mnPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin(mnRad2(deg))
}

private func mnFrac(_ v: Double) -> Double {
    return v - toDouble(floorInt(v))
}

private func mnHash(_ i: Int) -> Double {
    return hashUnit(i, 7)
}

private func mnArcLine(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0, endDeg: a1, color: col, lineWidth: w, cap: cap)
}


// ===========================================================================
// MINI · 60s 英国小车指针 — centred retro-car pointer cluster (dial 512,238 · 90% in music)
// 淡蓝车漆仪表台 + 中置黑盘白字大表 + 白针红尖
// ===========================================================================

// ---------- 几何工具（12 点方向为 0°，顺时针为正） ----------
private func mnAng(_ v: Double) -> Double {
    return -135.0 + v * 2.7
}

private func mnX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dSin(deg * 0.017453292519943295)
}

private func mnY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy - r * dCos(deg * 0.017453292519943295)
}

private func mnArc(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ d0: Double, _ d1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: d0 - 90.0, endDeg: d1 - 90.0, color: col, lineWidth: w, cap: cap)
}

private func mnRadial(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r0: Double, _ r1: Double, _ deg: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawLine(x1: mnX(cx, r0, deg), y1: mnY(cy, r0, deg), x2: mnX(cx, r1, deg), y2: mnY(cy, r1, deg), color: col, width: w, cap: cap)
}

private func mnSpd(_ s: TelemetrySnapshot, _ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return roundInt(dClamp(s.speedKmh, 0.0, 999.0)) }
    return 0
}

private func mnGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func mnD1(_ v: Int) -> Int {
    return v % 10
}

private func mnD2(_ v: Int) -> Int {
    return (v / 10) % 10
}

private func mnD3(_ v: Int) -> Int {
    return (v / 100) % 10
}

private func mnDigit(_ d: Int) -> String {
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
private func mnGlass(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ FR: Double, _ ds: Double, _ alpha: Double, _ acc: DashColor) {
    mnArc(canvas, cx, cy, FR * 0.88, -76.0, -18.0, rgba(255.0, 255.0, 255.0, 0.16 * alpha), 11.0 * ds, DashLineCap.round)
    mnArc(canvas, cx, cy, FR * 0.895, -66.0, -50.0, rgba(255.0, 255.0, 255.0, 0.30 * alpha), 4.0 * ds, DashLineCap.round)
    mnArc(canvas, cx, cy, FR * 0.90, 20.0, 58.0, withAlpha(acc, 0.26 * alpha), 2.6 * ds, DashLineCap.round)
}

private func mnBg(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, musicMix: Double, t: Double, nm: Double, sFrac: Double) {
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(126.0, 167.0, 191.0, 1.0))
    canvas.drawRadialGradient(cx: 512.0, cy: 192.0, radius: 600.0, colors: [rgba(150.0, 191.0, 212.0, 1.0), rgba(126.0, 167.0, 191.0, 1.0), rgba(95.0, 138.0, 163.0, 1.0)], locations: [0.0, 0.55, 1.0])
    canvas.fillRect(rect: DashRect(x: 26.0, y: 458.0, width: 972.0, height: 1.0), color: rgba(15.0, 34.0, 48.0, 0.35))
    canvas.fillRect(rect: DashRect(x: 26.0, y: 463.0, width: 972.0, height: 1.0), color: rgba(15.0, 34.0, 48.0, 0.20))
    let ds = dLerp(1.0, 0.9, musicMix)
    mnDial(canvas, s, mode, ds, 1.0, t, nm)
}

// ---------- 主表盘（居中，ds = 音乐态 0.9） ----------
private func mnDial(canvas: DashCanvas, s: TelemetrySnapshot, mode: Int, ds: Double, alpha: Double, t: Double, nm: Double) {
    let cx = 512.0
    let cy = 238.0
    let R = 216.0 * ds
    let FR = 194.0 * ds
    let ink = rgba(244.0, 245.0, 246.0, alpha)
    let red = rgba(210.0, 74.0, 42.0, alpha)
    let spd = mnSpd(s, mode)
    let glyph = mnGlyph(mode)

    // 投影
    canvas.fillCircle(cx: cx + 3.0, cy: cy + 9.0 * ds, radius: R + 4.0, color: rgba(8.0, 32.0, 46.0, 0.55 * alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: R, color: rgba(114.0, 120.0, 126.0, alpha))
    canvas.fillCircle(cx: cx - 1.8 * ds, cy: cy - 1.8 * ds, radius: R - 2.8 * ds, color: rgba(212.0, 217.0, 220.0, alpha))
    mnArc(canvas, cx, cy, R - 4.2 * ds, -132.0, -22.0, rgba(255.0, 255.0, 255.0, 0.92 * alpha), 4.4 * ds, DashLineCap.round)
    mnArc(canvas, cx, cy, R - 4.4 * ds, 24.0, 140.0, rgba(34.0, 40.0, 46.0, 0.58 * alpha), 5.0 * ds, DashLineCap.round)
    canvas.fillCircle(cx: cx, cy: cy, radius: R - 13.0 * ds, color: rgba(10.0, 10.0, 12.0, alpha))
    // 表盘面
    canvas.fillCircle(cx: cx, cy: cy, radius: FR, color: rgba(18.0, 20.0, 23.0, alpha))
    canvas.drawArc(cx: cx, cy: cy, radius: FR, startDeg: 0.0, endDeg: 360.0, color: rgba(52.0, 56.0, 61.0, alpha), lineWidth: 2.0 * ds, cap: DashLineCap.butt)
    mnArc(canvas, cx, cy, FR - 7.0 * ds, 0.0, 360.0, rgba(255.0, 255.0, 255.0, 0.20 * alpha), 0.8 * ds, DashLineCap.butt)
    // 刻度（5 一格，10 一大格；区间末段变红）
    var v = 0.0
    while v <= 100.0 {
        let major = roundInt(v) % 10 == 0
        let dg = mnAng(v)
        let r1 = (major ? 168.0 : 180.0) * ds
        let r2 = 189.0 * ds
        let isRed = v >= 999.0
        let col = isRed ? red : ink
        let w = (major ? 2.6 : 1.2) * ds
        canvas.drawLine(x1: mnX(cx, r1, dg), y1: mnY(cy, r1, dg), x2: mnX(cx, r2, dg), y2: mnY(cy, r2, dg), color: withAlpha(col, (major ? 0.92 : 0.62) * alpha), width: w, cap: DashLineCap.butt)
        v = v + 5.0
    }
    // 刻度数字（动态映射 App 速度表满刻度）
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 105 ? 10 : 20)
    var nv = 0
    while nv <= maxInt {
        let pct = toDouble(nv) * 100.0 / scaleMax
        let dg = mnAng(pct)
        let nx = mnX(cx, 142.0 * ds, dg)
        let ny = mnY(cy, 142.0 * ds, dg)
        let isRed = pct >= 999.0
        let col = isRed ? red : ink
        canvas.drawText(text: "\(nv)", x: nx, y: ny, size: 21.0 * ds, weight: DashFontWeight.bold, color: withAlpha(col, alpha), align: DashTextAlign.center)
        nv = nv + nStep
    }
    
    // 红区弧

    // 盘面字标
    
    canvas.drawText(text: "ZEEHO", x: cx, y: cy - 104.0 * ds, size: 13.0 * ds, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.center, kern: 4.4)
    canvas.drawText(text: "AE5i · 1965", x: cx, y: cy - 88.0 * ds, size: 8.5 * ds, weight: DashFontWeight.bold, color: rgba(154.0, 161.0, 169.0, alpha), align: DashTextAlign.center, kern: 3.0)
    
    // 速度读数（窗 / 大字）
        if glyph != "" {
        canvas.drawText(text: glyph, x: cx, y: cy + 90.0 * ds, size: 48.0 * ds, weight: DashFontWeight.bold, color: withAlpha(mnC1(mode), alpha), align: DashTextAlign.center)
    } else {
        canvas.drawText(text: "\(spd)", x: cx, y: cy + 90.0 * ds, size: 48.0 * ds, weight: DashFontWeight.bold, color: withAlpha(mnC1(mode), alpha), align: DashTextAlign.center)
    }
    canvas.drawText(text: "KM/H", x: cx, y: cy + 115.0 * ds, size: 11.5 * ds, weight: DashFontWeight.bold, color: withAlpha(mnC1(mode), alpha), align: DashTextAlign.center, kern: 5.0)

    // 指针
    let frac = (mode >= 1 && mode <= 4) ? dClamp(s.speedKmh / scaleMax, 0.0, 1.0) : 0.0
    let ang = -135.0 + frac * 270.0 + nm * 1.8 * dSin(t * 47.0)
    let tipR = 180.0 * ds
    let tailR = -32.0 * ds
        let midR = tipR * 0.77
    canvas.drawLine(x1: mnX(cx, tailR, ang), y1: mnY(cy, tailR, ang), x2: mnX(cx, midR, ang), y2: mnY(cy, midR, ang), color: rgba(233.0, 236.0, 239.0, alpha), width: 4.4 * ds, cap: DashLineCap.round)
    canvas.drawLine(x1: mnX(cx, midR, ang), y1: mnY(cy, midR, ang), x2: mnX(cx, tipR, ang), y2: mnY(cy, tipR, ang), color: withAlpha(mnC1(mode), alpha), width: 4.8 * ds, cap: DashLineCap.round)
    // 中心帽
        canvas.fillCircle(cx: cx, cy: cy, radius: 13.0 * ds, color: rgba(160.0, 165.0, 171.0, alpha))
    canvas.fillCircle(cx: cx - 2.2 * ds, cy: cy - 2.8 * ds, radius: 7.2 * ds, color: rgba(240.0, 243.0, 246.0, 0.7 * alpha))
    canvas.fillCircle(cx: cx, cy: cy, radius: 4.5 * ds, color: rgba(15.0, 34.0, 48.0, alpha))
    // 玻璃高光
    if 1.0 > 0.01 {
        mnGlass(canvas, cx, cy, FR, ds, 1.0, rgba(255.0, 255.0, 255.0, 0.4))
    }
}

// ---------- 骑行态左右数据（3 + 3）与饰件 ----------
private func mnLeft(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    let ink = rgba(15.0, 34.0, 48.0, alpha)
    let lab = rgba(15.0, 34.0, 48.0, 0.72)
    let hAcc = mnC1(mode)
    let hAcc2 = mnC2(mode)
    let dim = rgba(15.0, 34.0, 48.0, 0.72)
    let xL = 42.0 - (1.0 - alpha) * 16.0
    let xR = 982.0 + (1.0 - alpha) * 16.0
    let spd = mnSpd(s, mode)
    let glyph = mnGlyph(mode)

    // 左：题头 / 档位名 / 下划线 / 三行
    
    canvas.drawText(text: "MINI · 1965", x: xL, y: 54.0, size: 12.5, weight: DashFontWeight.semibold, color: rgba(15.0, 34.0, 48.0, alpha), align: DashTextAlign.left, kern: 4.2)
    let gs = gearName == "ZEEHO SPORT" ? 40.0 : 56.0
    canvas.drawText(text: gearName, x: xL - 4.0, y: 122.0, size: gs * u, weight: DashFontWeight.bold, color: ink, align: DashTextAlign.left, kern: 4.0)
    canvas.fillRect(rect: DashRect(x: xL, y: 150.0, width: 86.0, height: 4.0), color: withAlpha(hAcc, alpha))
        canvas.fillRect(rect: DashRect(x: xL + 92.0, y: 150.0, width: 22.0, height: 4.0), color: rgba(210.0, 74.0, 42.0, alpha))
    var rli = 0
    while rli < 3 {
        let rly = 196.0 + toDouble(rli) * 34.0
        canvas.drawLine(x1: 150.0, y1: rly, x2: 208.0, y2: rly, color: rgba(15.0, 34.0, 48.0, 0.30 * alpha), width: 1.0, cap: DashLineCap.round)
        canvas.drawLine(x1: 856.0, y1: rly, x2: 914.0, y2: rly, color: rgba(15.0, 34.0, 48.0, 0.30 * alpha), width: 1.0, cap: DashLineCap.round)
        rli = rli + 1
    }

    mnRow(canvas, xL, 276.0, 200.0, "BATTERY", mnBattText(ctx), lab, ink, alpha, 12.5, 20.0, 2.4)
    mnRow(canvas, xL, 276.0, 234.0, "RANGE", mnRangeText(s), lab, ink, alpha, 12.5, 20.0, 2.4)
    mnRow(canvas, xL, 276.0, 268.0, "POWER", mnPowerText(kw), lab, ink, alpha, 12.5, 20.0, 2.4)
    canvas.drawText(text: "ZEEHO · 03/07", x: xR, y: 54.0, size: 12.5, weight: DashFontWeight.semibold, color: rgba(15.0, 34.0, 48.0, alpha), align: DashTextAlign.right, kern: 4.2)
    let topTxt = glyph != "" ? glyph : "\(spd)"
    canvas.drawText(text: topTxt, x: xR, y: 122.0, size: 56.0 * u, weight: DashFontWeight.bold, color: withAlpha(hAcc2, alpha), align: DashTextAlign.right, kern: 3.0)
    canvas.fillRect(rect: DashRect(x: 886.0, y: 150.0, width: 96.0, height: 4.0), color: withAlpha(hAcc2, alpha))
    mnRow(canvas, 748.0, xR, 200.0, "VOLT", ctx.battery.voltageText ?? "--", lab, ink, alpha, 12.5, 20.0, 2.4)
    mnRow(canvas, 748.0, xR, 234.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", lab, ink, alpha, 12.5, 20.0, 2.4)
    mnRow(canvas, 748.0, xR, 268.0, "CLOCK", snapshotClockText(s), lab, ink, alpha, 12.5, 20.0, 2.4)
    canvas.setFontDesign(design: DashFontDesign.serifOS)
    canvas.drawText(text: "MONOCOQUE · 10-INCH WHEELS · 53 KM/H", x: xL, y: 444.0, size: 10.0, weight: DashFontWeight.medium, color: dim, align: DashTextAlign.left, kern: 2.2, skew: 0.18)
    canvas.drawText(text: "53 KM/H · 1965 · AE5i", x: xR, y: 444.0, size: 10.0, weight: DashFontWeight.medium, color: dim, align: DashTextAlign.right, kern: 2.2, skew: 0.18)
    

}

// ---------- 音乐态：左条 + 右侧歌词卡（表盘保持居中 90%） ----------
private func mnStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    mnMusicStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearRaw, kw, isRegen, alpha, rgba(232.0, 240.0, 246.0, 0.95), rgba(15.0, 34.0, 48.0, 0.30), rgba(15.0, 34.0, 48.0, alpha), rgba(70.0, 100.0, 120.0, alpha))
}

private func mnMusicRight(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, alpha: Double, t: Double) {
    let x0 = 792.0 - (1.0 - alpha) * 20.0
    let ink = rgba(15.0, 34.0, 48.0, alpha)
    let sub = rgba(70.0, 100.0, 120.0, alpha)
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    canvas.drawSolidCard(rect: DashRect(x: 778.0, y: 24.0, width: 224.0, height: 432.0), fill: rgba(232.0, 240.0, 246.0, 0.95), stroke: rgba(15.0, 34.0, 48.0, 0.30), radius: 12.0)
    canvas.fillRect(rect: DashRect(x: x0, y: 44.0, width: 4.0, height: 12.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: "LYRIC", x: x0 + 10.0, y: 50.0, size: 9.5, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.4)
    // 封面 / 标题
    let asz = 54.0 * u
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: x0 + asz * 0.5, cy: 76.0 + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawSolidCard(rect: DashRect(x: x0, y: 76.0, width: asz, height: asz), fill: withAlpha(mixColor(rgba(232.0, 240.0, 246.0, 0.95), accent2, 0.26), alpha), stroke: withAlpha(sub, 0.5 * alpha), radius: 6.0)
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
    canvas.drawText(text: mnFmtMMSS(s.mediaDurationSec * prog), x: x0, y: 332.0, size: 9.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: mnFmtMMSS(s.mediaDurationSec), x: x0 + 194.0, y: 332.0, size: 9.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.right, monoDigits: true)
    canvas.fillRect(rect: DashRect(x: x0, y: 356.0, width: 196.0, height: 1.0), color: withAlpha(sub, 0.3 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0, y: 398.0, size: 19.0 * u, weight: DashFontWeight.heavy, color: withAlpha(ink, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8)
    canvas.drawText(text: "\(mnGlyph(mode) == "" ? "" : "mnGlyph(mode) · ")\(fmt1(s.displayedTripDistanceKm)) km", x: x0 + 196.0, y: 398.0, size: 10.5 * u, weight: DashFontWeight.semibold, color: withAlpha(sub, 0.92 * alpha), align: DashTextAlign.right)
}

private func mnLyric(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, alpha: Double, t: Double) {
    mnMusicRight(canvas, ctx, s, sx, sy, u, mode, accent, accent2, alpha, t)
}

// 数值钩子（本家族无数值右锚字，保留空实现）
private func mnNumeral(canvas: DashCanvas, s: TelemetrySnapshot, mode: Int, accent: DashColor, accent2: DashColor, musicMix: Double, t: Double, nm: Double) {
    let unused = accent.a + accent2.a
    if unused < -1.0 { return }
}

// ---------- SPORT 过场（1.2s） ----------
private func mnCinema(canvas: DashCanvas, _ el: Double) {
    let alpha = 1.0
    let bg = rgba(15.0, 34.0, 48.0, alpha)
    let cA = rgba(244.0, 246.0, 251.0, alpha)
    let cB = rgba(210.0, 74.0, 42.0, alpha)
    let aIn = smoothstep(dClamp(el / 0.14, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 1.0) / 0.2, 0.0, 1.0))
    let a = aIn * aOut
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: withAlpha(bg, 0.90 * a))
    // 高速扫过弧线（表针扫速感）
    let p1 = smoothstep(dClamp(el / 0.32, 0.0, 1.0)) * aOut
    mnArc(canvas, 512.0, 240.0, 214.0, -135.0, -135.0 + 270.0 * p1, withAlpha(cA, 0.85 * aOut), 4.0, DashLineCap.round)
    mnArc(canvas, 512.0, 240.0, 198.0, -135.0, -135.0 + 270.0 * p1, withAlpha(cB, 0.55 * aOut), 2.0, DashLineCap.round)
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
    canvas.drawText(text: "GEAR 04 · ZEEHO SPORT · 1965", x: 512.0, y: 396.0, size: 13.0, weight: DashFontWeight.semibold, color: withAlpha(cA, 0.92 * p2), align: DashTextAlign.center, kern: 4.0)
    

}

// ---------- 氮气：表盘脉冲环 + 边缘速度划痕 + 指针抖动（零灯柱） ----------
public func drawMiniNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let mode = mnModeFromGear(ctx.s.vehicleGear)
    let accent = mnC1(mode)
    let accent2 = mnC2(mode)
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
        let ph = mnFrac(nt * 0.85 + toDouble(k) * 0.33)
        let rr = 216.0 + 10.0 + toDouble(k) * 26.0 + ph * 34.0
        let ra = nm * (1.0 - ph) * 0.72
        mnArc(canvas, 512.0, 238.0, rr, -135.0, 135.0, withAlpha(k % 2 == 0 ? accent : accent2, ra), k == 0 ? 4.0 : 2.2, DashLineCap.round)
        k = k + 1
    }
    // 上下边缘速度划痕
    var i = 0
    while i < 14 {
        let ph = mnFrac(nt * (1.5 + mnHash(i + 3) * 1.2) + mnHash(i + 17))
        let y = i < 7 ? 14.0 + toDouble(i) * 7.0 : 418.0 + toDouble(i - 7) * 7.0
        let len = 90.0 + 200.0 * mnHash(i + 7)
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

    if nt >= 0.0 && nt < 0.14 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(255.0, 250.0, 240.0, (1.0 - nt / 0.14) * 0.24))
    }
    canvas.restore()
}


