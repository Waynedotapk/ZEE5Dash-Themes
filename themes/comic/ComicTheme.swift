// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// COMIC v1.0 — Pop-Art Halftone Cluster for ZEEHO AE5i (1024x480)
// electric yellow + halftone dots + rotating blue starburst · 252px outlined speed numeral with red hard shadow
// speech-bubble gear name · thick-border white data card · focus-line / full-cover sport cinema · comic impact nitro

import Foundation

// @ninebot-theme
// id: comic
// name: COMIC
// shortTag: COMIC
// subtitle: 波普漫画 · 电光黄网点 · 蓝爆炸星芒 · 黑描边速度字 · 拟声氮气
// author: MUSE
// appearance: light
// brands: all
// screens: all
// tags: comic, popart, light, gear, music
// entry: drawComicTheme
// nitroEntry: drawComicNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let cmRad: Double = 0.017453292519943295
private let cmTau: Double = 6.283185307179586
private let cmPi: Double = 3.141592653589793

private let cmPalette = DashThemePalette(
    isDark: false,
    bgPrimary: rgba(255.0, 217.0, 46.0),
    surfaceFill: rgba(255.0, 255.0, 255.0),
    surfaceStroke: rgba(17.0, 17.0, 17.0, 0.85),
    trackFill: rgba(17.0, 17.0, 17.0, 0.16),
    textPrimary: rgba(17.0, 17.0, 17.0),
    textSecondary: rgba(51.0, 51.0, 51.0),
    textMuted: rgba(102.0, 102.0, 102.0),
    accentPrimary: rgba(255.0, 59.0, 92.0),
    accentSecondary: rgba(47.0, 107.0, 255.0),
    accentWarn: rgba(255.0, 154.0, 60.0),
    accentDanger: rgba(224.0, 36.0, 60.0),
    accentRegen: rgba(31.0, 85.0, 255.0)
)

// MARK: - 7 档解析（逐项显式判断：-3=P / -2=H / -1=R / 0=N / 1=ASSIST / 2=ECO / 3=STREET / 4=ZEEHO SPORT）
// 返回内部 mode：-2=PARK, 0=HILL HOLD, 5=NEUTRAL, -1=REVERSE, 1..4=正向档

private func cmModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func cmMode(_ ctx: DashThemeContext) -> Int {
    return cmModeFromGear(ctx.effectiveGear)
}

private func cmAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func cmName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func cmRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func cmLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func cmLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func cmLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func cmMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func cmMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func cmFmtMMSS(_ totalSec: Double) -> String {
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



private func cmPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func cmPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func cmSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func cmSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func cmDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func cmRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func cmTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func cmQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func cmQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func cmHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func cmSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        cmPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                cmPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            cmPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func cmSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        cmQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            cmQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func cmBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func cmBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        cmQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            cmQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            cmQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}


// ============================================================================
// COMIC — 波普漫画（浅色主题 · 电光黄 + 网点 + 爆炸星芒 · 时速永远右锚）
// 文本 y 一律是字高中心（宿主 drawText: baseline = y + capH * 0.5）
// ============================================================================

private func cmHash(_ i: Int) -> Double {
    let v = dSin(toDouble(i) * 12.9898 + 4.1414) * 43758.5453
    return v - toDouble(floorInt(v))
}

private func cmFrac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

private func cmTwoLine(_ mode: Int) -> Bool {
    return mode == 4 || mode == 0
}

private func cmWord(_ mode: Int, _ which: Int) -> String {
    if mode == 4 { return which == 0 ? "ZEEHO" : "SPORT" }
    if mode == 0 { return which == 0 ? "HILL" : "HOLD" }
    return cmName(mode)
}

private func cmGearCode(_ mode: Int, _ raw: Int) -> String {
    if mode == -2 { return "GEAR P" }
    if mode == 0 { return "GEAR H" }
    if mode == 5 { return "GEAR N" }
    if mode == -1 { return "GEAR R" }
    return "GEAR 0\(raw)"
}

