// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// OP v1.0 — Optical-Art Wave-Cluster for ZEEHO AE5i (1024x480) — LIGHT THEME
// ivory field · 20 black wave stripes flowing on the right half · red disc with 200px ivory numeral
// music stage (disc shrinks, 90% numeral) · red-disc wipe cinema · shock-ring shutter nitro

import Foundation

// @ninebot-theme
// id: op
// name: OP
// shortTag: OP
// subtitle: 欧普艺术 · 象牙白 + 黑波纹光栅 + 朱红圆盘 · 圆盘吞没过场 · 冲击环氮气
// author: MUSE
// appearance: light
// brands: all
// screens: all
// tags: opart, light, graphic, gear, music
// entry: drawOpTheme
// nitroEntry: drawOpNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let opRad: Double = 0.017453292519943295
private let opTau: Double = 6.283185307179586
private let opPi: Double = 3.141592653589793

private let opPalette = DashThemePalette(
    isDark: false,
    bgPrimary: rgba(243.0, 239.0, 227.0, 1.0),
    surfaceFill: rgba(247.0, 243.0, 232.0, 1.0),
    surfaceStroke: rgba(12.0, 12.0, 12.0, 0.85),
    trackFill: rgba(12.0, 12.0, 12.0, 0.16),
    textPrimary: rgba(12.0, 12.0, 12.0, 1.0),
    textSecondary: rgba(60.0, 60.0, 54.0, 1.0),
    textMuted: rgba(100.0, 100.0, 92.0, 1.0),
    accentPrimary: rgba(255.0, 59.0, 31.0, 1.0),
    accentSecondary: rgba(12.0, 12.0, 12.0, 1.0),
    accentWarn: rgba(255.0, 150.0, 40.0, 1.0),
    accentDanger: rgba(224.0, 36.0, 60.0, 1.0),
    accentRegen: rgba(40.0, 120.0, 200.0, 1.0)
)

// MARK: - 7 档解析（逐项显式判断：-3=P / -2=H / -1=R / 0=N / 1=ASSIST / 2=ECO / 3=STREET / 4=ZEEHO SPORT）
// 返回内部 mode：-2=PARK, 0=HILL HOLD, 5=NEUTRAL, -1=REVERSE, 1..4=正向档

private func opModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func opMode(_ ctx: DashThemeContext) -> Int {
    return opModeFromGear(ctx.effectiveGear)
}

private func opAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func opName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func opRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func opLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func opLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func opLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func opMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func opMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func opFmtMMSS(_ totalSec: Double) -> String {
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



private func opPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func opPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func opSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func opSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func opDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func opRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func opTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func opQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func opQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func opHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func opSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        opPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                opPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            opPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func opSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        opQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            opQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func opBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func opBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        opQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            opQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            opQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}



// ===========================================================================
// 数值右锚家族共享骨架（7 档主/副色、数据行、音乐态左条与中栏、主入口）
// ===========================================================================

private func opC1(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(110, 125, 145) }    // P / PARK: slate steel
    if (mode == 0 || mode == 5) { return rgba(56, 150, 235) } // H / HOLD: ice azure
    if mode == -1 { return rgba(214, 124, 34) }     // R / REVERSE: copper amber
    if mode == 1 { return rgba(154, 160, 166) }     // ASSIST: titanium grey
    if mode == 2 { return rgba(18, 150, 120) }      // ECO: bauhaus jade teal
    if mode == 3 { return rgba(24, 82, 214) }       // STREET: deep cobalt blue
    if mode == 4 { return rgba(18, 20, 22) }        // SPORT: deep obsidian ink
    return rgba(24, 82, 214)
}

private func opC2(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(92, 102, 120) }
    if (mode == 0 || mode == 5) { return rgba(90, 160, 225) }
    if mode == -1 { return rgba(200, 140, 70) }
    if mode == 1 { return rgba(140, 142, 138) }
    if mode == 2 { return rgba(40, 160, 135) }
    if mode == 3 { return rgba(80, 125, 225) }
    if mode == 4 { return rgba(45, 47, 52) }
    return rgba(80, 125, 225)
}

