// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// TOPO v1.0 — Night-Topo GPS Cluster for ZEEHO AE5i (1024x480)
// dark pine terrain · wobbly contour rings with orange index lines + GPS route with moving dot
// 250px sand numeral with pine outline · music stage (90% numeral stays right) · contour pulse cinema · ridge-profile nitro

import Foundation

// @ninebot-theme
// id: topo
// name: TOPO
// shortTag: TOPO
// subtitle: 夜间等高线地形图 · 松绿 + 沙色等高线 + 橙色 GPS 路线 · 高程标记
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: outdoor, topo, map, gear, music
// entry: drawTopoTheme
// nitroEntry: drawTopoNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let tpRad: Double = 0.017453292519943295
private let tpTau: Double = 6.283185307179586
private let tpPi: Double = 3.141592653589793

private let tpPalette = DashThemePalette(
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

private func tpModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func tpMode(_ ctx: DashThemeContext) -> Int {
    return tpModeFromGear(ctx.effectiveGear)
}

private func tpAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func tpName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func tpRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func tpLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func tpLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func tpLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func tpMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func tpMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func tpFmtMMSS(_ totalSec: Double) -> String {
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



private func tpPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func tpPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func tpSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func tpSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func tpDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func tpRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func tpTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func tpQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func tpQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func tpHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func tpSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        tpPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                tpPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            tpPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func tpSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        tpQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            tpQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func tpBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func tpBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        tpQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            tpQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            tpQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}



// ===========================================================================
// 数值右锚家族共享骨架（7 档主/副色、数据行、音乐态左条与中栏、主入口）
// ===========================================================================

private func tpC1(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(148, 168, 192) }
    if (mode == 0 || mode == 5) { return rgba(56, 178, 255) }
    if mode == -1 { return rgba(255, 122, 28) }
    if mode == 1 { return rgba(154, 166, 182) }
    if mode == 2 { return rgba(34, 232, 188) }
    if mode == 3 { return rgba(255, 154, 77) }
    if mode == 4 { return rgba(255, 32, 62) }
    return rgba(255, 154, 77)
}

private func tpC2(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(120, 130, 145) }
    if (mode == 0 || mode == 5) { return rgba(150, 215, 255) }
    if mode == -1 { return rgba(255, 175, 95) }
    if mode == 1 { return rgba(185, 192, 202) }
    if mode == 2 { return rgba(125, 240, 205) }
    if mode == 3 { return rgba(255, 195, 130) }
    if mode == 4 { return rgba(255, 120, 135) }
    return rgba(255, 195, 130)
}

// 主字：正向档显示速度数字，锁止档显示 P / H / N / R
private func tpBig(_ s: TelemetrySnapshot, _ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return dashboardSpeedText(s)
}

private func tpBigCaption(_ mode: Int) -> String {
    if mode == -2 { return "PARK · LOCKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    return "KM/H"
}

private func tpRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double, _ ls: Double, _ vs: Double, _ kern: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: ls, weight: DashFontWeight.semibold, color: withAlpha(labCol, alpha), align: DashTextAlign.left, kern: kern)
    canvas.drawText(text: value, x: xr, y: y, size: vs, weight: DashFontWeight.bold, color: withAlpha(valCol, alpha), align: DashTextAlign.right)
}

private func tpPowerText(_ kw: Double) -> String {
    return "\(fmt1(kw)) kW"
}

private func tpRangeText(_ s: TelemetrySnapshot) -> String {
    var out: String = "--"
    if let rk = s.vehicleRangeKm { out = "\(fmt0(rk)) km" }
    return out
}

private func tpBattText(_ ctx: DashThemeContext) -> String {
    if !ctx.battery.hasData { return "--" }
    return ctx.battery.percentText
}

