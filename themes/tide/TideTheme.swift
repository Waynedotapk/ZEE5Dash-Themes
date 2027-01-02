// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// TIDE v1.0 — Liquid Surface Cluster for ZEEHO AE5i (1024x480)
// no ring no needle · thin right-anchored speed numeral · full-width liquid tube = speedometer
// drifting contours · music stage (tube shrinks left, 90% numeral stays right) · surge cinema · swell nitro

import Foundation

// @ninebot-theme
// id: tide
// name: TIDE
// shortTag: TIDE
// subtitle: 流体仪表 · 横向液面管即速度 · 等高线 · 潮涌过场 · 涌浪泡沫氮气
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: fluid, minimal, gear, music
// entry: drawTideTheme
// nitroEntry: drawTideNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let tdRad: Double = 0.017453292519943295
private let tdTau: Double = 6.283185307179586
private let tdPi: Double = 3.141592653589793

private let tdPalette = DashThemePalette(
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

private func tdModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func tdMode(_ ctx: DashThemeContext) -> Int {
    return tdModeFromGear(ctx.effectiveGear)
}

private func tdAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func tdName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func tdRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func tdLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func tdLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func tdLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func tdMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func tdMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func tdFmtMMSS(_ totalSec: Double) -> String {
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



private func tdPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func tdPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func tdSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func tdSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func tdDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func tdRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func tdTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func tdQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func tdQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func tdHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func tdSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        tdPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                tdPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            tdPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func tdSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        tdQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            tdQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func tdBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func tdBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        tdQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            tdQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            tdQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}


private func tdMid(_ baseline: Double, _ size: Double) -> Double {
    return baseline - size * 0.36
}

// ============================================================================
// TIDE — 潮汐（无环无针的流体仪表 · 整屏横向液面管 · 时速永远锚定右侧）
// ============================================================================

private func tdHash(_ i: Int) -> Double {
    let v = dSin(toDouble(i) * 12.9898 + 4.1414) * 43758.5453
    return v - toDouble(floorInt(v))
}

private func tdFrac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

private func tdLockLabel(_ mode: Int) -> String {
    if mode == -2 { return "PARK · LOCKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == -1 { return "REVERSE" }
    if mode == 5 { return "NEUTRAL" }
    return ""
}

private func tdGlyph(_ s: TelemetrySnapshot, _ mode: Int) -> String {
    let l = tdLetter(mode)
    if l != "" { return l }
    return dashboardSpeedText(s)
}

private func tdNumSize(_ glyph: String, _ mx: Double) -> Double {
    var size = 218.0 * dLerp(1.0, 0.9, mx)
    if strLen(glyph) >= 3 { size = size * 0.72 }
    return size
}

// 无 measureText：用字形宽度近似（锁止字母 0.72em，数字 0.56em）
private func tdNumWidth(_ glyph: String, _ size: Double) -> Double {
    let lock = glyph == "P" || glyph == "H" || glyph == "R" || glyph == "N"
    if lock { return size * 0.72 }
    return size * 0.56 * toDouble(strLen(glyph))
}

private func tdRangeText(_ s: TelemetrySnapshot) -> String {
    if let rk = s.vehicleRangeKm { return "\(fmt0(rk)) km" }
    return "-- km"
}

private func tdVoltText(_ ctx: DashThemeContext) -> String {
    if let vt = ctx.battery.voltageText { return vt }
    return "--"
}

private func tdPowerText(_ kw: Double) -> String {
    let a = dAbs(kw)
    let num = a >= 10.0 ? fmt0(a) : fmt1(a)
    if kw < -0.03 { return "-\(num) kW" }
    return "\(num) kW"
}

// 封面（宿主动态专辑封面 / 液面渐变占位卡）
private func tdCover(canvas: DashCanvas, _ x: Double, _ y: Double, _ sz: Double, _ acc: DashColor, _ hasArt: Bool, _ alpha: Double) {
    if hasArt {
        canvas.drawImage(name: "__media_album_art", cx: x + sz * 0.5, cy: y + sz * 0.5, width: sz, height: sz, alpha: alpha)
        return
    }
    canvas.fillRect(rect: DashRect(x: x, y: y, width: sz, height: sz), color: rgba(10.0, 26.0, 34.0, alpha))
    canvas.fillLinearGradient(
        rect: DashRect(x: x, y: y, width: sz, height: sz),
        x1: x, y1: y + sz, x2: x + sz, y2: y,
        colors: [withAlpha(mixColor(acc, rgba(3.0, 9.0, 15.0), 0.72), alpha), withAlpha(acc, alpha), rgba(233.0, 255.0, 251.0, 0.92 * alpha)],
        locations: [0.0, 0.62, 1.0]
    )
    var k = 0
    while k < 3 {
        let path = DashPath()
        var i = 0
        while i <= 24 {
            let px = x + toDouble(i) * (sz / 24.0)
            let py = y + sz * (0.42 + toDouble(k) * 0.16) + dSin(toDouble(i) * 0.55 + toDouble(k) * 1.4) * sz * 0.05
            if i == 0 {
                path.moveTo(px, py)
            } else {
                path.lineTo(px, py)
            }
            i = i + 1
        }
        canvas.strokePath(path: path, color: rgba(3.0, 9.0, 15.0, (0.55 - toDouble(k) * 0.14) * alpha), lineWidth: 1.6, cap: DashLineCap.round, join: DashLineJoin.round)
        k = k + 1
    }
    let bc = rgba(233.0, 255.0, 251.0, 0.22 * alpha)
    canvas.drawLine(x1: x, y1: y, x2: x + sz, y2: y, color: bc, width: 1.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: x, y1: y + sz, x2: x + sz, y2: y + sz, color: bc, width: 1.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: x, y1: y, x2: x, y2: y + sz, color: bc, width: 1.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: x + sz, y1: y, x2: x + sz, y2: y + sz, color: bc, width: 1.0, cap: DashLineCap.butt)
}

// 背景等高线（随档位染色，缓慢漂移）
private func tdContours(canvas: DashCanvas, _ t: Double, _ acc: DashColor, _ mx: Double) {
    var k = 0
    while k < 4 {
        let path = DashPath()
        var i = 0
        while i <= 64 {
            let x = toDouble(i) * 16.0
            let y = 436.0 + toDouble(k) * 13.0 + dSin(toDouble(i) / 64.0 * 3.141592653589793 * 3.0 + toDouble(k) * 1.3) * 7.0 + dSin(t * 0.45 + toDouble(k) * 1.7) * 1.6
            if i == 0 {
                path.moveTo(x, y)
            } else {
                path.lineTo(x, y)
            }
            i = i + 1
        }
        canvas.strokePath(path: path, color: withAlpha(acc, (0.13 - toDouble(k) * 0.022) * (1.0 - 0.5 * mx)), lineWidth: 1.0, cap: DashLineCap.butt, join: DashLineJoin.round)
        k = k + 1
    }
}

// 液面管（左端在音乐态收缩；液位从管左端向右生长）
private func tdTube(canvas: DashCanvas, _ acc: DashColor, _ tx0: Double, _ tx1: Double, _ frac: Double, _ nm: Double, _ t: Double) {
    let tw = tx1 - tx0
    let ty = 300.0
    let th = 32.0
    canvas.drawPill(rect: DashRect(x: tx0, y: ty, width: tw, height: th), fill: rgba(7.0, 23.0, 31.0), stroke: withAlpha(acc, 0.26), radius: 16.0)
    let fracFill = dClamp(frac * (1.0 + 0.16 * nm), 0.0, 1.0)
    var fw = tw * fracFill
    if fw > 0.5 {
        fw = dMax(fw, 12.0)
        let fx1 = tx0 + fw
        let fr = dMin(14.0, fw * 0.5)
        canvas.drawPill(rect: DashRect(x: tx0 + 2.0, y: ty + 2.0, width: fw - 4.0, height: th - 4.0), fill: withAlpha(mixColor(mixColor(acc, rgba(5.0, 16.0, 24.0), 0.42), rgba(255.0, 255.0, 255.0), 0.18 + 0.30 * nm), 0.98), stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: fr)
        // 玻璃高光（沿液面顶部的细亮线）
        if fw > 36.0 {
            let path = DashPath()
            var i = 0
            while i <= 28 {
                let px = tx0 + 14.0 + (fw - 28.0) * toDouble(i) / 28.0
                let py = ty + 6.0 + dSin(px * 0.055 + t * 3.1) * 1.3
                if i == 0 {
                    path.moveTo(px, py)
                } else {
                    path.lineTo(px, py)
                }
                i = i + 1
            }
            canvas.strokePath(path: path, color: rgba(255.0, 255.0, 255.0, 0.82), lineWidth: 1.6, cap: DashLineCap.round, join: DashLineJoin.round)
        }
        // 浪尖发光头
        let crx = fx1 - 15.0
        let cry = ty + 16.0
        let cr = 6.0 + 2.2 * nm * (0.5 + 0.5 * dSin(t * 16.0))
        if nm > 0.02 {
            canvas.fillCircle(cx: crx, cy: cry, radius: cr + 5.0 + 3.0 * nm, color: withAlpha(acc, 0.30 * nm))
        }
        canvas.fillCircle(cx: crx, cy: cry, radius: cr, color: rgba(233.0, 255.0, 251.0))
        // 氮气时浪尖泡沫
        if nm > 0.05 {
            var i = 0
            while i < 14 {
                let ang = toDouble(i) * 0.45 + t * 2.2
                let rad = 10.0 + toDouble(i % 5) * 7.0 + 26.0 * nm * (0.4 + 0.6 * dSin(t * 5.0 + toDouble(i)))
                let px = crx + dCos(ang) * rad
                let py = cry + dSin(ang) * rad * 0.55
                let a = nm * dClamp(0.85 - rad * 0.011, 0.0, 1.0)
                if a > 0.01 {
                    canvas.fillCircle(cx: px, cy: py, radius: 1.4 + toDouble(i % 3) * 0.5, color: rgba(217.0, 255.0, 250.0, a))
                }
                i = i + 1
            }
        }
    }
}

// 潮位刻度 + 标签（动态映射 App 速度表满刻度）
private func tdTicks(canvas: DashCanvas, _ acc: DashColor, _ tx0: Double, _ tx1: Double, _ scaleMax: Double) {
    let tw = tx1 - tx0
    canvas.setFontDesign(design: DashFontDesign.mecha)
    var i = 0
    while i < 5 {
        let x = tx0 + tw * toDouble(i) / 4.0
        canvas.drawLine(x1: x, y1: 343.0, x2: x, y2: 351.0, color: withAlpha(acc, 0.42), width: 1.2, cap: DashLineCap.butt)
        i = i + 1
    }
    let m1 = roundInt(scaleMax * 0.25)
    let m2 = roundInt(scaleMax * 0.50)
    let m3 = roundInt(scaleMax * 0.75)
    let m4 = roundInt(scaleMax)
    canvas.drawText(text: "0", x: tx0, y: tdMid(372.0, 16.0), size: 16.0, weight: DashFontWeight.medium, color: rgba(111.0, 160.0, 172.0), align: DashTextAlign.center)
    canvas.drawText(text: "\(m1)", x: tx0 + tw * 0.25, y: tdMid(372.0, 16.0), size: 16.0, weight: DashFontWeight.medium, color: rgba(111.0, 160.0, 172.0), align: DashTextAlign.center)
    canvas.drawText(text: "\(m2)", x: tx0 + tw * 0.5, y: tdMid(372.0, 16.0), size: 16.0, weight: DashFontWeight.medium, color: rgba(111.0, 160.0, 172.0), align: DashTextAlign.center)
    canvas.drawText(text: "\(m3)", x: tx0 + tw * 0.75, y: tdMid(372.0, 16.0), size: 16.0, weight: DashFontWeight.medium, color: rgba(111.0, 160.0, 172.0), align: DashTextAlign.center)
    canvas.drawText(text: "\(m4) km/h", x: tx1, y: tdMid(372.0, 16.0), size: 16.0, weight: DashFontWeight.medium, color: rgba(111.0, 160.0, 172.0), align: DashTextAlign.center)
}

// 巨型细体速度数字（右对齐锚定；左右两侧分别是数据与液面）
private func tdNumeral(canvas: DashCanvas, _ s: TelemetrySnapshot, _ mode: Int, _ acc: DashColor, _ mx: Double, _ nm: Double) {
    let glyph = tdGlyph(s, mode)
    let lock = glyph == "P" || glyph == "H" || glyph == "R" || glyph == "N"
    let size = tdNumSize(glyph, mx)
    let ny = dLerp(250.0, 238.0, mx)
    let nx = 976.0
    let gw = tdNumWidth(glyph, size)
    let white = rgba(255.0, 255.0, 255.0)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: glyph, x: nx, y: tdMid(ny, size), size: size, weight: DashFontWeight.medium, color: acc, align: DashTextAlign.right, kern: -0.015 * size, glowColor: withAlpha(mixColor(acc, white, 0.35), 0.42 + 0.40 * nm))
    if !lock {
        canvas.drawText(text: "km/h", x: nx - gw - 22.0, y: tdMid(ny - 4.0, 26.0), size: 26.0, weight: DashFontWeight.medium, color: withAlpha(acc, 0.90), align: DashTextAlign.right, kern: 6.0)
    }
}

// 骑行态左栏：档位 + 5 行数据
private func tdRidingCol(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    mode: Int,
    accent: DashColor,
    gearName: String,
    gearRaw: Int,
    kw: Double,
    isRegen: Bool,
    alpha: Double
) {
    let xL = 52.0
    let xR = 412.0
    let soft = rgba(234.0, 250.0, 247.0)
    let cool = rgba(95.0, 147.0, 160.0)
    let red = rgba(255.0, 72.0, 88.0)
    let grn = rgba(127.0, 240.0, 200.0)
    let two = mode == 4 || mode == 0
    let low = ctx.battery.hasData && (ctx.battery.percent ?? 0.0) <= 15.0
    let pct = ctx.battery.hasData ? ctx.battery.percentText : "--"

    tdGearCodeDraw(canvas, xL, 86.0, mode, gearRaw, accent, alpha)
    canvas.setFontDesign(design: DashFontDesign.standard)
    if two {
        let w0 = mode == 4 ? "ZEEHO" : "HILL"
        let w1 = mode == 4 ? "SPORT" : "HOLD"
        canvas.drawText(text: w0, x: xL, y: tdMid(114.0, 32.0), size: 32.0, weight: DashFontWeight.medium, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 4.0)
        canvas.drawText(text: w1, x: xL, y: tdMid(148.0, 32.0), size: 32.0, weight: DashFontWeight.medium, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 4.0)
    } else {
        canvas.drawText(text: gearName, x: xL, y: tdMid(140.0, 54.0), size: 54.0, weight: DashFontWeight.medium, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 6.0)
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)

    let y0 = two ? 174.0 : 164.0
    let st = two ? 26.0 : 30.0
    let vs = two ? 16.0 : 19.0
    let cLow = low ? red : soft
    tdRow(canvas, xL, xR, y0, "BATTERY", pct, cLow, cool, vs, alpha)
    tdRow(canvas, xL, xR, y0 + st, "RANGE", tdRangeText(s), soft, cool, vs, alpha)
    tdRow(canvas, xL, xR, y0 + st * 2.0, "POWER", tdPowerText(kw), isRegen ? grn : accent, cool, vs, alpha)
    tdRow(canvas, xL, xR, y0 + st * 3.0, "VOLT", tdVoltText(ctx), soft, cool, vs, alpha)
    tdRow(canvas, xL, xR, y0 + st * 4.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", soft, cool, vs, alpha)
}

private func tdGearCodeDraw(canvas: DashCanvas, _ x: Double, _ y: Double, _ mode: Int, _ raw: Int, _ cool: DashColor, _ alpha: Double) {
    var code = "GEAR 0\(raw)"
    if mode == -2 { code = "GEAR P" }
    if mode == 0 { code = "GEAR H" }
    if mode == 5 { code = "GEAR N" }
    if mode == -1 { code = "GEAR R" }
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: code, x: x, y: tdMid(y, 16.0), size: 16.0, weight: DashFontWeight.bold, color: withAlpha(cool, alpha), align: DashTextAlign.left, kern: 3.0)
}

private func tdRow(canvas: DashCanvas, _ xL: Double, _ xR: Double, _ y: Double, _ label: String, _ value: String, _ valCol: DashColor, _ labCol: DashColor, _ vs: Double, _ alpha: Double) {
    canvas.drawText(text: label, x: xL, y: tdMid(y, 17.0), size: 17.0, weight: DashFontWeight.semibold, color: withAlpha(labCol, alpha), align: DashTextAlign.left, kern: 1.0)
    canvas.drawText(text: value, x: xR, y: tdMid(y, vs), size: vs, weight: DashFontWeight.semibold, color: withAlpha(valCol, alpha), align: DashTextAlign.right, monoDigits: true)
}

// 音乐态左紧凑条：电量% / 续航 km / 功率 / 电压 / 行程 / 时钟（档位）
private func tdMusicStrip(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    mode: Int,
    accent: DashColor,
    gearName: String,
    gearRaw: Int,
    kw: Double,
    isRegen: Bool,
    alpha: Double
) {
    let xl = 46.0
    let xr = 212.0
    let ice = rgba(238.0, 251.0, 248.0)
    let soft = rgba(234.0, 250.0, 247.0)
    let cool = rgba(111.0, 152.0, 160.0)
    let red = rgba(255.0, 72.0, 88.0)
    let grn = rgba(127.0, 240.0, 200.0)
    let two = mode == 4 || mode == 0
    let low = ctx.battery.hasData && (ctx.battery.percent ?? 0.0) <= 15.0
    let pct = ctx.battery.hasData ? ctx.battery.percentText : "--"
    let hair = rgba(120.0, 170.0, 180.0, 0.25 * alpha)

    canvas.setFontDesign(design: DashFontDesign.mecha)
    var code = "GEAR 0\(gearRaw)"
    if mode == -2 { code = "GEAR P" }
    if mode == 0 { code = "GEAR H" }
    if mode == 5 { code = "GEAR N" }
    if mode == -1 { code = "GEAR R" }
    canvas.drawText(text: code, x: xl, y: tdMid(58.0, 12.5), size: 12.5, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.5)
    canvas.drawText(text: gearName, x: xl, y: tdMid(81.0, two ? 13.0 : 17.0), size: two ? 13.0 : 17.0, weight: DashFontWeight.semibold, color: withAlpha(soft, alpha), align: DashTextAlign.left, kern: two ? 0.6 : 1.2)
    canvas.fillRect(rect: DashRect(x: xl, y: 92.0, width: xr - xl, height: 1.0), color: hair)
    canvas.drawText(text: "BATTERY", x: xl, y: tdMid(116.0, 12.0), size: 12.0, weight: DashFontWeight.semibold, color: withAlpha(cool, alpha), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: pct, x: xl - 2.0, y: tdMid(152.0, 36.0), size: 36.0, weight: DashFontWeight.semibold, color: withAlpha(low ? red : ice, alpha), align: DashTextAlign.left)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "续航 \(tdRangeText(s))", x: xl, y: tdMid(174.0, 13.0), size: 13.0, weight: DashFontWeight.medium, color: rgba(191.0, 224.0, 224.0, 0.95 * alpha), align: DashTextAlign.left, kern: 0.2)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.fillRect(rect: DashRect(x: xl, y: 188.0, width: xr - xl, height: 1.0), color: hair)
    canvas.drawText(text: "POWER", x: xl, y: tdMid(210.0, 12.0), size: 12.0, weight: DashFontWeight.semibold, color: withAlpha(cool, alpha), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: tdPowerText(kw), x: xl, y: tdMid(234.0, 21.0), size: 21.0, weight: DashFontWeight.semibold, color: withAlpha(isRegen ? grn : ice, alpha), align: DashTextAlign.left)
    canvas.drawText(text: "VOLT", x: xl, y: tdMid(258.0, 12.0), size: 12.0, weight: DashFontWeight.semibold, color: withAlpha(cool, alpha), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: tdVoltText(ctx), x: xl, y: tdMid(276.0, 14.0), size: 14.0, weight: DashFontWeight.semibold, color: rgba(214.0, 238.0, 236.0, 0.92 * alpha), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: "TRIP", x: xl, y: tdMid(300.0, 12.0), size: 12.0, weight: DashFontWeight.semibold, color: withAlpha(cool, alpha), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xl, y: tdMid(318.0, 14.0), size: 14.0, weight: DashFontWeight.semibold, color: rgba(214.0, 238.0, 236.0, 0.92 * alpha), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: snapshotClockText(s), x: xl, y: tdMid(440.0, 17.0), size: 17.0, weight: DashFontWeight.semibold, color: withAlpha(soft, alpha), align: DashTextAlign.left, monoDigits: true, kern: 1.5)
}