// 主字：正向档显示速度数字，锁止档显示 P / H / N / R
private func opBig(_ s: TelemetrySnapshot, _ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return dashboardSpeedText(s)
}

private func opBigCaption(_ mode: Int) -> String {
    if mode == -2 { return "PARK · LOCKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    return "KM/H"
}

private func opRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double, _ ls: Double, _ vs: Double, _ kern: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: ls, weight: DashFontWeight.semibold, color: withAlpha(labCol, alpha), align: DashTextAlign.left, kern: kern)
    canvas.drawText(text: value, x: xr, y: y, size: vs, weight: DashFontWeight.bold, color: withAlpha(valCol, alpha), align: DashTextAlign.right)
}

private func opPowerText(_ kw: Double) -> String {
    return "\(fmt1(kw)) kW"
}

private func opRangeText(_ s: TelemetrySnapshot) -> String {
    var out: String = "--"
    if let rk = s.vehicleRangeKm { out = "\(fmt0(rk)) km" }
    return out
}

private func opBattText(_ ctx: DashThemeContext) -> String {
    if !ctx.battery.hasData { return "--" }
    return ctx.battery.percentText
}

// ---------- 音乐态左条（保留 电量% / 续航 / 功率 / 电压 / 行程 / 时钟） ----------
private func opMusicStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, panel: DashColor, stroke: DashColor, ink: DashColor, sub: DashColor) {
    let x0 = 22.0 - (1.0 - alpha) * 22.0
    let y0 = 24.0
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    if panel.a > 0.01 {
        canvas.drawSolidCard(rect: DashRect(x: x0, y: y0, width: 214.0, height: 432.0), fill: withAlpha(panel, panel.a * alpha), stroke: withAlpha(stroke, stroke.a * alpha), radius: 12.0)
    }
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 22.0, width: 4.0, height: 14.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: "NOW PLAYING", x: x0 + 30.0, y: y0 + 29.0, size: 10.0, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.2)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: opName(mode), x: x0 + 18.0, y: y0 + 58.0, size: 22.0, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.left, kern: 0.8)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "GEAR \(fmtInt2(gearRaw)) · LYRIC", x: x0 + 18.0, y: y0 + 84.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 100.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))

    let pct = toDouble(ctx.battery.percent ?? 0.0)
    let low = ctx.battery.hasData && pct <= 15.0
    let pctCol = low ? rgba(255.0, 74.0, 88.0) : ink
    canvas.drawText(text: "BATTERY", x: x0 + 18.0, y: y0 + 120.0, size: 10.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: opBattText(ctx), x: x0 + 18.0, y: y0 + 150.0, size: 30.0, weight: DashFontWeight.heavy, color: withAlpha(pctCol, alpha), align: DashTextAlign.left, kern: 0.4)
    canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: 178.0, height: 4.0), fill: withAlpha(sub, 0.30 * alpha), stroke: noCol, radius: 2.0)
    if pct > 1.0 {
        let fw = dMax(4.0, 178.0 * dClamp(pct / 100.0, 0.0, 1.0))
        canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: fw, height: 4.0), fill: withAlpha(accent, alpha), stroke: noCol, radius: 2.0)
    }

    opRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 208.0, "RANGE", opRangeText(s), sub, ink, alpha, 10.0, 16.0, 1.6)
    opRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 238.0, "POWER", opPowerText(kw), sub, isRegen ? accent : ink, alpha, 10.0, 16.0, 1.6)
    opRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 268.0, "VOLT", ctx.battery.voltageText ?? "--", sub, ink, alpha, 10.0, 16.0, 1.6)
    opRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 298.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", sub, ink, alpha, 10.0, 16.0, 1.6)

    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 326.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0 + 18.0, y: y0 + 402.0, size: 20.0, weight: DashFontWeight.heavy, color: withAlpha(ink, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8)
}