// ---------- 音乐态左条（保留 电量% / 续航 / 功率 / 电压 / 行程 / 时钟） ----------
private func tpMusicStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, panel: DashColor, stroke: DashColor, ink: DashColor, sub: DashColor) {
    let x0 = 22.0 - (1.0 - alpha) * 22.0
    let y0 = 24.0
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)
    if panel.a > 0.01 {
        canvas.drawSolidCard(rect: DashRect(x: x0, y: y0, width: 214.0, height: 432.0), fill: withAlpha(panel, panel.a * alpha), stroke: withAlpha(stroke, stroke.a * alpha), radius: 12.0)
    }
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 22.0, width: 4.0, height: 14.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: "NOW PLAYING", x: x0 + 30.0, y: y0 + 29.0, size: 10.0, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.2)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: tpName(mode), x: x0 + 18.0, y: y0 + 58.0, size: 22.0, weight: DashFontWeight.bold, color: withAlpha(ink, alpha), align: DashTextAlign.left, kern: 0.8)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "GEAR \(fmtInt2(gearRaw)) · LYRIC", x: x0 + 18.0, y: y0 + 84.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 100.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))

    let pct = toDouble(ctx.battery.percent ?? 0.0)
    let low = ctx.battery.hasData && pct <= 15.0
    let pctCol = low ? rgba(255.0, 74.0, 88.0) : ink
    canvas.drawText(text: "BATTERY", x: x0 + 18.0, y: y0 + 120.0, size: 10.0, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: tpBattText(ctx), x: x0 + 18.0, y: y0 + 150.0, size: 30.0, weight: DashFontWeight.heavy, color: withAlpha(pctCol, alpha), align: DashTextAlign.left, kern: 0.4)
    canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: 178.0, height: 4.0), fill: withAlpha(sub, 0.30 * alpha), stroke: noCol, radius: 2.0)
    if pct > 1.0 {
        let fw = dMax(4.0, 178.0 * dClamp(pct / 100.0, 0.0, 1.0))
        canvas.drawPill(rect: DashRect(x: x0 + 18.0, y: y0 + 174.0, width: fw, height: 4.0), fill: withAlpha(accent, alpha), stroke: noCol, radius: 2.0)
    }

    tpRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 208.0, "RANGE", tpRangeText(s), sub, ink, alpha, 10.0, 16.0, 1.6)
    tpRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 238.0, "POWER", tpPowerText(kw), sub, isRegen ? accent : ink, alpha, 10.0, 16.0, 1.6)
    tpRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 268.0, "VOLT", ctx.battery.voltageText ?? "--", sub, ink, alpha, 10.0, 16.0, 1.6)
    tpRow(canvas, x0 + 18.0, x0 + 196.0, y0 + 298.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", sub, ink, alpha, 10.0, 16.0, 1.6)

    canvas.fillRect(rect: DashRect(x: x0 + 18.0, y: y0 + 326.0, width: 178.0, height: 1.0), color: withAlpha(sub, 0.32 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0 + 18.0, y: y0 + 402.0, size: 20.0, weight: DashFontWeight.heavy, color: withAlpha(ink, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8)
}

// ---------- 音乐态中栏（封面 / 歌名 / 大字歌词 / 进度；style 0 无板 1 圆角卡 2 直角板） ----------
private func tpMusicStage(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, accent: DashColor, accent2: DashColor, alpha: Double, t: Double, wrapU: Int, ink: DashColor, sub: DashColor, panel: DashColor, stroke: DashColor, style: Int) {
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
    canvas.drawText(text: tpFmtMMSS(s.mediaDurationSec * prog), x: px0, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.5)
    canvas.drawText(text: tpFmtMMSS(s.mediaDurationSec), x: px0 + pwid, y: 170.0, size: 9.5, weight: DashFontWeight.semibold, color: withAlpha(sub, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.5)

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
public func drawTopoTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "topo", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let u = dMin(sx, sy)
    let mode = tpMode(ctx)
    let accent = tpC1(mode)
    let accent2 = tpC2(mode)
    let gearName = tpName(mode)
    let gearRaw = tpRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(10.0, 21.0, 18.0))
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

    tpBg(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearRaw, kw, isRegen, musicMix, t, nm, sFrac)
    tpNumeral(canvas, s, mode, accent, accent2, musicMix, t, nm)

    let aR = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aR > 0.01 {
        tpLeft(canvas, ctx, s, sx, sy, u, mode, accent, accent2, gearName, gearRaw, kw, isRegen, aR, t)
    }
    let aM = smoothstep(dClamp(musicMix / 0.7, 0.0, 1.0))
    if aM > 0.01 {
        tpStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearName, gearRaw, kw, isRegen, aM, t)
        tpLyric(canvas, ctx, s, sx, sy, u, mode, accent, accent2, aM, t)
    }

    if mode == 4 && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        tpCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

// ---------- 轨道 / 圆弧小工具（指针与弧线共用） ----------
private func tpRad2(_ deg: Double) -> Double {
    return deg * 0.017453292519943295
}

private func tpPtX(_ cx: Double, _ r: Double, _ deg: Double) -> Double {
    return cx + r * dCos(tpRad2(deg))
}

private func tpPtY(_ cy: Double, _ r: Double, _ deg: Double) -> Double {
    return cy + r * dSin(tpRad2(deg))
}

private func tpFrac(_ v: Double) -> Double {
    return v - toDouble(floorInt(v))
}

private func tpHash(_ i: Int) -> Double {
    return hashUnit(i, 7)
}

private func tpArcLine(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ a0: Double, _ a1: Double, _ col: DashColor, _ w: Double, _ cap: DashLineCap) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: a0, endDeg: a1, color: col, lineWidth: w, cap: cap)
}