private func cmLockLabel(_ mode: Int) -> String {
    if mode == -2 { return "PARK · LOCKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == -1 { return "REVERSE" }
    if mode == 5 { return "NEUTRAL" }
    return ""
}

private func cmGlyph(_ s: TelemetrySnapshot, _ mode: Int) -> String {
    let l = cmLetter(mode)
    if l != "" { return l }
    return dashboardSpeedText(s)
}

private func cmRangeText(_ s: TelemetrySnapshot) -> String {
    if let rk = s.vehicleRangeKm { return "\(fmt0(rk)) km" }
    return "-- km"
}

private func cmVoltText(_ ctx: DashThemeContext) -> String {
    if let vt = ctx.battery.voltageText { return vt }
    return "--"
}

private func cmPowerText(_ kw: Double) -> String {
    let a = dAbs(kw)
    let num = a >= 10.0 ? fmt0(a) : fmt1(a)
    if kw < -0.03 { return "-\(num) kW" }
    return "\(num) kW"
}

// 圆角面板（lw <= 0 时只填充）
private func cmPanel(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor, _ lw: Double) {
    let p = DashPath()
    p.addRoundedRect(DashRect(x: x, y: y, width: w, height: h), r)
    canvas.fillPath(path: p, color: fill)
    if lw > 0.0 {
        canvas.strokePath(path: p, color: stroke, lineWidth: lw, cap: DashLineCap.butt, join: DashLineJoin.round)
    }
}

// 三角形（漫画气泡尾 / 聚焦线）
private func cmPoly3(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor, _ stroke: DashColor, _ lw: Double) {
    let p = DashPath()
    p.moveTo(x1, y1)
    p.lineTo(x2, y2)
    p.lineTo(x3, y3)
    p.close()
    canvas.fillPath(path: p, color: fill)
    if lw > 0.0 {
        canvas.strokePath(path: p, color: stroke, lineWidth: lw, cap: DashLineCap.butt, join: DashLineJoin.round)
    }
}

// 爆炸星芒（2n 顶点）
private func cmStar(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ ro: Double, _ ri: Double, _ n: Int, _ rot: Double, _ fill: DashColor, _ stroke: DashColor, _ lw: Double) {
    let p = DashPath()
    let total = n * 2
    var i = 0
    while i < total {
        let a = rot - 1.5707963267948966 + 3.141592653589793 * toDouble(i) / toDouble(n)
        let rr = (i % 2 == 0) ? ro : ri
        let px = cx + dCos(a) * rr
        let py = cy + dSin(a) * rr
        if i == 0 {
            p.moveTo(px, py)
        } else {
            p.lineTo(px, py)
        }
        i = i + 1
    }
    p.close()
    canvas.fillPath(path: p, color: fill)
    if lw > 0.0 {
        canvas.strokePath(path: p, color: stroke, lineWidth: lw, cap: DashLineCap.butt, join: DashLineJoin.round)
    }
}

// 边角网点（右上 / 左下两个三角，氮气时点径放大）
private func cmDots(canvas: DashCanvas, _ nm: Double) {
    let r1 = 3.2 * (1.0 + 0.55 * nm)
    let c1 = rgba(17.0, 17.0, 17.0, 0.17 * (1.0 + 0.5 * nm))
    var yy = 0.0
    var row = 0
    while yy <= 220.0 {
        let off = row % 2 == 0 ? 0.0 : 8.0
        var xx = 760.0
        while xx <= 1024.0 {
            let x = xx + off
            if x >= 760.0 + yy * 1.2 && x <= 1022.0 {
                canvas.fillCircle(cx: x, cy: yy, radius: r1, color: c1)
            }
            xx = xx + 16.0
        }
        yy = yy + 16.0
        row = row + 1
    }
    let r2 = 2.8 * (1.0 + 0.55 * nm)
    var y2 = 332.0
    var row2 = 0
    while y2 <= 480.0 {
        let off2 = row2 % 2 == 0 ? 0.0 : 7.0
        var x2 = 0.0
        while x2 <= 250.0 {
            let x = x2 + off2
            if x <= (480.0 - y2) * 1.667 && x <= 252.0 {
                canvas.fillCircle(cx: x, cy: y2, radius: r2, color: c1)
            }
            x2 = x2 + 14.0
        }
        y2 = y2 + 14.0
        row2 = row2 + 1
    }
}

// 旋转爆炸星芒 + 右锚 252px 描边速度字（红硬投影 / 黑描边 / 白填充）
private func cmNum(canvas: DashCanvas, _ s: TelemetrySnapshot, _ mode: Int, _ mx: Double, _ t: Double, _ nm: Double, _ accent: DashColor) {
    let cx = 712.0
    let cy = 238.0
    let rot = t * 0.10 + nm * 0.25
    cmStar(canvas, cx, cy, 268.0, 196.0, 14, rot, accent, rgba(17.0, 17.0, 17.0), 7.0)
    // 星芒内白色网点（只画在内切圆内，无需裁剪）
    let dotc = rgba(255.0, 255.0, 255.0, 0.30)
    var gy = -180.0
    var row = 0
    while gy <= 180.0 {
        let off = row % 2 == 0 ? 0.0 : 10.0
        var gx = -180.0
        while gx <= 180.0 {
            let px = gx + off
            if px * px + gy * gy <= 32400.0 {
                canvas.fillCircle(cx: cx + px, cy: cy + gy, radius: 3.0, color: dotc)
            }
            gx = gx + 20.0
        }
        gy = gy + 20.0
        row = row + 1
    }
    let glyph = cmGlyph(s, mode)
    let lock = glyph == "P" || glyph == "H" || glyph == "R" || glyph == "N"
    var size = 252.0
    if strLen(glyph) >= 3 {
        size = 200.0
    } else if lock {
        size = 290.0
    }
    size = size * dLerp(1.0, 0.9, mx) * (1.0 + 0.03 * nm)
    let ny = dLerp(213.0, 210.0, mx)
    let nx = 976.0 + dSin(t * 60.0) * 3.0 * nm
    let kern = -0.02 * size
    // 红色硬投影
    canvas.drawText(
        text: glyph, x: nx + 11.0 + 7.0 * nm, y: ny + 11.0 + 7.0 * nm, size: size,
        weight: DashFontWeight.heavy, color: accent, align: DashTextAlign.right,
        skew: 0.14, kern: kern, strokeColor: rgba(17.0, 17.0, 17.0), strokeWidthPercent: -5.0
    )
    // 白字 + 黑描边
    canvas.drawText(
        text: glyph, x: nx, y: ny, size: size,
        weight: DashFontWeight.heavy, color: rgba(255.0, 255.0, 255.0), align: DashTextAlign.right,
        skew: 0.14, kern: kern, strokeColor: rgba(17.0, 17.0, 17.0), strokeWidthPercent: -5.0
    )
    let label = cmLockLabel(mode)
    if label != "" {
        canvas.fillRect(rect: DashRect(x: 742.0, y: 404.0, width: 230.0, height: 36.0), color: rgba(17.0, 17.0, 17.0))
        canvas.drawText(text: label, x: 962.0, y: 422.0, size: 15.0, weight: DashFontWeight.heavy, color: rgba(255.0, 217.0, 46.0), align: DashTextAlign.right, kern: 3.0)
    } else {
        canvas.fillRect(rect: DashRect(x: 836.0, y: 404.0, width: 130.0, height: 36.0), color: rgba(17.0, 17.0, 17.0))
        canvas.drawText(text: "KM/H", x: 901.0, y: 422.0, size: 19.0, weight: DashFontWeight.heavy, color: rgba(255.0, 217.0, 46.0), align: DashTextAlign.center, kern: 5.0)
    }
}

private func cmBanner(canvas: DashCanvas, _ s: TelemetrySnapshot) {
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: 36.0), color: rgba(17.0, 17.0, 17.0))
    canvas.drawText(text: "MUSE COMICS · ISSUE 06", x: 20.0, y: 19.0, size: 15.0, weight: DashFontWeight.heavy, color: rgba(255.0, 217.0, 46.0), align: DashTextAlign.left, kern: 3.0)
    canvas.drawText(text: "ZEEHO AE5i · \(snapshotClockText(s))", x: 1004.0, y: 19.0, size: 15.0, weight: DashFontWeight.heavy, color: rgba(255.0, 217.0, 46.0), align: DashTextAlign.right, kern: 3.0)
}