// ---------- 音乐态中栏（封面 / 歌名 / 大字歌词 / 进度；style 0 无板 1 圆角卡 2 直角板） ----------
private func opMusicStage(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, accent: DashColor, accent2: DashColor, alpha: Double, t: Double, wrapU: Int, ink: DashColor, sub: DashColor, panel: DashColor, stroke: DashColor, style: Int) {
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
    canvas.drawText(text: opFmtMMSS(s.mediaDurationSec * prog), x: px0, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.5)
    canvas.drawText(text: opFmtMMSS(s.mediaDurationSec), x: px0 + pwid, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.5)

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
public func drawOpTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "op", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let u = dMin(sx, sy)
    let mode = opMode(ctx)
    let accent = opC1(mode)
    let accent2 = opC2(mode)
    let gearName = opName(mode)
    let gearRaw = opRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(243.0, 239.0, 227.0))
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

    opBg(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearRaw, kw, isRegen, musicMix, t, nm, sFrac)
    opNumeral(canvas, s, mode, accent, accent2, musicMix, t, nm)

    let aR = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aR > 0.01 {
        opLeft(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearName, gearRaw, kw, isRegen, aR, t)
    }
    let aM = smoothstep(dClamp(musicMix / 0.7, 0.0, 1.0))
    if aM > 0.01 {
        opStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearName, gearRaw, kw, isRegen, aM, t)
        opLyric(canvas, ctx, s, sx, sy, u, mode, accent, accent2, aM, t)
    }

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        opCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

// ---------- 轨道 / 圆弧小工具（指针与弧线共用） ----------
private func opRad2(_ deg: Double) -> Double {
    return deg * 0.017453292519943295
}

private func opPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos(opRad2(deg))
}

private func opPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin(opRad2(deg))
}

private func opFrac(_ v: Double) -> Double {
    return v - toDouble(floorInt(v))
}

private func opHash(_ i: Int) -> Double {
    return hashUnit(i, 7)
}

private func opArcLine(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0, endDeg: a1, color: col, lineWidth: w, cap: cap)
}


// ===========================================================================
// OP · 视幻 — 欧普艺术 / 象牙白 + 黑波纹 + 朱红圆盘（浅色主题）
// 右侧朱红圆盘 + 202px 象牙白速度字（音乐态圆盘缩小右移、数字 90%）
// ===========================================================================

private func opStripeX(_ x0: Double, _ y: Double, _ i: Double, _ t: Double, _ amp: Double) -> Double {
    return x0 + amp * dSin(y * 0.030 + i * 0.52 + t * 0.55) + 4.0 * dSin(y * 0.011 + i * 1.3 + t * 0.25)
}

private func opStripes(canvas: DashCanvas, _ t: Double, _ amp: Double, _ alpha: Double, _ xStart: Double) {
    var i = 0
    while i < 20 {
        let x0 = xStart + toDouble(i) * 27.0
        var y = -24.0
        var px = opStripeX(x0, y, toDouble(i), t, amp)
        var py = y
        while y <= 504.0 {
            y = y + 22.0
            let nx = opStripeX(x0, y, toDouble(i), t, amp)
            let ny = y
            canvas.drawLine(x1: px, y1: py, x2: nx, y2: ny, color: rgba(12.0, 12.0, 12.0, alpha), width: 12.5, cap: DashLineCap.round)
            px = nx
            py = ny
        }
        i = i + 1
    }
}

private func opBg(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, musicMix: Double, t: Double, nm: Double, sFrac: Double) {
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(243.0, 239.0, 227.0))
    // 右半屏波纹光栅（21 → 20 条；氮气时振幅加大）
    opStripes(canvas, t * (1.0 + 1.6 * nm), 15.0 + 9.0 * nm, 0.94 - 0.06 * musicMix, 506.0)
    // 底边细线
    canvas.fillRect(rect: DashRect(x: 0.0, y: 452.0, width: 1024.0, height: 1.0), color: rgba(12.0, 12.0, 12.0, 0.20))
    // 左侧干净象牙白留白（遮住伸过来的波纹）
    canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: 0.0, width: 520.0, height: 480.0), x1: 470.0, y1: 0.0, x2: 520.0, y2: 0.0, colors: [rgba(243.0, 239.0, 227.0, 1.0), rgba(243.0, 239.0, 227.0, 0.0)], locations: [0.0, 1.0])
}