// 音乐态中栏歌词舞台（x 252..540，浮在液面上方）
private func tdMusicLyric(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    alpha: Double
) {
    let x0 = 252.0
    let x1 = 540.0
    let ice = rgba(238.0, 251.0, 248.0)
    tdCover(canvas, x0, 44.0, 72.0, accent, s.mediaHasArt, alpha)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "NOW PLAYING", x: x0 + 86.0, y: tdMid(60.0, 10.5), size: 10.5, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.5)
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let titleLine = strWrapLine(titleRaw, 20, 0)
    let artistLine = strWrapLine(s.mediaArtist, 22, 0)
    if strLen(titleLine) > 0 {
        canvas.drawText(text: titleLine, x: x0 + 86.0, y: tdMid(82.0, 16.0), size: 16.0, weight: DashFontWeight.bold, color: withAlpha(ice, alpha), align: DashTextAlign.left, kern: 0.3)
    }
    if strLen(artistLine) > 0 {
        canvas.drawText(text: artistLine, x: x0 + 86.0, y: tdMid(102.0, 11.5), size: 11.5, weight: DashFontWeight.medium, color: rgba(143.0, 182.0, 187.0, alpha), align: DashTextAlign.left, kern: 0.3)
    }
    let prev = ctx.fx.previousMediaTitle
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 36, 0), x: x0, y: tdMid(148.0, 13.5), size: 13.5, weight: DashFontWeight.medium, color: rgba(150.0, 185.0, 192.0, 0.62 * alpha), align: DashTextAlign.left, kern: 0.4)
    }
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let fade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.40, 0.0, 1.0))
    let dy = (1.0 - fade) * 12.0
    let la = alpha * (0.2 + 0.8 * fade)
    let line0 = strWrapLine(lyric, 19, 0)
    let line1 = strWrapLine(lyric, 19, 1)
    if strLen(line0) > 0 {
        canvas.drawText(text: line0, x: x0, y: tdMid(186.0 + dy, 28.0), size: 28.0, weight: DashFontWeight.medium, color: rgba(238.0, 251.0, 248.0, la), align: DashTextAlign.left, kern: 0.5, glowColor: withAlpha(accent, 0.35 * la))
    }
    if strLen(line1) > 0 {
        canvas.drawText(text: line1, x: x0, y: tdMid(222.0 + dy, 28.0), size: 28.0, weight: DashFontWeight.medium, color: rgba(238.0, 251.0, 248.0, la), align: DashTextAlign.left, kern: 0.5, glowColor: withAlpha(accent, 0.35 * la))
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.fillRect(rect: DashRect(x: x0, y: 246.0, width: x1 - x0, height: 2.0), color: rgba(120.0, 170.0, 180.0, 0.25 * alpha))
    if prog > 0.004 {
        canvas.fillRect(rect: DashRect(x: x0, y: 246.0, width: (x1 - x0) * prog, height: 2.0), color: withAlpha(accent, alpha))
    }
    canvas.drawText(text: tdFmtMMSS(s.mediaDurationSec * prog), x: x0, y: tdMid(264.0, 11.0), size: 11.0, weight: DashFontWeight.medium, color: rgba(111.0, 152.0, 160.0, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.6)
    canvas.drawText(text: tdFmtMMSS(s.mediaDurationSec), x: x1, y: tdMid(264.0, 11.0), size: 11.0, weight: DashFontWeight.medium, color: rgba(111.0, 152.0, 160.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6)
}

// SPORT 切档过场（1.15s：潮涌倒灌 → 满屏潮面 + 细体 ZEEHO SPORT → 退潮）
private func tdCinema(canvas: DashCanvas, _ s: Double) {
    let cA = rgba(255.0, 32.0, 62.0)
    let ink = rgba(5.0, 6.0, 8.0)
    let white = rgba(255.0, 255.0, 255.0)
    var level = -40.0
    if s < 0.42 {
        level = dLerp(530.0, -40.0, smoothstep(dClamp(s / 0.42, 0.0, 1.0)))
    } else if s < 0.78 {
        level = -40.0 + dSin(s * 14.0) * 4.0
    } else {
        level = dLerp(-40.0, 540.0, smoothstep(dClamp((s - 0.78) / 0.37, 0.0, 1.0)))
    }
    let amp = 14.0 + 12.0 * dSin(s * 9.0)
    // 水体
    let body = DashPath()
    body.moveTo(0.0, 480.0)
    body.lineTo(0.0, level + dSin(s * 8.0) * amp)
    var i = 1
    while i <= 64 {
        let x = toDouble(i) * 16.0
        let y = level + dSin(x * 0.012 + s * 8.0) * amp + dSin(x * 0.031 - s * 11.0) * amp * 0.4
        body.lineTo(x, y)
        i = i + 1
    }
    body.lineTo(1024.0, 480.0)
    body.close()
    canvas.fillPath(path: body, color: mixColor(cA, white, 0.05))
    // 深水暗部（下部 150px 压暗，模拟由浅到深）
    let deep = DashPath()
    deep.moveTo(0.0, 480.0)
    deep.lineTo(0.0, level + 150.0 + dSin(s * 8.0) * amp)
    var j = 1
    while j <= 64 {
        let x = toDouble(j) * 16.0
        let y = level + 150.0 + dSin(x * 0.012 + s * 8.0) * amp + dSin(x * 0.031 - s * 11.0) * amp * 0.4
        deep.lineTo(x, y)
        j = j + 1
    }
    deep.lineTo(1024.0, 480.0)
    deep.close()
    canvas.fillPath(path: deep, color: rgba(5.0, 6.0, 8.0, 0.34))
    // 浪峰白沫线
    let crest = DashPath()
    var k = 0
    while k <= 64 {
        let x = toDouble(k) * 16.0
        let y = level + dSin(x * 0.012 + s * 8.0) * amp + dSin(x * 0.031 - s * 11.0) * amp * 0.4
        if k == 0 {
            crest.moveTo(x, y)
        } else {
            crest.lineTo(x, y)
        }
        k = k + 1
    }
    canvas.strokePath(path: crest, color: rgba(255.0, 236.0, 232.0, 0.92), lineWidth: 2.6, cap: DashLineCap.round, join: DashLineJoin.round)
    let crest2 = DashPath()
    var k2 = 0
    while k2 <= 64 {
        let x = toDouble(k2) * 16.0
        let y = level + 14.0 + dSin(x * 0.012 + s * 8.0) * amp + dSin(x * 0.031 - s * 11.0) * amp * 0.4 + dSin(x * 0.02 + s * 6.0) * 5.0
        if k2 == 0 {
            crest2.moveTo(x, y)
        } else {
            crest2.lineTo(x, y)
        }
        k2 = k2 + 1
    }
    canvas.strokePath(path: crest2, color: rgba(255.0, 236.0, 232.0, 0.30), lineWidth: 1.4, cap: DashLineCap.butt, join: DashLineJoin.round)
    // 文字
    let ta = 1.0 - smoothstep(dClamp((s - 0.74) / 0.22, 0.0, 1.0))
    if ta > 0.01 {
        canvas.setFontDesign(design: DashFontDesign.standard)
        canvas.drawText(text: "ZEEHO", x: 512.0, y: tdMid(214.0, 126.0), size: 126.0, weight: DashFontWeight.medium, color: rgba(255.0, 255.0, 255.0, ta), align: DashTextAlign.center, kern: 24.0)
        canvas.drawText(text: "SPORT", x: 512.0, y: tdMid(330.0, 138.0), size: 138.0, weight: DashFontWeight.medium, color: rgba(255.0, 255.0, 255.0, ta), align: DashTextAlign.center, kern: 28.0)
        canvas.setFontDesign(design: DashFontDesign.mecha)
        canvas.drawText(text: "GEAR 04 · SURGE", x: 512.0, y: tdMid(396.0, 15.0), size: 15.0, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, 0.9 * ta), align: DashTextAlign.center, kern: 8.0)
    }
}

private func tdDigit(_ ch: String) -> Int {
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

private func tdSkyMode(_ clockStr: String, _ shift: Double) -> Int {
    if strLen(clockStr) < 5 { return 3 }
    let h = tdDigit(strCharAt(clockStr, 0)) * 10 + tdDigit(strCharAt(clockStr, 1))
    let m = tdDigit(strCharAt(clockStr, 3)) * 10 + tdDigit(strCharAt(clockStr, 4))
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

public func drawTideTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "tide", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let mode = tdMode(ctx)
    let isSport = mode == 4
    let accent = tdAccent(mode)
    let gearName = tdName(mode)
    let gearRaw = tdRaw(mode)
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
    let frac = dClamp(ctx.fx.speedFrac, 0.0, 1.0)
    let cool = rgba(95.0, 147.0, 160.0)
    let ink = rgba(5.0, 6.0, 8.0)

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(7.0, 21.0, 26.0))
    canvas.save()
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

    // 24h 天象深水背景（朝阳金粉 / 午间碧蓝 / 落日熔金 / 深夜月光银潮）
    let skyMode = tdSkyMode(snapshotClockText(s), ctx.fx.seasonSunShiftHours)
    let bgTop: DashColor
    let bgBot: DashColor
    if skyMode == 0 {
        bgTop = rgba(18.0, 24.0, 44.0)
        bgBot = mixColor(rgba(52.0, 32.0, 42.0), accent, 0.08)
    } else if skyMode == 1 {
        bgTop = rgba(6.0, 34.0, 56.0)
        bgBot = mixColor(rgba(10.0, 54.0, 74.0), accent, 0.08)
    } else if skyMode == 2 {
        bgTop = rgba(22.0, 12.0, 38.0)
        bgBot = mixColor(rgba(74.0, 26.0, 34.0), accent, 0.10)
    } else {
        bgTop = rgba(3.0, 9.0, 15.0)
        bgBot = mixColor(rgba(6.0, 22.0, 29.0), accent, 0.06)
    }
    canvas.fillLinearGradient(
        rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0),
        x1: 0.0, y1: 0.0, x2: 0.0, y2: 480.0,
        colors: [bgTop, bgBot],
        locations: [0.0, 1.0]
    )
    if skyMode == 3 {
        canvas.drawRadialGradient(cx: 540.0, cy: 96.0, radius: 64.0, colors: [rgba(186.0, 230.0, 253.0, 0.28), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
        canvas.fillCircle(cx: 540.0, cy: 96.0, radius: 19.0, color: rgba(230.0, 244.0, 255.0, 0.88))
        canvas.fillCircle(cx: 549.0, cy: 92.0, radius: 16.0, color: bgTop)
    } else {
        let sxPos = skyMode == 0 ? 340.0 : (skyMode == 1 ? 512.0 : 620.0)
        let syPos = skyMode == 1 ? 86.0 : 148.0
        let sunC = skyMode == 0 ? rgba(255.0, 188.0, 128.0) : (skyMode == 1 ? rgba(255.0, 246.0, 212.0) : rgba(255.0, 114.0, 68.0))
        canvas.drawRadialGradient(cx: sxPos, cy: syPos, radius: 132.0, colors: [withAlpha(sunC, 0.36), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
        canvas.fillCircle(cx: sxPos, cy: syPos, radius: skyMode == 2 ? 28.0 : 20.0, color: withAlpha(sunC, 0.86))
    }
    tdContours(canvas, t, accent, musicMix)

    // 顶栏（左侧在音乐态让位给紧凑条；右侧常驻）
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let hdrA = 1.0 - smoothstep(dClamp(musicMix / 0.45, 0.0, 1.0))
    canvas.drawText(text: "Wayne feat. Gemini Neon", x: 52.0, y: tdMid(64.0, 15.0), size: 15.0, weight: DashFontWeight.bold, color: withAlpha(cool, hdrA), align: DashTextAlign.left, kern: 1.6)
    canvas.drawText(text: "ZEEHO AE5i · \(snapshotClockText(s))", x: 972.0, y: tdMid(64.0, 15.0), size: 15.0, weight: DashFontWeight.bold, color: cool, align: DashTextAlign.right, kern: 2.0)

    // 液面管几何（音乐态左端收缩让位）
    let tx0 = dLerp(48.0, 252.0, musicMix)
    let tx1 = 976.0

    // 液面上方标签（右侧）
    let lockLab = tdLockLabel(mode)
    if lockLab != "" {
        canvas.setFontDesign(design: DashFontDesign.mecha)
        canvas.drawText(text: lockLab, x: 972.0, y: tdMid(288.0, 15.0), size: 15.0, weight: DashFontWeight.bold, color: cool, align: DashTextAlign.right, kern: 3.0)
    } else {
        canvas.setFontDesign(design: DashFontDesign.standard)
        canvas.drawText(text: "SPEED / 潮汐液面", x: 972.0, y: tdMid(288.0, 15.0), size: 15.0, weight: DashFontWeight.bold, color: cool, align: DashTextAlign.right, kern: 3.0)
    }

    // 巨速数字（右锚定）
    tdNumeral(canvas, s, mode, accent, musicMix, nm)

    // 骑行态左栏
    let aR = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aR > 0.01 {
        tdRidingCol(canvas, ctx, s, mode, accent, gearName, gearRaw, kw, isRegen, aR)
    }

    // 液面管 + 刻度
    tdTube(canvas, accent, tx0, tx1, frac, nm, t)
    tdTicks(canvas, accent, tx0, tx1, dMax(25.0, s.maxScaleKmh))

    // 音乐态：左紧凑条 + 中歌词舞台
    let aM = smoothstep(dClamp(musicMix / 0.7, 0.0, 1.0))
    if aM > 0.01 {
        tdMusicStrip(canvas, ctx, s, mode, accent, gearName, gearRaw, kw, isRegen, aM)
        tdMusicLyric(canvas, ctx, s, accent, aM)
    }

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.15 {
        tdCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

// 氮气入口：涌浪横扫 + 底部涌浪 + 浪尖泡沫扩散（零灯柱）
public func drawTideNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let mode = tdModeFromGear(ctx.s.vehicleGear)
    let acc = tdAccent(mode)
    let white = rgba(255.0, 255.0, 255.0)
    let nt = ctx.fx.effectTime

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

    // 5 条涌浪线横扫
    var k = 0
    while k < 5 {
        let yBase = 132.0 + toDouble(k) * 64.0
        let amp = 10.0 + 8.0 * dSin(toDouble(k) * 1.7)
        let phase = nt * 6.2 - toDouble(k) * 0.95
        let path = DashPath()
        var i = 0
        while i <= 64 {
            let x = toDouble(i) * 16.0
            let y = yBase + dSin(x * 0.018 + phase) * amp
            if i == 0 {
                path.moveTo(x, y)
            } else {
                path.lineTo(x, y)
            }
            i = i + 1
        }
        let col = k % 2 == 0 ? mixColor(acc, white, 0.55) : acc
        canvas.strokePath(path: path, color: withAlpha(col, 0.36 * nm * (1.0 - toDouble(k) * 0.1)), lineWidth: 2.0, cap: DashLineCap.round, join: DashLineJoin.round)
        k = k + 1
    }

    // 底部抬升涌浪
    let bh = (22.0 + 10.0 * dSin(nt * 7.0)) * nm
    let swell = DashPath()
    swell.moveTo(0.0, 480.0)
    var j = 0
    while j <= 64 {
        let x = toDouble(j) * 16.0
        let y = 480.0 - bh + dSin(x * 0.02 + nt * 5.5) * 8.0 * nm
        swell.lineTo(x, y)
        j = j + 1
    }
    swell.lineTo(1024.0, 480.0)
    swell.close()
    canvas.fillPath(path: swell, color: withAlpha(acc, 0.28 * nm))
    let crest = DashPath()
    var j2 = 0
    while j2 <= 64 {
        let x = toDouble(j2) * 16.0
        let y = 480.0 - bh + dSin(x * 0.02 + nt * 5.5) * 8.0 * nm
        if j2 == 0 {
            crest.moveTo(x, y)
        } else {
            crest.lineTo(x, y)
        }
        j2 = j2 + 1
    }
    canvas.strokePath(path: crest, color: rgba(217.0, 255.0, 250.0, 0.55 * nm), lineWidth: 1.6, cap: DashLineCap.round, join: DashLineJoin.round)

    // 浪尖泡沫扩散
    var m = 0
    while m < 26 {
        let px = tdFrac(tdHash(m + 5) + nt * (0.10 + 0.05 * tdHash(m + 9))) * 1024.0
        let py = 480.0 - bh * (0.25 + 0.6 * tdHash(m + 17)) + dSin(toDouble(m) * 3.1 + nt * 4.0) * bh * 0.25
        let a = nm * (0.25 + 0.45 * tdHash(m + 23))
        canvas.fillCircle(cx: px, cy: py, radius: 1.1 + tdHash(m + 31) * 1.8, color: rgba(217.0, 255.0, 250.0, a))
        m = m + 1
    }

    // 起爆闪白
    if nt >= 0.0 && nt < 0.16 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(233.0, 255.0, 251.0, (1.0 - nt / 0.16) * 0.30))
    }
    canvas.restore()
}