// 骑行态左上：GEAR 标签 + 黑边白色对话气泡（斜体档位名）
private func cmBubble(canvas: DashCanvas, _ mode: Int, _ gearName: String, _ gearRaw: Int, _ alpha: Double, _ accent: DashColor) {
    if alpha <= 0.01 { return }
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let ink = rgba(17.0, 17.0, 17.0, alpha)
    let white = rgba(255.0, 255.0, 255.0, alpha)
    let yel = rgba(255.0, 217.0, 46.0, alpha)
    canvas.fillRect(rect: DashRect(x: 64.0, y: 56.0, width: 88.0, height: 22.0), color: withAlpha(accent, alpha))
    canvas.drawText(text: cmGearCode(mode, gearRaw), x: 108.0, y: 67.0, size: 11.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.center, kern: 1.8)
    // 硬投影
    cmPoly3(canvas, 94.0, 196.0, 72.0, 232.0, 136.0, 200.0, ink, ink, 0.0)
    cmPanel(canvas, 72.0, 94.0, 280.0, 104.0, 22.0, ink, ink, 0.0)
    // 气泡尾 + 主体
    cmPoly3(canvas, 92.0, 188.0, 68.0, 226.0, 132.0, 190.0, withAlpha(accent, alpha), ink, 6.0)
    cmPanel(canvas, 64.0, 86.0, 280.0, 104.0, 22.0, withAlpha(accent, alpha), ink, 6.0)
    if cmTwoLine(mode) {
        canvas.drawText(text: cmWord(mode, 0), x: 204.0, y: 120.0, size: 38.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.center, skew: 0.12)
        canvas.drawText(text: cmWord(mode, 1), x: 204.0, y: 160.0, size: 38.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.center, skew: 0.12)
    } else {
        let gl = strLen(gearName)
        let ns = gl >= 7 ? 54.0 : 62.0
        canvas.drawText(text: gearName, x: 204.0, y: 139.0, size: ns, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.center, skew: 0.14)
    }
}