private func opNumeral(canvas: DashCanvas, s: TelemetrySnapshot, mode: Int, accent: DashColor, accent2: DashColor, musicMix: Double, t: Double, nm: Double) {
    let cx = dLerp(802.0, 858.0, musicMix)
    let cy = 238.0
    let pulse = 1.0 + 0.012 * dSin(t * 8.0) + 0.03 * nm
    let rr = dLerp(200.0, 154.0, musicMix) * pulse
    let ink = rgba(12.0, 12.0, 12.0, 1.0)
    let ivory = rgba(247.0, 243.0, 232.0, 1.0)
    // 圆盘投影（两层叠出柔和）
    canvas.fillCircle(cx: cx + 9.0, cy: cy + 11.0, radius: rr, color: rgba(12.0, 12.0, 12.0, 0.07))
    canvas.fillCircle(cx: cx + 4.0, cy: cy + 6.0, radius: rr, color: rgba(12.0, 12.0, 12.0, 0.12))
    // 朱红圆盘
    canvas.fillCircle(cx: cx, cy: cy, radius: rr, color: accent)
    canvas.drawArc(cx: cx, cy: cy, radius: rr, startDeg: 0.0, endDeg: 360.0, color: ink, lineWidth: 5.0, cap: DashLineCap.butt)

    let big = opBig(s, mode)
    let size = 200.0 * dLerp(1.0, 0.9, musicMix)
    let dx = nm * 2.6 * dSin(t * 41.0)
    canvas.drawText(text: big, x: cx + dx, y: cy - 4.0, size: size, weight: DashFontWeight.heavy, color: ivory, align: DashTextAlign.center, kern: -4.0, glowColor: rgba(12.0, 12.0, 12.0, 0.22))
    let capY = cy + dLerp(104.0, 84.0, musicMix)
    if mode >= 1 && mode <= 4 {
        canvas.drawText(text: "KM/H", x: cx, y: capY, size: (capY < 300.0 ? 12.5 : 14.0), weight: DashFontWeight.bold, color: ivory, align: DashTextAlign.center, kern: capY < 300.0 ? 7.5 : 9.0)
    } else {
        canvas.drawText(text: opBigCaption(mode), x: cx, y: capY, size: 12.0, weight: DashFontWeight.bold, color: ivory, align: DashTextAlign.center, kern: 2.6)
    }
}

private func opLeft(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    let ink = rgba(12.0, 12.0, 12.0, alpha)
    let lab = rgba(60.0, 60.0, 54.0, alpha)
        let xL = 46.0 - (1.0 - alpha) * 14.0

    let code = gearRaw > 0 ? fmtInt2(gearRaw) : opLetter(mode)
    canvas.drawText(text: "OP · GEAR \(code)", x: xL, y: 52.0, size: 12.0, weight: DashFontWeight.bold, color: ink, align: DashTextAlign.left, kern: 4.2)

    let gs = gearName == "ZEEHO SPORT" ? 44.0 : 64.0
    canvas.drawText(text: gearName, x: xL - 4.0, y: 122.0, size: gs * u, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left, kern: 5.0)
    canvas.fillRect(rect: DashRect(x: xL, y: 164.0, width: 126.0, height: 8.0), color: withAlpha(accent, alpha))

    var i = 0
    while i < 5 {
        let y = 198.0 + toDouble(i) * 31.0
        // 点线
        var d = 0
        while d < 7 {
            canvas.fillRect(rect: DashRect(x: 178.0 + toDouble(d) * 20.0, y: y - 1.0, width: 3.0, height: 2.0), color: rgba(12.0, 12.0, 12.0, 0.40 * alpha))
            d = d + 1
        }
        if i == 0 {
            opLineRow(canvas, xL, 442.0, y, "BATTERY", opBattText(ctx), lab, ink, alpha)
        }
        if i == 1 {
            opLineRow(canvas, xL, 442.0, y, "RANGE", opRangeText(s), lab, ink, alpha)
        }
        if i == 2 {
            opLineRow(canvas, xL, 442.0, y, "POWER", opPowerText(kw), lab, ink, alpha)
        }
        if i == 3 {
            opLineRow(canvas, xL, 442.0, y, "VOLT", ctx.battery.voltageText ?? "--", lab, ink, alpha)
        }
        if i == 4 {
            opLineRow(canvas, xL, 442.0, y, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", lab, ink, alpha)
        }
        i = i + 1
    }
    canvas.drawText(text: "OPTICAL ART · \(dashboardSpeedText(s)) KM/H", x: xL, y: 444.0, size: 10.5, weight: DashFontWeight.bold, color: rgba(85.0, 85.0, 78.0, alpha), align: DashTextAlign.left, kern: 3.2)
}

private func opLineRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: 12.5, weight: DashFontWeight.bold, color: labCol, align: DashTextAlign.left, kern: 2.2)
    canvas.drawText(text: value, x: xr, y: y, size: 20.0, weight: DashFontWeight.heavy, color: valCol, align: DashTextAlign.right)
}