// ===========================================================================
// TOPO · 等高线 — 户外地图 / 深松绿 + 沙色等高线 + 橙色 GPS 路线
// 右侧 250px 沙白速度字压在等高线山体上；橙色路线随时间有徒步光点推进
// ===========================================================================

// 不规则等高线闭环（3 次 + 5 次谐波扰动）
private func tpLoop(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ R: Double, _ wob: Double, _ ph: Double, _ col: DashColor, _ w: Double) {
    let path = DashPath()
    var i = 0
    while i <= 72 {
        let th = toDouble(i) / 72.0 * 6.283185307
        let rr = R * (1.0 + wob * (0.6 * dSin(3.0 * th + ph) + 0.4 * dSin(5.0 * th + ph * 1.7)))
        let px = cx + rr * dCos(th)
        let py = cy + rr * dSin(th)
        if i == 0 {
            path.moveTo(px, py)
        } else {
            path.lineTo(px, py)
        }
        i = i + 1
    }
    path.close()
    canvas.strokePath(path: path, color: col, lineWidth: w, cap: DashLineCap.round, join: DashLineJoin.round)
}

// 橙色 GPS 路线：y(x) 参数曲线
private func tpRouteY(_ x: Double) -> Double {
    let u = dClamp((x - 84.0) / 706.0, 0.0, 1.0)
    return 380.0 - 20.0 * u - 152.0 * u * u + 14.0 * dSin(x * 0.035 + 0.5)
}

private func tpRoute(canvas: DashCanvas, _ x0: Double, _ x1: Double, _ col: DashColor, _ w: Double) {
    if x1 <= x0 + 2.0 { return }
    var x = x0
    var px = x
    var py = tpRouteY(x)
    while x <= x1 {
        let nx = x + 16.0
        let cx = nx > x1 ? x1 : nx
        let ny = tpRouteY(cx)
        canvas.drawLine(x1: px, y1: py, x2: cx, y2: ny, color: col, width: w, cap: DashLineCap.round)
        px = cx
        py = ny
        x = nx
    }
}

private func tpDigit(_ ch: String) -> Int {
    if ch == "1" { return 1 }
    if ch == "2" { return 2 }
    if ch == "3" { return 3 }
    if ch == "4" { return 4 }
    if ch == "5" { return 5 }
    if ch == "6" { return 6 }
    if ch == "7" { return 7 }
    if ch == "8" { return 8 }
    if ch == "9" { return 9 }
    return 0
}