// 骑行态数据卡 + 底部标语
private func cmData(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, kw: Double, isRegen: Bool, alpha: Double, accent: DashColor) {
    if alpha <= 0.01 { return }
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let ink = rgba(17.0, 17.0, 17.0, alpha)
    let white = rgba(255.0, 255.0, 255.0, alpha)
    let lab = rgba(51.0, 51.0, 51.0, alpha)
    cmPanel(canvas, 50.0, 222.0, 356.0, 184.0, 8.0, ink, ink, 0.0)
    cmPanel(canvas, 44.0, 216.0, 356.0, 184.0, 8.0, white, ink, 5.5)
    let low = ctx.battery.hasData && (ctx.battery.percent ?? 0.0) <= 15.0
    let pct = ctx.battery.hasData ? ctx.battery.percentText : "--"
    let sep = rgba(17.0, 17.0, 17.0, 0.22 * alpha)
    // row 0
    canvas.fillCircle(cx: 68.0, cy: 237.0, radius: 5.0, color: ink)
    canvas.drawText(text: "BATTERY", x: 84.0, y: 238.0, size: 14.0, weight: DashFontWeight.heavy, color: lab, align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: pct, x: 382.0, y: 238.0, size: 21.0, weight: DashFontWeight.heavy, color: low ? rgba(224.0, 36.0, 60.0, alpha) : ink, align: DashTextAlign.right)
    canvas.fillRect(rect: DashRect(x: 62.0, y: 253.0, width: 322.0, height: 1.3), color: sep)
    // row 1
    canvas.fillCircle(cx: 68.0, cy: 269.0, radius: 5.0, color: ink)
    canvas.drawText(text: "RANGE", x: 84.0, y: 270.0, size: 14.0, weight: DashFontWeight.heavy, color: lab, align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: cmRangeText(s), x: 382.0, y: 270.0, size: 21.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.right)
    canvas.fillRect(rect: DashRect(x: 62.0, y: 285.0, width: 322.0, height: 1.3), color: sep)
    // row 2
    canvas.fillCircle(cx: 68.0, cy: 301.0, radius: 5.0, color: ink)
    canvas.drawText(text: "POWER", x: 84.0, y: 302.0, size: 14.0, weight: DashFontWeight.heavy, color: lab, align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: cmPowerText(kw), x: 382.0, y: 302.0, size: 21.0, weight: DashFontWeight.heavy, color: isRegen ? rgba(31.0, 85.0, 255.0, alpha) : withAlpha(mixColor(accent, rgba(17.0, 17.0, 17.0), 0.30), alpha), align: DashTextAlign.right)
    canvas.fillRect(rect: DashRect(x: 62.0, y: 317.0, width: 322.0, height: 1.3), color: sep)
    // row 3
    canvas.fillCircle(cx: 68.0, cy: 333.0, radius: 5.0, color: ink)
    canvas.drawText(text: "VOLT", x: 84.0, y: 334.0, size: 14.0, weight: DashFontWeight.heavy, color: lab, align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: cmVoltText(ctx), x: 382.0, y: 334.0, size: 21.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.right)
    canvas.fillRect(rect: DashRect(x: 62.0, y: 349.0, width: 322.0, height: 1.3), color: sep)
    // row 4
    canvas.fillCircle(cx: 68.0, cy: 365.0, radius: 5.0, color: ink)
    canvas.drawText(text: "TRIP", x: 84.0, y: 366.0, size: 14.0, weight: DashFontWeight.heavy, color: lab, align: DashTextAlign.left, kern: 1.8)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: 382.0, y: 366.0, size: 21.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.right)
    canvas.drawText(text: "POP ART · HALFTONE · ZERO GRAVITY", x: 48.0, y: 452.0, size: 13.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left, kern: 3.0)
}