private func opStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    opMusicStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearRaw, kw, isRegen, alpha, rgba(247.0, 243.0, 232.0, 0.97), rgba(12.0, 12.0, 12.0, 0.90), rgba(12.0, 12.0, 12.0, 1.0), rgba(85.0, 85.0, 78.0, 1.0))
}

private func opLyric(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, alpha: Double, t: Double) {
    opMusicStage(canvas, ctx, s, sx, sy, u, accent, accent2, alpha, t, 18, rgba(12.0, 12.0, 12.0, 1.0), rgba(85.0, 85.0, 78.0, 1.0), rgba(247.0, 243.0, 232.0, 0.97), rgba(12.0, 12.0, 12.0, 0.92), 1)
}

// ---------- SPORT 过场（1.2s）：波纹加速 → 中央圆盘放大 + ZEEHO SPORT → 圆盘吞没画面 ----------
private func opCinema(canvas: DashCanvas, _ el: Double) {
    let ivory = rgba(243.0, 239.0, 227.0)
    let cobalt = rgba(24.0, 82.0, 214.0)
    let ink = rgba(12.0, 12.0, 12.0)
    let a = smoothstep(dClamp(el / 0.1, 0.0, 1.0))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(243.0, 239.0, 227.0, a))
    // 加速波纹
    opStripes(canvas, el * 3.2, 26.0 + 10.0 * dSin(el * 9.0), 0.92 * a, 506.0)
    // 中央圆盘放大
    let p1 = smoothstep(dClamp(el / 0.3, 0.0, 1.0))
    let pOut = smoothstep(dClamp((el - 1.0) / 0.2, 0.0, 1.0))
    let rr = 236.0 * p1 + 900.0 * pOut * pOut
    canvas.fillCircle(cx: 512.0 + 8.0, cy: 240.0 + 10.0, radius: rr, color: rgba(12.0, 12.0, 12.0, 0.12))
    canvas.fillCircle(cx: 512.0, cy: 240.0, radius: rr, color: cobalt)
    canvas.drawArc(cx: 512.0, cy: 240.0, radius: rr, startDeg: 0.0, endDeg: 360.0, color: ink, lineWidth: 6.0, cap: DashLineCap.butt)
    // 文字
    let p2 = smoothstep(dClamp((el - 0.14) / 0.2, 0.0, 1.0)) * (1.0 - smoothstep(dClamp((el - 0.98) / 0.12, 0.0, 1.0)))
    let slide = (1.0 - p2) * 26.0
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "ZEEHO", x: 512.0, y: 204.0 - slide, size: 84.0, weight: DashFontWeight.heavy, color: rgba(247.0, 243.0, 232.0, p2), align: DashTextAlign.center, kern: 14.0)
    canvas.drawText(text: "SPORT", x: 512.0, y: 296.0 + slide, size: 116.0, weight: DashFontWeight.heavy, color: rgba(12.0, 12.0, 12.0, p2), align: DashTextAlign.center, kern: 10.0)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let p3 = smoothstep(dClamp((el - 0.24) / 0.2, 0.0, 1.0)) * (1.0 - smoothstep(dClamp((el - 0.98) / 0.12, 0.0, 1.0)))
    canvas.drawText(text: "GEAR 04 · ZEEHO SPORT · OPTICAL FLOW", x: 512.0, y: 400.0, size: 13.0, weight: DashFontWeight.bold, color: rgba(247.0, 243.0, 232.0, 0.95 * p3), align: DashTextAlign.center, kern: 3.8)
}