private func tpSkyMode(_ clockStr: String, _ shift: Double) -> Int {
    if strLen(clockStr) < 5 { return 3 }
    let h = tpDigit(strCharAt(clockStr, 0)) * 10 + tpDigit(strCharAt(clockStr, 1))
    let m = tpDigit(strCharAt(clockStr, 3)) * 10 + tpDigit(strCharAt(clockStr, 4))
    let hr = dClamp(toDouble(h) + toDouble(m) / 60.0, 0.0, 23.99)
    let dawnStart = 5.6 - shift * 0.75
    let dawnEnd = dawnStart + 3.1
    let sunsetStart = 16.2 + shift * 0.85
    let sunsetEnd = sunsetStart + 3.1
    if hr >= dawnStart && hr < dawnEnd { return 0 }
    if hr >= dawnEnd && hr < sunsetStart { return 1 }
    if hr >= sunsetStart && hr <= sunsetEnd { return 2 }
    return 3
}

private func tpBg(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearRaw: Int, kw: Double, isRegen: Bool, musicMix: Double, t: Double, nm: Double, sFrac: Double) {
    let skyMode = tpSkyMode(snapshotClockText(s), ctx.fx.seasonSunShiftHours)
    let baseDark = skyMode == 0 ? rgba(12.0, 24.0, 24.0) : (skyMode == 1 ? rgba(14.0, 32.0, 26.0) : (skyMode == 2 ? rgba(24.0, 14.0, 16.0) : rgba(8.0, 18.0, 15.0)))
    let midTone = skyMode == 0 ? rgba(26.0, 62.0, 58.0) : (skyMode == 1 ? rgba(32.0, 74.0, 54.0) : (skyMode == 2 ? rgba(68.0, 30.0, 28.0) : rgba(21.0, 58.0, 46.0)))
    let haloTone = skyMode == 0 ? rgba(96.0, 178.0, 166.0, 0.42) : (skyMode == 1 ? rgba(212.0, 188.0, 118.0, 0.34) : (skyMode == 2 ? rgba(244.0, 108.0, 76.0, 0.42) : rgba(42.0, 102.0, 80.0, 0.52)))
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: baseDark)
    canvas.drawRadialGradient(cx: 799.0, cy: 240.0, radius: 640.0, colors: [midTone, mixColor(midTone, baseDark, 0.55), baseDark], locations: [0.0, 0.5, 1.0])
    // 24h 山体光照晕
    canvas.drawRadialGradient(cx: 812.0, cy: 244.0, radius: 356.0, colors: [haloTone, withAlpha(midTone, 0.30), withAlpha(baseDark, 0.0)], locations: [0.0, 0.65, 1.0])
    // 顶部低调联名标识（开歌词时仍保持可读）
    canvas.drawText(text: "Wayne feat. Gemini Neon", x: 988.0, y: 26.0, size: 12.5, weight: DashFontWeight.bold, color: rgba(230.0, 215.0, 174.0, 0.72), align: DashTextAlign.right, kern: 1.2)
    // 主山体等高线
    let sand = rgba(230.0, 215.0, 174.0)
    let orange = rgba(255.0, 154.0, 77.0)
    let breath = 1.0 + 0.012 * dSin(t * 1.3)
    var k = 10
    while k >= 1 {
        let R = (26.0 + toDouble(k) * 29.0) * breath
        if k % 5 == 0 {
            tpLoop(canvas, 812.0, 244.0, R, 0.16, 1.1 + toDouble(k) * 0.35, withAlpha(accent, 0.85), 2.2)
        } else {
            tpLoop(canvas, 812.0, 244.0, R, 0.16, 1.1 + toDouble(k) * 0.35, withAlpha(sand, 0.32), 1.2)
        }
        k = k - 1
    }
    // 左下小山
    var a = 5
    while a >= 1 {
        tpLoop(canvas, 296.0, 438.0, 18.0 + toDouble(a) * 26.0, 0.2, 0.4 + toDouble(a) * 0.4, withAlpha(sand, 0.20 - toDouble(a) * 0.02), 1.1)
        a = a - 1
    }
    // 左上远山
    var b = 3
    while b >= 1 {
        tpLoop(canvas, 76.0, 58.0, 16.0 + toDouble(b) * 24.0, 0.22, 2.0 + toDouble(b) * 0.3, withAlpha(sand, 0.16), 1.1)
        b = b - 1
    }
    // GPS 路线
    let dim = 1.0 - 0.35 * musicMix
    tpRoute(canvas, 84.0, 790.0, withAlpha(accent, 0.96 * dim), 3.6)
    // 起点圈
    canvas.fillCircle(cx: 84.0, cy: tpRouteY(84.0), radius: 5.5, color: rgba(12.0, 31.0, 25.0, dim))
    canvas.drawArc(cx: 84.0, cy: tpRouteY(84.0), radius: 5.5, startDeg: 0.0, endDeg: 360.0, color: withAlpha(mixColor(orange, accent, 0.5), 0.96 * dim), lineWidth: 3.0, cap: DashLineCap.butt)
    // 推进中的徒步光点
    let ph = tpFrac(t * 0.05)
    let xm = 84.0 + ph * 706.0
    let ym = tpRouteY(xm)
    canvas.drawRadialGradient(cx: xm, cy: ym, radius: 16.0, colors: [withAlpha(rgba(255.0, 214.0, 150.0), 0.55 * dim), withAlpha(orange, 0.0)], locations: [0.0, 1.0])
    canvas.fillCircle(cx: xm, cy: ym, radius: 3.6, color: rgba(255.0, 236.0, 200.0, 0.95 * dim))
    // 高程标记
    canvas.fillCircle(cx: 699.0, cy: 141.0, radius: 2.0, color: withAlpha(orange, dim))
    tpTriMark(canvas, 703.0, 139.0, withAlpha(orange, dim))
    canvas.drawText(text: "2400", x: 716.0, y: 141.0, size: 10.5, weight: DashFontWeight.semibold, color: rgba(230.0, 215.0, 174.0, dim), align: DashTextAlign.left, kern: 1.2)
    tpTriMark(canvas, 522.0, 191.0, withAlpha(sand, 0.8 * dim))
    canvas.drawText(text: "1800", x: 533.0, y: 193.0, size: 10.0, weight: DashFontWeight.semibold, color: rgba(201.0, 185.0, 142.0, 0.85 * dim), align: DashTextAlign.left, kern: 1.0)
    tpTriMark(canvas, 918.0, 381.0, withAlpha(sand, 0.7 * dim))
    canvas.drawText(text: "1200", x: 929.0, y: 383.0, size: 10.0, weight: DashFontWeight.semibold, color: rgba(201.0, 185.0, 142.0, 0.8 * dim), align: DashTextAlign.left, kern: 1.0)
}