// 音乐态左侧分镜格：电量% / 续航 km / 功率 / 电压 / 行程 / 时钟
private func cmStrip(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    mode: Int,
    gearName: String,
    gearRaw: Int,
    kw: Double,
    isRegen: Bool,
    alpha: Double
) {
    if alpha <= 0.01 { return }
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let ink = rgba(17.0, 17.0, 17.0, alpha)
    let white = rgba(255.0, 255.0, 255.0, alpha)
    let lab = rgba(51.0, 51.0, 51.0, alpha)
    let yel = rgba(255.0, 217.0, 46.0, alpha)
    cmPanel(canvas, 44.0, 64.0, 196.0, 388.0, 8.0, ink, ink, 0.0)
    cmPanel(canvas, 36.0, 56.0, 196.0, 388.0, 8.0, white, ink, 5.0)
    canvas.fillRect(rect: DashRect(x: 48.0, y: 68.0, width: 88.0, height: 20.0), color: ink)
    canvas.drawText(text: cmGearCode(mode, gearRaw), x: 92.0, y: 78.0, size: 10.5, weight: DashFontWeight.heavy, color: yel, align: DashTextAlign.center, kern: 1.8)
    let two = cmTwoLine(mode)
    if two {
        canvas.drawText(text: gearName, x: 50.0, y: 104.0, size: 14.5, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left, skew: 0.10, kern: 0.2)
    } else {
        canvas.drawText(text: gearName, x: 50.0, y: 104.0, size: 22.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left, skew: 0.10, kern: 0.5)
    }
    canvas.fillRect(rect: DashRect(x: 48.0, y: 118.0, width: 170.0, height: 3.0), color: ink)
    let low = ctx.battery.hasData && (ctx.battery.percent ?? 0.0) <= 15.0
    let pct = ctx.battery.hasData ? ctx.battery.percentText : "--"
    canvas.drawText(text: "BATTERY", x: 50.0, y: 136.0, size: 11.5, weight: DashFontWeight.heavy, color: lab, align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: pct, x: 48.0, y: 170.0, size: 38.0, weight: DashFontWeight.heavy, color: low ? rgba(224.0, 36.0, 60.0, alpha) : ink, align: DashTextAlign.left)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "续航 \(cmRangeText(s))", x: 50.0, y: 196.0, size: 12.5, weight: DashFontWeight.semibold, color: rgba(68.0, 68.0, 68.0, alpha), align: DashTextAlign.left)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.fillRect(rect: DashRect(x: 48.0, y: 210.0, width: 170.0, height: 2.5), color: ink)
    canvas.drawText(text: "POWER", x: 50.0, y: 226.0, size: 11.5, weight: DashFontWeight.heavy, color: lab, align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: cmPowerText(kw), x: 50.0, y: 249.0, size: 20.0, weight: DashFontWeight.heavy, color: isRegen ? rgba(31.0, 85.0, 255.0, alpha) : ink, align: DashTextAlign.left)
    canvas.drawText(text: "VOLT", x: 50.0, y: 272.0, size: 11.5, weight: DashFontWeight.heavy, color: lab, align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: cmVoltText(ctx), x: 50.0, y: 290.0, size: 14.5, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left)
    canvas.drawText(text: "TRIP", x: 50.0, y: 312.0, size: 11.5, weight: DashFontWeight.heavy, color: lab, align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: 50.0, y: 330.0, size: 14.5, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left)
    // 小网点块
    let dotc = rgba(17.0, 17.0, 17.0, 0.16 * alpha)
    var dy = 352.0
    var row = 0
    while dy <= 392.0 {
        let off = row % 2 == 0 ? 0.0 : 7.0
        var dx = 52.0
        while dx <= 200.0 {
            canvas.fillCircle(cx: dx + off, cy: dy, radius: 2.6, color: dotc)
            dx = dx + 14.0
        }
        dy = dy + 13.0
        row = row + 1
    }
    canvas.drawText(text: snapshotClockText(s), x: 50.0, y: 430.0, size: 18.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left, kern: 1.5)
}

// 迷你漫画封面（宿主封面优先；否则黄底蓝星 + 白圆）
private func cmCover(canvas: DashCanvas, _ s: TelemetrySnapshot, _ x: Double, _ y: Double, _ sz: Double, _ alpha: Double) {
    let ink = rgba(17.0, 17.0, 17.0, alpha)
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: x + sz * 0.5, cy: y + sz * 0.5, width: sz, height: sz, alpha: alpha)
        canvas.drawLine(x1: x + 2.0, y1: y + 2.0, x2: x + sz - 2.0, y2: y + 2.0, color: ink, width: 4.0, cap: DashLineCap.butt)
        canvas.drawLine(x1: x + 2.0, y1: y + sz - 2.0, x2: x + sz - 2.0, y2: y + sz - 2.0, color: ink, width: 4.0, cap: DashLineCap.butt)
        canvas.drawLine(x1: x + 2.0, y1: y + 2.0, x2: x + 2.0, y2: y + sz - 2.0, color: ink, width: 4.0, cap: DashLineCap.butt)
        canvas.drawLine(x1: x + sz - 2.0, y1: y + 2.0, x2: x + sz - 2.0, y2: y + sz - 2.0, color: ink, width: 4.0, cap: DashLineCap.butt)
        return
    }
    canvas.fillRect(rect: DashRect(x: x, y: y, width: sz, height: sz), color: rgba(255.0, 217.0, 46.0, alpha))
    cmStar(canvas, x + sz * 0.5, y + sz * 0.5, 40.0, 28.0, 10, 0.1, rgba(47.0, 107.0, 255.0, alpha), ink, 4.0)
    canvas.fillCircle(cx: x + sz * 0.5, cy: y + sz * 0.5, radius: 14.0, color: rgba(255.0, 255.0, 255.0, alpha))
    canvas.drawArc(cx: x + sz * 0.5, cy: y + sz * 0.5, radius: 14.0, startDeg: 0.0, endDeg: 360.0, color: ink, lineWidth: 3.0, cap: DashLineCap.round)
    canvas.drawLine(x1: x + 2.0, y1: y + 2.0, x2: x + sz - 2.0, y2: y + 2.0, color: ink, width: 4.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: x + 2.0, y1: y + sz - 2.0, x2: x + sz - 2.0, y2: y + sz - 2.0, color: ink, width: 4.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: x + 2.0, y1: y + 2.0, x2: x + 2.0, y2: y + sz - 2.0, color: ink, width: 4.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: x + sz - 2.0, y1: y + 2.0, x2: x + sz - 2.0, y2: y + sz - 2.0, color: ink, width: 4.0, cap: DashLineCap.butt)
}