// ---------- 氮气：同心冲击环 + 径向闸片 + 上下快门（零灯柱） ----------
public func drawOpNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let mode = opModeFromGear(ctx.s.vehicleGear)
    let acc = opC1(mode)
    let nt = ctx.fx.effectTime
    let ink = rgba(12.0, 12.0, 12.0)
    let ivory = rgba(247.0, 243.0, 232.0)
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

    let cx = 802.0
    let cy = 238.0
    let pulse = 0.7 + 0.3 * dSin(nt * 15.0)

    // 同心冲击环（黑 / 红交替）
    var r = 0
    while r < 4 {
        let ph = trFracLocal(nt * 0.9 + toDouble(r) * 0.25)
        let rr = 190.0 + ph * 320.0
        let ra = nm * (1.0 - ph) * 0.75
        if ra > 0.02 {
            let col = r % 2 == 0 ? ink : acc
            canvas.drawArc(cx: cx, cy: cy, radius: rr, startDeg: 0.0, endDeg: 360.0, color: withAlpha(col, ra), lineWidth: 5.0 - toDouble(r) * 0.6, cap: DashLineCap.butt)
        }
        r = r + 1
    }
    // 圆盘外 20 根径向闸片
    var i = 0
    while i < 20 {
        let a0 = toDouble(i) * 18.0 + nt * 70.0
        let on = 0.5 + 0.5 * dSin(nt * 11.0 + toDouble(i) * 0.9)
        let r0 = 220.0 + 16.0 * pulse
        let r1 = r0 + 26.0 + 22.0 * on
        canvas.drawLine(x1: cx + r0 * dCos(a0 * 0.0174532925), y1: cy + r0 * dSin(a0 * 0.0174532925), x2: cx + r1 * dCos(a0 * 0.0174532925), y2: cy + r1 * dSin(a0 * 0.0174532925), color: withAlpha(i % 2 == 0 ? ink : acc, 0.85 * nm), width: 5.0, cap: DashLineCap.round)
        i = i + 1
    }
    // 上下快门（黑条 + 红边）
    let bh = 12.0 + 12.0 * nm + 4.0 * dSin(nt * 12.0)
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: bh), color: withAlpha(ink, 0.95 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: bh, width: 1024.0, height: 4.0), color: withAlpha(acc, 0.95 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 480.0 - bh, width: 1024.0, height: bh), color: withAlpha(ink, 0.95 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 476.0 - bh, width: 1024.0, height: 4.0), color: withAlpha(acc, 0.95 * nm))
    // 左右黑色速度条
    var k = 0
    while k < 6 {
        let ph = trFracLocal(nt * (1.4 + toDouble(k) * 0.23) + toDouble(k) * 0.17)
        let y = 70.0 + toDouble(k) * 62.0
        let len = 90.0 + 140.0 * asHashLocal(k + 3, 5)
        let x = 420.0 + ph * 420.0
        let a = nm * 0.55 * dSin(pi * ph)
        if a > 0.02 {
            canvas.drawLine(x1: x, y1: y, x2: x + len, y2: y, color: withAlpha(k % 2 == 0 ? ink : acc, a), width: 3.0, cap: DashLineCap.round)
        }
        k = k + 1
    }
    if nt >= 0.0 && nt < 0.14 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(255.0, 255.0, 255.0, (1.0 - nt / 0.14) * 0.42))
    }
    canvas.restore()
}

private func trFracLocal(_ v: Double) -> Double {
    return v - toDouble(floorInt(v))
}

private func asHashLocal(_ i: Int, _ salt: Int) -> Double {
    return hashUnit(i, salt)
}