private func tpTriMark(canvas: DashCanvas, _ x: Double, _ y: Double, _ col: DashColor) {
    tpTri(canvas, x, y - 12.0, x + 7.0, y, x - 7.0, y, col)
}

private func tpNumeral(canvas: DashCanvas, s: TelemetrySnapshot, mode: Int, accent: DashColor, accent2: DashColor, musicMix: Double, t: Double, nm: Double) {
    let big = tpBig(s, mode)
    let size = 250.0 * dLerp(1.0, 0.9, musicMix)
    let xR = 980.0
    let yC = 204.0
    let dx = nm * 3.0 * dSin(t * 35.0)
    let dy = nm * 2.0 * dSin(t * 27.0)
    let sand = rgba(246.0, 236.0, 211.0)
    let pine = rgba(11.0, 23.0, 19.0)
    // 深绿投影
    canvas.drawText(text: big, x: xR + 5.0 + dx, y: yC + 5.0 + dy, size: size, weight: DashFontWeight.heavy, color: rgba(8.0, 19.0, 15.0, 0.68), align: DashTextAlign.right, kern: -3.0)
    // 沙白 + 深绿描边（负值＝先描边后填充）
    canvas.drawText(text: big, x: xR + dx, y: yC + dy, size: size, weight: DashFontWeight.heavy, color: accent, align: DashTextAlign.right, kern: -3.0, strokeColor: pine, strokeWidthPercent: -2.6, glowColor: withAlpha(accent, 0.35 + 0.24 * nm))
    if mode >= 1 && mode <= 4 {
        canvas.drawText(text: "KM/H", x: 974.0, y: 342.0, size: 18.0, weight: DashFontWeight.bold, color: withAlpha(accent, 1.0), align: DashTextAlign.right, kern: 10.0)
    } else {
        canvas.drawText(text: tpBigCaption(mode), x: 974.0, y: 342.0, size: 16.0, weight: DashFontWeight.bold, color: withAlpha(accent, 1.0), align: DashTextAlign.right, kern: 3.2)
    }
}