// 音乐态中栏：迷你封面 + 歌名 + 黄底黑边歌词旁白框 + 进度条
private func cmMusicPanel(canvas: DashCanvas, ctx: DashThemeContext, s: TelemetrySnapshot, alpha: Double) {
    if alpha <= 0.01 { return }
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let ink = rgba(17.0, 17.0, 17.0, alpha)
    let white = rgba(255.0, 255.0, 255.0, alpha)
    let yel = rgba(255.0, 217.0, 46.0, alpha)
    let red = rgba(255.0, 59.0, 92.0, alpha)
    cmPanel(canvas, 252.0, 64.0, 364.0, 300.0, 8.0, ink, ink, 0.0)
    cmPanel(canvas, 244.0, 56.0, 364.0, 300.0, 8.0, white, ink, 5.0)
    canvas.fillRect(rect: DashRect(x: 262.0, y: 72.0, width: 6.0, height: 12.0), color: red)
    canvas.drawText(text: "NOW PLAYING", x: 276.0, y: 78.0, size: 11.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left, kern: 2.0)
    cmCover(canvas, s, 260.0, 94.0, 84.0, alpha)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let titleLine = strWrapLine(titleRaw, 20, 0)
    let artistLine = strWrapLine(s.mediaArtist, 26, 0)
    canvas.setFontDesign(design: DashFontDesign.standard)
    if strLen(titleLine) > 0 {
        canvas.drawText(text: titleLine, x: 360.0, y: 106.0, size: 15.5, weight: DashFontWeight.bold, color: ink, align: DashTextAlign.left)
    }
    if strLen(artistLine) > 0 {
        canvas.drawText(text: artistLine, x: 360.0, y: 126.0, size: 11.5, weight: DashFontWeight.medium, color: rgba(85.0, 85.0, 85.0, alpha), align: DashTextAlign.left)
    }
    let prev = ctx.fx.previousMediaTitle
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 30, 0), x: 262.0, y: 178.0, size: 13.5, weight: DashFontWeight.medium, color: rgba(119.0, 119.0, 119.0, alpha), align: DashTextAlign.left)
    }
    // 黄底黑边歌词旁白框
    cmPanel(canvas, 256.0, 198.0, 340.0, 76.0, 4.0, yel, ink, 4.5)
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let fade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.40, 0.0, 1.0))
    let dy = (1.0 - fade) * 8.0
    let la = alpha * (0.2 + 0.8 * fade)
    let line0 = strWrapLine(lyric, 18, 0)
    let line1 = strWrapLine(lyric, 18, 1)
    if strLen(line0) > 0 {
        canvas.drawText(text: line0, x: 272.0, y: 222.0 + dy, size: 25.0, weight: DashFontWeight.bold, color: rgba(17.0, 17.0, 17.0, la), align: DashTextAlign.left)
    }
    if strLen(line1) > 0 {
        canvas.drawText(text: line1, x: 272.0, y: 250.0 + dy, size: 25.0, weight: DashFontWeight.bold, color: rgba(17.0, 17.0, 17.0, la), align: DashTextAlign.left)
    }
    // 进度条
    canvas.setFontDesign(design: DashFontDesign.mecha)
    cmPanel(canvas, 262.0, 286.0, 328.0, 10.0, 2.0, white, ink, 2.5)
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    if prog > 0.004 {
        canvas.fillRect(rect: DashRect(x: 266.0, y: 289.2, width: 320.0 * prog, height: 3.6), color: red)
    }
    canvas.drawText(text: cmFmtMMSS(s.mediaDurationSec * prog), x: 262.0, y: 314.0, size: 11.0, weight: DashFontWeight.heavy, color: rgba(51.0, 51.0, 51.0, alpha), align: DashTextAlign.left, kern: 0.6)
    canvas.drawText(text: cmFmtMMSS(s.mediaDurationSec), x: 590.0, y: 314.0, size: 11.0, weight: DashFontWeight.heavy, color: rgba(51.0, 51.0, 51.0, alpha), align: DashTextAlign.right, kern: 0.6)
    canvas.drawText(text: "PANEL 02 · LYRICS", x: 262.0, y: 338.0, size: 10.0, weight: DashFontWeight.heavy, color: rgba(102.0, 102.0, 102.0, alpha), align: DashTextAlign.left, kern: 2.0)
}