private func tpLeft(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    let sand = rgba(244.0, 234.0, 210.0, alpha)
    let lab = rgba(169.0, 184.0, 166.0, alpha)
    let sandDim = rgba(201.0, 185.0, 142.0, alpha)
    let xL = 46.0 - (1.0 - alpha) * 14.0

    canvas.drawText(text: "TOPO · AE5i-03", x: xL, y: 52.0, size: 12.0, weight: DashFontWeight.semibold, color: sandDim, align: DashTextAlign.left, kern: 4.4)

    let gs = gearName == "ZEEHO SPORT" ? 42.0 : 60.0
    canvas.drawText(text: gearName, x: xL - 4.0, y: 118.0, size: gs * u, weight: DashFontWeight.heavy, color: sand, align: DashTextAlign.left, kern: 5.6)
    canvas.fillRect(rect: DashRect(x: xL, y: 158.0, width: 122.0, height: 6.0), color: withAlpha(accent, alpha))

    var i = 0
    while i < 5 {
        let y = 200.0 + toDouble(i) * 29.0
        canvas.fillRect(rect: DashRect(x: 178.0, y: y, width: 152.0, height: 1.0), color: rgba(244.0, 234.0, 210.0, 0.22 * alpha))
        if i == 0 {
            tpLineRow(canvas, xL, 444.0, y, "BATTERY", tpBattText(ctx), lab, sand, alpha)
        }
        if i == 1 {
            tpLineRow(canvas, xL, 444.0, y, "RANGE", tpRangeText(s), lab, sand, alpha)
        }
        if i == 2 {
            tpLineRow(canvas, xL, 444.0, y, "POWER", tpPowerText(kw), lab, isRegen ? accent : sand, alpha)
        }
        if i == 3 {
            tpLineRow(canvas, xL, 444.0, y, "VOLT", ctx.battery.voltageText ?? "--", lab, sand, alpha)
        }
        if i == 4 {
            tpLineRow(canvas, xL, 444.0, y, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", lab, sand, alpha)
        }
        i = i + 1
    }
    canvas.drawText(text: "CONTOUR 20M · SCALE 1:25 000 · N 31°14'", x: xL, y: 446.0, size: 10.0, weight: DashFontWeight.semibold, color: rgba(159.0, 176.0, 160.0, alpha), align: DashTextAlign.left, kern: 3.0)
}

private func tpLineRow(canvas: DashCanvas, _ xl: Double, _ xr: Double, _ y: Double, _ label: String, _ value: String, _ labCol: DashColor, _ valCol: DashColor, _ alpha: Double) {
    canvas.drawText(text: label, x: xl, y: y, size: 12.5, weight: DashFontWeight.semibold, color: labCol, align: DashTextAlign.left, kern: 2.4)
    canvas.drawText(text: value, x: xr, y: y, size: 20.0, weight: DashFontWeight.bold, color: valCol, align: DashTextAlign.right)
}

private func tpStrip(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, gearName: String, gearRaw: Int, kw: Double, isRegen: Bool, alpha: Double, t: Double) {
    tpMusicStrip(canvas, ctx, s, sx, sy, u, mode, accent, gearRaw, kw, isRegen, alpha, rgba(10.0, 24.0, 20.0, 0.93), rgba(230.0, 215.0, 174.0, 0.26), rgba(244.0, 234.0, 210.0, 1.0), rgba(169.0, 184.0, 166.0, 1.0))
}

private func tpLyric(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, sx: Double, sy: Double, u: Double, mode: Int, accent: DashColor, accent2: DashColor, alpha: Double, t: Double) {
    tpMusicStage(canvas, ctx, s, sx, sy, u, accent, accent2, alpha, t, 18, rgba(244.0, 234.0, 210.0, 1.0), rgba(169.0, 184.0, 166.0, 1.0), rgba(10.0, 24.0, 20.0, 0.95), rgba(230.0, 215.0, 174.0, 0.28), 1)
}

// ---------- SPORT 过场（1.2s）：扩散等高环 → 路线推进 → ZEEHO SPORT ----------
private func tpCinema(canvas: DashCanvas, _ el: Double) {
    let bg = rgba(7.0, 17.0, 14.0)
    let sand = rgba(246.0, 236.0, 211.0)
    let orange = rgba(255.0, 154.0, 77.0)
    let aIn = smoothstep(dClamp(el / 0.12, 0.0, 1.0))
    let aOut = 1.0 - smoothstep(dClamp((el - 1.0) / 0.2, 0.0, 1.0))
    let a = aIn * aOut
    canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: withAlpha(bg, 0.88 * a))

    // 扩散等高环
    let p1 = smoothstep(dClamp(el / 0.5, 0.0, 1.0))
    var k = 0
    while k < 6 {
        let R = 60.0 + toDouble(k) * 62.0 + p1 * 240.0
        let ra = (1.0 - p1) * (1.0 - toDouble(k) * 0.12) * aOut
        if ra > 0.02 {
            let col = k % 3 == 0 ? orange : sand
            tpLoop(canvas, 512.0, 240.0, R, 0.14, 0.8 + toDouble(k) * 0.4, withAlpha(col, ra * 0.62), k % 3 == 0 ? 2.2 : 1.2)
        }
        k = k + 1
    }
    // 路线从左推进到右
    let p2 = smoothstep(dClamp((el - 0.1) / 0.55, 0.0, 1.0))
    let rx = 150.0 + 724.0 * p2
    tpRoute(canvas, 150.0, rx, withAlpha(orange, 0.95 * aOut), 4.0)
    if p2 > 0.02 {
        canvas.drawRadialGradient(cx: rx, cy: tpRouteY(rx), radius: 22.0, colors: [rgba(255.0, 224.0, 170.0, 0.6 * aOut), rgba(255.0, 154.0, 77.0, 0.0)], locations: [0.0, 1.0])
        canvas.fillCircle(cx: rx, cy: tpRouteY(rx), radius: 5.0, color: rgba(255.0, 240.0, 210.0, aOut))
    }
    // 文字
    let ta = smoothstep(dClamp((el - 0.26) / 0.22, 0.0, 1.0)) * aOut
    let ty = (1.0 - ta) * 12.0
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "ZEEHO", x: 512.0, y: 204.0 + ty, size: 84.0, weight: DashFontWeight.heavy, color: rgba(246.0, 236.0, 211.0, ta), align: DashTextAlign.center, kern: 15.0, glowColor: rgba(11.0, 23.0, 19.0, 0.5 * ta))
    canvas.drawText(text: "SPORT", x: 512.0, y: 292.0 - ty, size: 120.0, weight: DashFontWeight.heavy, color: withAlpha(orange, ta), align: DashTextAlign.center, kern: 10.0, glowColor: withAlpha(orange, 0.40 * ta))
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let p3 = smoothstep(dClamp((el - 0.32) / 0.2, 0.0, 1.0)) * aOut
    canvas.drawText(text: "GEAR 04 · ZEEHO SPORT · ELEV 2400", x: 512.0, y: 398.0, size: 13.0, weight: DashFontWeight.semibold, color: rgba(201.0, 185.0, 142.0, 0.95 * p3), align: DashTextAlign.center, kern: 3.8)
}