// SPORT 切档过场（1.20s：聚焦线收拢 → 爆炸星芒上的 ZEEHO SPORT 封面 → 星芒放大盖屏硬切）
private func cmCinema(canvas: DashCanvas, _ s: Double) {
    let cx = 512.0
    let cy = 240.0
    let ink = rgba(17.0, 17.0, 17.0)
    let yel = rgba(255.0, 217.0, 46.0)
    let white = rgba(255.0, 255.0, 255.0)
    let red = rgba(255.0, 59.0, 92.0)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    if s < 0.26 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: yel)
        let p1 = smoothstep(dClamp(s / 0.26, 0.0, 1.0))
        let r0 = dLerp(340.0, 60.0, p1)
        canvas.fillCircle(cx: cx, cy: cy, radius: r0, color: white)
        var k = 0
        while k < 48 {
            let a = toDouble(k) * 0.1308996938995747 + 0.04
            let m3 = (k * 7) % 3
            let w = 0.016 + 0.014 * toDouble(m3)
            let x1 = cx + dCos(a) * r0
            let y1 = cy + dSin(a) * r0
            let x2 = cx + dCos(a - w) * 780.0
            let y2 = cy + dSin(a - w) * 780.0
            let x3 = cx + dCos(a + w) * 780.0
            let y3 = cy + dSin(a + w) * 780.0
            cmPoly3(canvas, x1, y1, x2, y2, x3, y3, ink, ink, 0.0)
            k = k + 1
        }
        canvas.fillCircle(cx: cx, cy: cy, radius: r0 * 0.55, color: white)
    } else if s < 0.86 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: yel)
        cmDots(canvas, 0.6)
        cmStar(canvas, cx, 250.0, 300.0, 214.0, 16, s * 1.2, rgba(47.0, 107.0, 255.0), ink, 8.0)
        // 星内白点
        let dotc = rgba(255.0, 255.0, 255.0, 0.28)
        var gy = -190.0
        var row = 0
        while gy <= 190.0 {
            let off = row % 2 == 0 ? 0.0 : 9.0
            var gx = -190.0
            while gx <= 190.0 {
                let px = gx + off
                if px * px + gy * gy <= 35344.0 {
                    canvas.fillCircle(cx: cx + px, cy: 250.0 + gy, radius: 3.0, color: dotc)
                }
                gx = gx + 18.0
            }
            gy = gy + 18.0
            row = row + 1
        }
        canvas.fillRect(rect: DashRect(x: 352.0, y: 54.0, width: 320.0, height: 30.0), color: ink)
        canvas.drawText(text: "MUSE COMICS · OVERDRIVE", x: 512.0, y: 69.0, size: 14.0, weight: DashFontWeight.heavy, color: yel, align: DashTextAlign.center, kern: 4.0)
        cmStar(canvas, 214.0, 130.0, 26.0, 10.0, 6, 0.2, white, ink, 4.0)
        cmStar(canvas, 814.0, 112.0, 20.0, 8.0, 6, 0.5, white, ink, 4.0)
        // ZEEHO SPORT
        canvas.drawText(text: "ZEEHO", x: 524.0, y: 160.0, size: 104.0, weight: DashFontWeight.heavy, color: red, align: DashTextAlign.center, skew: 0.14, kern: -2.0, strokeColor: ink, strokeWidthPercent: -6.0)
        canvas.drawText(text: "ZEEHO", x: 512.0, y: 148.0, size: 104.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.center, skew: 0.14, kern: -2.0, strokeColor: ink, strokeWidthPercent: -6.0)
        canvas.drawText(text: "SPORT", x: 526.0, y: 274.0, size: 150.0, weight: DashFontWeight.heavy, color: red, align: DashTextAlign.center, skew: 0.14, kern: -4.0, strokeColor: ink, strokeWidthPercent: -6.0)
        canvas.drawText(text: "SPORT", x: 512.0, y: 262.0, size: 150.0, weight: DashFontWeight.heavy, color: white, align: DashTextAlign.center, skew: 0.14, kern: -4.0, strokeColor: ink, strokeWidthPercent: -6.0)
        cmPanel(canvas, 398.0, 400.0, 240.0, 42.0, 4.0, ink, ink, 0.0)
        cmPanel(canvas, 392.0, 394.0, 240.0, 42.0, 4.0, white, ink, 5.0)
        canvas.drawText(text: "GEAR 04 · ZEEHO SPORT", x: 512.0, y: 415.0, size: 15.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.center, kern: 3.0)
    } else {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: yel)
        let p3 = smoothstep(dClamp((s - 0.86) / 0.34, 0.0, 1.0))
        let p24 = p3 * p3 * (0.5 + 0.5 * p3)
        cmStar(canvas, cx, 250.0, 340.0 + 1900.0 * p24, 250.0 + 1350.0 * p24, 14, 0.3, rgba(47.0, 107.0, 255.0), ink, 8.0)
    }
}

public func drawComicTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "comic", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let mode = cmMode(ctx)
    let isSport = mode == 4
    let gearName = cmName(mode)
    let gearRaw = cmRaw(mode)
    let accent = cmAccent(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let hasPower = ctx.signals.hasPower
    let rawWatts = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let activeWatts = hasPower ? rawWatts : 0.0
    let smoothWatts = hasPower ? ctx.fx.powerDialWattsSmooth + (activeWatts - ctx.fx.powerDialWattsSmooth) * 0.4 : 0.0
    let kw = smoothWatts / 1000.0
    let isRegen = hasPower && kw < -0.03
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let t = ctx.now
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(255.0, 217.0, 46.0))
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

    cmDots(canvas, nm)
    cmNum(canvas, s, mode, musicMix, t, nm, accent)
    cmBanner(canvas, s)

    let aR = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aR > 0.01 {
        cmBubble(canvas, mode, gearName, gearRaw, aR, accent)
        cmData(canvas, ctx: ctx, s: s, kw: kw, isRegen: isRegen, alpha: aR, accent: accent)
    }
    let aM = smoothstep(dClamp(musicMix / 0.7, 0.0, 1.0))
    if aM > 0.01 {
        cmStrip(canvas, ctx: ctx, s: s, mode: mode, gearName: gearName, gearRaw: gearRaw, kw: kw, isRegen: isRegen, alpha: aM)
        cmMusicPanel(canvas, ctx: ctx, s: s, alpha: aM)
    }

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        cmCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

// 氮气入口：白闪 + 漫画速度线 + 冲击星环 + 「POW!」拟声字 + 上下红蓝边条（零灯柱）
public func drawComicNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let nt = ctx.fx.effectTime
    let ink = rgba(17.0, 17.0, 17.0)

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

    if nt >= 0.0 && nt < 0.14 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(255.0, 255.0, 255.0, (1.0 - nt / 0.14) * 0.35))
    }
    // 漫画速度线（14 条自左向右掠过）
    var i = 0
    while i < 14 {
        let isTop = i % 2 == 0
        let baseY = isTop ? 50.0 : 274.0
        let span = isTop ? 150.0 : 168.0
        let yy = baseY + cmHash(i + 3) * span
        let len = 60.0 + 160.0 * cmHash(i + 29)
        let ph = cmFrac(nt * (1.6 + cmHash(i + 5) * 1.2) + cmHash(i + 41))
        let x = -200.0 + ph * (1224.0 + len)
        let a = nm * 0.34 * dSin(3.141592653589793 * ph)
        if a > 0.01 {
            let th = i % 3 == 0 ? 4.0 : 2.5
            canvas.fillRect(rect: DashRect(x: x, y: yy, width: len, height: th), color: rgba(17.0, 17.0, 17.0, a))
        }
        i = i + 1
    }
    // 扩散冲击星环（自星芒外侧向外）
    var k = 0
    while k < 2 {
        let q = cmFrac(nt * 1.5 + toDouble(k) * 0.5)
        let rr = 300.0 + 260.0 * q
        let a = nm * (1.0 - q) * 0.85
        if a > 0.02 {
            cmStar(canvas, 712.0, 238.0, rr, rr * 0.74, 12, 0.2 * toDouble(k) + nt * 0.4, rgba(0.0, 0.0, 0.0, 0.0), rgba(17.0, 17.0, 17.0, a), 6.0)
        }
        k = k + 1
    }
    // POW! 拟声字（黑底影 + 红字黑描边）
    let ps = 46.0 + 4.0 * dSin(nt * 24.0)
    canvas.drawText(
        text: "POW!", x: 104.0, y: 412.0, size: ps, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.left,
        skew: 0.14, kern: 1.0, strokeColor: ink, strokeWidthPercent: -8.0
    )
    canvas.drawText(
        text: "POW!", x: 96.0, y: 404.0, size: ps, weight: DashFontWeight.heavy, color: rgba(255.0, 59.0, 92.0), align: DashTextAlign.left,
        skew: 0.14, kern: 1.0, strokeColor: ink, strokeWidthPercent: -8.0
    )
    // 上下边条
    canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 1024.0, height: 6.0), color: rgba(255.0, 59.0, 92.0, 0.85 * nm))
    canvas.fillRect(rect: DashRect(x: 0.0, y: 474.0, width: 1024.0, height: 6.0), color: rgba(47.0, 107.0, 255.0, 0.85 * nm))
    canvas.restore()
}