// ---------- 氮气：等高脉冲环 + 路线疾走 + 高程标记闪动（零灯柱） ----------
public func drawTopoNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let mode = tpModeFromGear(ctx.s.vehicleGear)
    let acc = tpC1(mode)
    let nt = ctx.fx.effectTime
    let sand = rgba(246.0, 236.0, 211.0)
    let orange = rgba(255.0, 154.0, 77.0)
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

    // 等高脉冲环（围绕主峰）
    var k = 0
    while k < 4 {
        let ph = trFR(nt * 0.8 + toDouble(k) * 0.25)
        let R = 120.0 + ph * 240.0
        let ra = nm * (1.0 - ph) * 0.72
        tpLoop(canvas, 812.0, 244.0, R, 0.14, 1.0 + toDouble(k) * 0.5, withAlpha(k % 2 == 0 ? orange : sand, ra), k % 2 == 0 ? 3.0 : 1.6)
        k = k + 1
    }
    // 路线疾走（高亮段来回冲刺）
    let segments = 4
    var sIdx = 0
    while sIdx < segments {
        let ph = trFR(nt * (1.4 + toDouble(sIdx) * 0.21) + toDouble(sIdx) * 0.27)
        let x0 = 84.0 + ph * 640.0
        let x1 = x0 + 70.0 + 40.0 * asH(sIdx + 4, 9)
        let a = nm * dSin(pi * ph) * 0.9
        if a > 0.02 {
            tpRoute(canvas, x0, dMin(790.0, x1), withAlpha(rgba(255.0, 214.0, 150.0), a), 5.0)
        }
        sIdx = sIdx + 1
    }
    // 高程标闪动
    var m = 0
    while m < 3 {
        let on = 0.4 + 0.6 * dAbs(dSin(nt * 7.0 + toDouble(m) * 1.3))
        let mx = m == 0 ? 703.0 : (m == 1 ? 522.0 : 918.0)
        let my = m == 0 ? 141.0 : (m == 1 ? 191.0 : 381.0)
        canvas.drawArc(cx: mx, cy: my, radius: 6.0 + 4.0 * on, startDeg: 0.0, endDeg: 360.0, color: withAlpha(m == 0 ? orange : sand, 0.8 * nm * on), lineWidth: 2.0, cap: DashLineCap.butt)
        m = m + 1
    }
    // 底部地形剖面带
    canvas.fillLinearGradient(rect: DashRect(x: 0.0, y: 440.0, width: 1024.0, height: 40.0), x1: 0.0, y1: 440.0, x2: 0.0, y2: 480.0, colors: [rgba(8.0, 18.0, 15.0, 0.0), rgba(8.0, 18.0, 15.0, 0.7 * nm)], locations: [0.0, 1.0])
    var i = 0
    var px = 0.0
    var py = 468.0
    while i <= 32 {
        let x = toDouble(i) * 32.0
        let y = 462.0 - nm * (10.0 + 10.0 * dSin(toDouble(i) * 0.55 + nt * 5.0) + 6.0 * dSin(toDouble(i) * 1.3))
        canvas.drawLine(x1: px, y1: py, x2: x, y2: y, color: withAlpha(sand, 0.55 * nm), width: 1.8, cap: DashLineCap.round)
        px = x
        py = y
        i = i + 1
    }
    // 上下边线
    canvas.fillRect(rect: DashRect(x: 0.0, y: 8.0, width: 1024.0 * nm, height: 2.4), color: withAlpha(acc, 0.9 * nm))
    canvas.fillRect(rect: DashRect(x: 1024.0 - 1024.0 * nm, y: 470.0, width: 1024.0 * nm, height: 2.4), color: withAlpha(sand, 0.85 * nm))
    if nt >= 0.0 && nt < 0.14 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(246.0, 236.0, 211.0, (1.0 - nt / 0.14) * 0.24))
    }
    canvas.restore()
}

private func trFR(_ v: Double) -> Double {
    return v - toDouble(floorInt(v))
}

private func asH(_ i: Int, _ salt: Int) -> Double {
    return hashUnit(i, salt)
}
