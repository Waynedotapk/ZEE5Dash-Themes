// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// GRID v1.0 — Swiss Typographic Poster Cluster for ZEEHO AE5i (1024x480)
// no dial · giant right-anchored speed numeral · duotone overprint blocks · sliding swiss grid rules
// music stage (90% numeral stays right) · misregistered sport cinema · overprint-flood nitro

import Foundation

// @ninebot-theme
// id: grid
// name: GRID
// shortTag: GRID
// subtitle: 瑞士字体排印 · 巨型右锚速度字 · 双色套印块 · 错版过场 · 套印溢出氮气
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: typographic, swiss, gear, music
// entry: drawGridTheme
// nitroEntry: drawGridNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let grRad: Double = 0.017453292519943295
private let grTau: Double = 6.283185307179586
private let grPi: Double = 3.141592653589793

private let grPalette = DashThemePalette(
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

private func grModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func grMode(_ ctx: DashThemeContext) -> Int {
    return grModeFromGear(ctx.effectiveGear)
}

private func grAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func grName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func grRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func grLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func grLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func grLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func grMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func grMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func grFmtMMSS(_ totalSec: Double) -> String {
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



private func grPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func grPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func grSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func grSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func grDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func grRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func grTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func grQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func grQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func grHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func grSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        grPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                grPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            grPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func grSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        grQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            grQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func grBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func grBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        grQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            grQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            grQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}


private func grMid(_ baseline: Double, _ size: Double) -> Double {
    return baseline - size * 0.36
}

// ============================================================================
// GRID — 定格（瑞士字体排印 · 无表圈 · 主视觉与时速永远锚定右侧）
// ============================================================================

private func grHash(_ i: Int) -> Double {
    let v = dSin(toDouble(i) * 12.9898 + 4.1414) * 43758.5453
    return v - toDouble(floorInt(v))
}

private func grFrac(_ x: Double) -> Double {
    return x - toDouble(floorInt(x))
}

// 双色套印的第二色（第一色由 7 档 accent 提供）
private func grDuo2(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(200.0, 210.0, 224.0) }
    if mode == 0 || mode == 5 { return rgba(160.0, 225.0, 255.0) }
    if mode == -1 { return rgba(255.0, 195.0, 120.0) }
    if mode == 1 { return rgba(208.0, 216.0, 228.0) }
    if mode == 2 { return rgba(150.0, 240.0, 220.0) }
    if mode == 4 { return rgba(255.0, 190.0, 30.0) }
    return rgba(28.0, 160.0, 190.0)
}

private func grTwoLine(_ mode: Int) -> Bool {
    return mode == 4 || mode == 0
}

private func grGearCode(_ mode: Int, _ raw: Int) -> String {
    if mode == -2 { return "GEAR P" }
    if mode == 0 { return "GEAR H" }
    if mode == 5 { return "GEAR N" }
    if mode == -1 { return "GEAR R" }
    return "GEAR 0\(raw)"
}

private func grLockLabel(_ mode: Int) -> String {
    if mode == -2 { return "PARK · LOCKED" }
    if mode == 0 { return "HILL HOLD" }
    if mode == -1 { return "REVERSE" }
    if mode == 5 { return "NEUTRAL" }
    return ""
}

private func grGlyph(_ s: TelemetrySnapshot, _ mode: Int) -> String {
    let l = grLetter(mode)
    if l != "" { return l }
    return dashboardSpeedText(s)
}

private func grWord(_ mode: Int, _ which: Int) -> String {
    if mode == 4 { return which == 0 ? "ZEEHO" : "SPORT" }
    if mode == 0 { return which == 0 ? "HILL" : "HOLD" }
    return grName(mode)
}

private func grRangeText(_ s: TelemetrySnapshot) -> String {
    if let rk = s.vehicleRangeKm { return "\(fmt0(rk)) km" }
    return "-- km"
}

private func grVoltText(_ ctx: DashThemeContext) -> String {
    if let vt = ctx.battery.voltageText { return vt }
    return "--"
}

private func grPowerText(_ kw: Double) -> String {
    let a = dAbs(kw)
    let num = a >= 10.0 ? fmt0(a) : fmt1(a)
    if kw < -0.03 { return "-\(num) kW" }
    return "\(num) kW"
}

private func grCross(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x - r, y1: y, x2: x + r, y2: y, color: color, width: w, cap: DashLineCap.butt)
    canvas.drawLine(x1: x, y1: y - r, x2: x, y2: y + r, color: color, width: w, cap: DashLineCap.butt)
}

// 封面（宿主动态专辑封面 / 套印双色占位卡）
private func grCover(canvas: DashCanvas, _ x: Double, _ y: Double, _ sz: Double, _ acc: DashColor, _ acc2: DashColor, _ hasArt: Bool, _ alpha: Double) {
    if hasArt {
        canvas.drawImage(name: "__media_album_art", cx: x + sz * 0.5, cy: y + sz * 0.5, width: sz, height: sz, alpha: alpha)
        return
    }
    let paper = rgba(244.0, 241.0, 234.0, alpha)
    let ink = rgba(5.0, 6.0, 8.0, alpha)
    canvas.fillRect(rect: DashRect(x: x, y: y, width: sz, height: sz), color: rgba(16.0, 19.0, 26.0, alpha))
    canvas.fillRect(rect: DashRect(x: x, y: y, width: sz * 0.5, height: sz), color: withAlpha(acc, alpha))
    canvas.fillRect(rect: DashRect(x: x + sz * 0.5, y: y, width: sz * 0.5, height: sz), color: withAlpha(acc2, alpha))
    canvas.fillCircle(cx: x + sz * 0.5, cy: y + sz * 0.5, radius: sz * 0.24, color: ink)
    canvas.fillCircle(cx: x + sz * 0.5, cy: y + sz * 0.5, radius: sz * 0.15, color: paper)
    canvas.fillCircle(cx: x + sz * 0.5, cy: y + sz * 0.5, radius: sz * 0.045, color: ink)
    let bc = rgba(255.0, 255.0, 255.0, 0.16 * alpha)
    canvas.drawLine(x1: x, y1: y, x2: x + sz, y2: y, color: bc, width: 1.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: x, y1: y + sz, x2: x + sz, y2: y + sz, color: bc, width: 1.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: x, y1: y, x2: x, y2: y + sz, color: bc, width: 1.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: x + sz, y1: y, x2: x + sz, y2: y + sz, color: bc, width: 1.0, cap: DashLineCap.butt)
}

// 五根可滑动网格竖线（骑行态：左数据栏 / 右主视觉；音乐态：左紧凑条 / 中歌词 / 右数字）
private func grRules(canvas: DashCanvas, _ mx: Double) {
    let c = rgba(36.0, 39.0, 45.0)
    canvas.fillRect(rect: DashRect(x: 32.0, y: 26.0, width: 1.0, height: 428.0), color: c)
    canvas.fillRect(rect: DashRect(x: dLerp(280.0, 228.0, mx), y: 26.0, width: 1.0, height: 428.0), color: c)
    canvas.fillRect(rect: DashRect(x: dLerp(412.0, 560.0, mx), y: 26.0, width: 1.0, height: 428.0), color: c)
    canvas.fillRect(rect: DashRect(x: dLerp(724.0, 580.0, mx), y: 26.0, width: 1.0, height: 428.0), color: c)
    canvas.fillRect(rect: DashRect(x: 992.0, y: 26.0, width: 1.0, height: 428.0), color: c)
    canvas.fillRect(rect: DashRect(x: 32.0, y: 26.0, width: 961.0, height: 1.0), color: c)
    canvas.fillRect(rect: DashRect(x: 32.0, y: 454.0, width: 961.0, height: 1.0), color: c)
}

// 双色套印块 + 重叠区
private func grBlocks(canvas: DashCanvas, _ mx: Double, _ t: Double, _ nm: Double, _ acc: DashColor, _ acc2: DashColor) {
    let ink = rgba(5.0, 6.0, 8.0)
    let white = rgba(255.0, 255.0, 255.0)
    let c1 = mixColor(mixColor(acc, ink, 0.08), white, 0.30 * nm)
    let c2 = mixColor(mixColor(acc2, ink, 0.08), white, 0.20 * nm)
    let b1x = dLerp(538.0, 606.0, mx) + dSin(t * 0.9) * 5.0 + nm * 10.0 * dSin(t * 6.0)
    let b1y = dLerp(128.0, 152.0, mx) + dCos(t * 0.7) * 4.0
    let b1w = dLerp(150.0, 118.0, mx)
    let b1h = dLerp(270.0, 212.0, mx)
    let b2x = dLerp(462.0, 584.0, mx) + dSin(t * 1.1 + 1.2) * 5.0 - nm * 8.0
    let b2y = dLerp(164.0, 182.0, mx) + dSin(t * 0.8 + 0.5) * 4.0
    let b2w = dLerp(160.0, 118.0, mx)
    let b2h = dLerp(250.0, 194.0, mx)
    canvas.fillRect(rect: DashRect(x: b1x, y: b1y, width: b1w, height: b1h), color: c1)
    canvas.fillRect(rect: DashRect(x: b2x, y: b2y, width: b2w, height: b2h), color: c2)
    let ix = dMax(b1x, b2x)
    let iy = dMax(b1y, b2y)
    let ir = dMin(b1x + b1w, b2x + b2w)
    let ib = dMin(b1y + b1h, b2y + b2h)
    if ir > ix && ib > iy {
        canvas.fillRect(rect: DashRect(x: ix, y: iy, width: ir - ix, height: ib - iy), color: mixColor(acc, acc2, 0.5))
    }
}

// 巨型速度数字（右对齐锚定 · 骑行 100% / 音乐态 90%）
private func grNumeral(canvas: DashCanvas, _ s: TelemetrySnapshot, _ mode: Int, _ accent: DashColor, _ mx: Double, _ t: Double, _ nm: Double) {
    let glyph = grGlyph(s, mode)
    let lock = glyph == "P" || glyph == "H" || glyph == "R" || glyph == "N"
    var size = 340.0
    if strLen(glyph) >= 3 {
        size = 236.0
    } else if lock {
        size = 356.0
    }
    size = size * dLerp(1.0, 0.9, mx)
    let ny = dLerp(406.0, 397.0, mx)
    let nx = 986.0 + dSin(t * 72.0) * 2.2 * nm
    let label = grLockLabel(mode)
    let paper = rgba(244.0, 241.0, 234.0)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    if label != "" {
        canvas.drawText(text: label, x: 980.0, y: grMid(dLerp(110.0, 104.0, mx), 20.0), size: 20.0, weight: DashFontWeight.bold, color: accent, align: DashTextAlign.right, kern: 8.0)
    } else {
        canvas.drawText(text: "KM/H", x: 980.0, y: grMid(dLerp(110.0, 104.0, mx), 20.0), size: 20.0, weight: DashFontWeight.bold, color: accent, align: DashTextAlign.right, kern: 8.0)
    }
    canvas.drawText(text: glyph, x: nx, y: grMid(ny, size), size: size, weight: DashFontWeight.heavy, color: accent, align: DashTextAlign.right, kern: -0.03 * size, glowColor: withAlpha(accent, 0.45 + 0.30 * nm))
}

private func grRow(canvas: DashCanvas, _ x0: Double, _ x1: Double, _ y: Double, _ label: String, _ value: String, _ valCol: DashColor, _ alpha: Double) {
    canvas.drawText(text: label, x: x0, y: grMid(y, 17.0), size: 17.0, weight: DashFontWeight.bold, color: rgba(125.0, 131.0, 140.0, alpha), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: value, x: x1, y: grMid(y, 21.0), size: 21.0, weight: DashFontWeight.bold, color: withAlpha(valCol, alpha), align: DashTextAlign.right, monoDigits: true)
}

// 骑行态左栏：档位大字 + 5 行数据
private func grRidingLeft(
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
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let x0 = 44.0
    let x1 = 380.0
    let two = grTwoLine(mode)
    let paper = rgba(244.0, 241.0, 234.0)
    let red = rgba(255.0, 72.0, 88.0)
    let grn = rgba(70.0, 238.0, 158.0)
    let lineC = rgba(36.0, 39.0, 45.0, alpha)
    canvas.drawText(text: grGearCode(mode, gearRaw), x: x0, y: grMid(118.0, 18.0), size: 18.0, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 4.0)
    if two {
        canvas.drawText(text: grWord(mode, 0), x: x0 - 2.0, y: grMid(164.0, 56.0), size: 56.0, weight: DashFontWeight.heavy, color: withAlpha(accent, alpha), align: DashTextAlign.left)
        canvas.drawText(text: grWord(mode, 1), x: x0 - 2.0, y: grMid(228.0, 56.0), size: 56.0, weight: DashFontWeight.heavy, color: withAlpha(accent, alpha), align: DashTextAlign.left)
    } else {
        let gl = strLen(gearName)
        let ns = gl >= 7 ? 58.0 : 72.0
        canvas.drawText(text: gearName, x: x0 - 2.0, y: grMid(190.0, ns), size: ns, weight: DashFontWeight.heavy, color: withAlpha(accent, alpha), align: DashTextAlign.left)
    }
    let dy = two ? 252.0 : 216.0
    canvas.fillRect(rect: DashRect(x: x0, y: dy, width: x1 - x0, height: 1.0), color: lineC)
    let low = ctx.battery.hasData && (ctx.battery.percent ?? 0.0) <= 15.0
    let pct = ctx.battery.hasData ? ctx.battery.percentText : "--"
    let y0 = two ? 288.0 : 252.0
    let st = two ? 35.0 : 40.0
    grRow(canvas, x0, x1, y0, "BATTERY", pct, low ? red : paper, alpha)
    grRow(canvas, x0, x1, y0 + st, "RANGE", grRangeText(s), paper, alpha)
    grRow(canvas, x0, x1, y0 + st * 2.0, "POWER", grPowerText(kw), isRegen ? grn : paper, alpha)
    grRow(canvas, x0, x1, y0 + st * 3.0, "VOLT", grVoltText(ctx), paper, alpha)
    grRow(canvas, x0, x1, y0 + st * 4.0, "TRIP", "\(fmt1(s.displayedTripDistanceKm)) km", paper, alpha)
}

// 音乐态左紧凑条：电量% / 续航 km / 功率 / 电压 / 行程 / 时钟（档位）
private func grMusicStrip(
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
    canvas.setFontDesign(design: DashFontDesign.mecha)
    let xl = 46.0
    let xr = 212.0
    let paper = rgba(244.0, 241.0, 234.0)
    let red = rgba(255.0, 72.0, 88.0)
    let grn = rgba(70.0, 238.0, 158.0)
    let mut = rgba(125.0, 131.0, 140.0)
    let two = grTwoLine(mode)
    let low = ctx.battery.hasData && (ctx.battery.percent ?? 0.0) <= 15.0
    let pct = ctx.battery.hasData ? ctx.battery.percentText : "--"

    canvas.drawText(text: grGearCode(mode, gearRaw), x: xl, y: grMid(54.0, 12.5), size: 12.5, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.5)
    canvas.drawText(text: gearName, x: xl, y: grMid(79.0, two ? 13.5 : 18.0), size: two ? 13.5 : 18.0, weight: DashFontWeight.heavy, color: withAlpha(paper, alpha), align: DashTextAlign.left, kern: two ? 0.4 : 0.0)
    canvas.fillRect(rect: DashRect(x: xl, y: 92.0, width: xr - xl, height: 1.0), color: rgba(36.0, 39.0, 45.0, alpha))

    canvas.drawText(text: "BATTERY", x: xl, y: grMid(114.0, 12.0), size: 12.0, weight: DashFontWeight.bold, color: withAlpha(mut, alpha), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: pct, x: xl - 2.0, y: grMid(152.0, 38.0), size: 38.0, weight: DashFontWeight.bold, color: withAlpha(low ? red : paper, alpha), align: DashTextAlign.left)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "续航 \(grRangeText(s))", x: xl, y: grMid(174.0, 13.0), size: 13.0, weight: DashFontWeight.semibold, color: rgba(186.0, 200.0, 220.0, 0.92 * alpha), align: DashTextAlign.left)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.fillRect(rect: DashRect(x: xl, y: 188.0, width: xr - xl, height: 1.0), color: rgba(36.0, 39.0, 45.0, alpha))

    canvas.drawText(text: "POWER", x: xl, y: grMid(208.0, 12.0), size: 12.0, weight: DashFontWeight.bold, color: withAlpha(mut, alpha), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: grPowerText(kw), x: xl, y: grMid(232.0, 21.0), size: 21.0, weight: DashFontWeight.bold, color: withAlpha(isRegen ? grn : paper, alpha), align: DashTextAlign.left)
    canvas.drawText(text: "VOLT", x: xl, y: grMid(256.0, 12.0), size: 12.0, weight: DashFontWeight.bold, color: withAlpha(mut, alpha), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: grVoltText(ctx), x: xl, y: grMid(274.0, 14.0), size: 14.0, weight: DashFontWeight.bold, color: rgba(226.0, 232.0, 242.0, 0.92 * alpha), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: "TRIP", x: xl, y: grMid(298.0, 12.0), size: 12.0, weight: DashFontWeight.bold, color: withAlpha(mut, alpha), align: DashTextAlign.left, kern: 2.0)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xl, y: grMid(316.0, 14.0), size: 14.0, weight: DashFontWeight.bold, color: rgba(226.0, 232.0, 242.0, 0.92 * alpha), align: DashTextAlign.left, monoDigits: true)
    canvas.drawText(text: snapshotClockText(s), x: xl, y: grMid(440.0, 18.0), size: 18.0, weight: DashFontWeight.bold, color: withAlpha(paper, alpha), align: DashTextAlign.left, monoDigits: true, kern: 1.5)
}

// 音乐态中栏歌词舞台（x 252..540）
private func grMusicLyric(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    acc2: DashColor,
    alpha: Double
) {
    let lx0 = 252.0
    let lx1 = 540.0
    grCover(canvas, lx0, 44.0, 84.0, accent, acc2, s.mediaHasArt, alpha)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "NOW PLAYING", x: lx0 + 100.0, y: grMid(62.0, 10.5), size: 10.5, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.left, kern: 2.5)
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let titleLine = strWrapLine(titleRaw, 20, 0)
    let artistLine = strWrapLine(s.mediaArtist, 26, 0)
    if strLen(titleLine) > 0 {
        canvas.drawText(text: titleLine, x: lx0 + 100.0, y: grMid(84.0, 16.5), size: 16.5, weight: DashFontWeight.bold, color: rgba(244.0, 241.0, 234.0, alpha), align: DashTextAlign.left, kern: 0.3)
    }
    if strLen(artistLine) > 0 {
        canvas.drawText(text: artistLine, x: lx0 + 100.0, y: grMid(104.0, 11.5), size: 11.5, weight: DashFontWeight.medium, color: rgba(150.0, 156.0, 168.0, 0.95 * alpha), align: DashTextAlign.left, kern: 0.3)
    }
    let prev = ctx.fx.previousMediaTitle
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 36, 0), x: lx0, y: grMid(162.0, 13.5), size: 13.5, weight: DashFontWeight.medium, color: rgba(150.0, 163.0, 182.0, 0.55 * alpha), align: DashTextAlign.left, kern: 0.4)
    }
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let fade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.40, 0.0, 1.0))
    let dy = (1.0 - fade) * 12.0
    let la = alpha * (0.2 + 0.8 * fade)
    let line0 = strWrapLine(lyric, 17, 0)
    let line1 = strWrapLine(lyric, 17, 1)
    if strLen(line0) > 0 {
        canvas.drawText(text: line0, x: lx0, y: grMid(208.0 + dy, 30.0), size: 30.0, weight: DashFontWeight.bold, color: rgba(244.0, 241.0, 234.0, la), align: DashTextAlign.left, kern: 0.5, glowColor: withAlpha(accent, 0.35 * la))
    }
    if strLen(line1) > 0 {
        canvas.drawText(text: line1, x: lx0, y: grMid(246.0 + dy, 30.0), size: 30.0, weight: DashFontWeight.bold, color: rgba(244.0, 241.0, 234.0, la), align: DashTextAlign.left, kern: 0.5, glowColor: withAlpha(accent, 0.35 * la))
    }
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.fillRect(rect: DashRect(x: lx0, y: 262.0, width: 58.0 * fade, height: 3.0), color: withAlpha(accent, alpha))
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.fillRect(rect: DashRect(x: lx0, y: 281.0, width: lx1 - lx0, height: 2.0), color: rgba(38.0, 42.0, 48.0, alpha))
    if prog > 0.004 {
        canvas.fillRect(rect: DashRect(x: lx0, y: 281.0, width: (lx1 - lx0) * prog, height: 2.0), color: withAlpha(accent, alpha))
    }
    canvas.drawText(text: grFmtMMSS(s.mediaDurationSec * prog), x: lx0, y: grMid(299.0, 11.0), size: 11.0, weight: DashFontWeight.semibold, color: rgba(139.0, 145.0, 154.0, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.6)
    canvas.drawText(text: grFmtMMSS(s.mediaDurationSec), x: lx1, y: grMid(299.0, 11.0), size: 11.0, weight: DashFontWeight.semibold, color: rgba(139.0, 145.0, 154.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6)
}

// SPORT 切档过场（1.20s：双色板合拢 → 套印错版 ZEEHO SPORT → 色板滑开）
private func grCinema(canvas: DashCanvas, _ s: Double) {
    let cA = rgba(255.0, 32.0, 62.0)
    let cB = rgba(255.0, 190.0, 30.0)
    let ink = rgba(5.0, 6.0, 8.0)
    let ppr = rgba(244.0, 241.0, 234.0)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    if s < 0.3 {
        let p1 = smoothstep(dClamp(s / 0.3, 0.0, 1.0))
        let w = 512.0 * p1
        canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: w, height: 480.0), color: cA)
        canvas.fillRect(rect: DashRect(x: 1024.0 - w, y: 0.0, width: w, height: 480.0), color: cB)
        canvas.fillRect(rect: DashRect(x: 511.5, y: 0.0, width: 1.5, height: 480.0), color: rgba(244.0, 241.0, 234.0, 0.9 * p1))
    } else if s < 0.78 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: 0.0, width: 512.0, height: 480.0), color: cA)
        canvas.fillRect(rect: DashRect(x: 512.0, y: 0.0, width: 512.0, height: 480.0), color: cB)
        let pp = (s - 0.3) / 0.48
        let conv = smoothstep(dClamp(pp / 0.8, 0.0, 1.0))
        let amp = dLerp(34.0, 0.0, conv)
        let jit = dSin(s * 58.0) * amp * 0.25
        let sc = dLerp(1.06, 1.0, smoothstep(dClamp(pp / 0.5, 0.0, 1.0)))
        let ghostA = 0.9 * (1.0 - conv * 0.85)
        let off = dLerp(150.0, 24.0, conv)
        canvas.save()
        canvas.translate(dx: 512.0, dy: 260.0)
        canvas.scale(sx: sc, sy: sc)
        canvas.translate(dx: -512.0, dy: -260.0)
        canvas.drawText(text: "ZEEHO", x: 512.0 + amp + jit, y: grMid(232.0, 150.0), size: 150.0, weight: DashFontWeight.heavy, color: withAlpha(ppr, ghostA), align: DashTextAlign.center)
        canvas.drawText(text: "SPORT", x: 512.0 - amp + jit, y: grMid(392.0, 190.0), size: 190.0, weight: DashFontWeight.heavy, color: withAlpha(ppr, ghostA), align: DashTextAlign.center)
        canvas.drawText(text: "ZEEHO", x: 512.0, y: grMid(232.0, 150.0), size: 150.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.center)
        canvas.drawText(text: "SPORT", x: 512.0, y: grMid(392.0, 190.0), size: 190.0, weight: DashFontWeight.heavy, color: ink, align: DashTextAlign.center)
        canvas.restore()
        grCross(canvas, 512.0 - 170.0 - off, 92.0, 9.0, ink, 2.0)
        grCross(canvas, 512.0 + 170.0 + off, 92.0, 9.0, ink, 2.0)
        grCross(canvas, 512.0 - 170.0 - off, 432.0, 9.0, ink, 2.0)
        grCross(canvas, 512.0 + 170.0 + off, 432.0, 9.0, ink, 2.0)
        canvas.drawText(text: "GEAR 04 · ZEEHO SPORT", x: 512.0, y: grMid(424.0, 15.0), size: 15.0, weight: DashFontWeight.bold, color: ink, align: DashTextAlign.center, kern: 6.0)
    } else {
        let p3 = smoothstep(dClamp((s - 0.78) / 0.42, 0.0, 1.0))
        canvas.fillRect(rect: DashRect(x: -512.0 * p3, y: 0.0, width: 512.0, height: 480.0), color: cA)
        canvas.fillRect(rect: DashRect(x: 512.0 + 512.0 * p3, y: 0.0, width: 512.0, height: 480.0), color: cB)
        let ta = 1.0 - p3
        canvas.drawText(text: "ZEEHO", x: 512.0, y: grMid(232.0, 150.0), size: 150.0, weight: DashFontWeight.heavy, color: withAlpha(ppr, ta), align: DashTextAlign.center)
        canvas.drawText(text: "SPORT", x: 512.0, y: grMid(392.0, 190.0), size: 190.0, weight: DashFontWeight.heavy, color: withAlpha(ppr, ta), align: DashTextAlign.center)
    }
}

public func drawGridTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "grid", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let mode = grMode(ctx)
    let isSport = mode == 4
    let accent = grAccent(mode)
    let acc2 = grDuo2(mode)
    let gearName = grName(mode)
    let gearRaw = grRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(244.0, 241.0, 234.0))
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

    grRules(canvas, musicMix)
    grBlocks(canvas, musicMix, t, nm, accent, acc2)
    grCross(canvas, 428.0, 86.0, 7.0, rgba(244.0, 241.0, 234.0, 0.45 + 0.4 * nm), 1.2)

    let hdrA = 1.0 - smoothstep(dClamp(musicMix / 0.45, 0.0, 1.0))
    canvas.drawText(text: "MUSE / FORM 02", x: 48.0, y: grMid(58.0, 15.0), size: 15.0, weight: DashFontWeight.bold, color: rgba(139.0, 145.0, 154.0, hdrA), align: DashTextAlign.left, kern: 3.0)
    canvas.drawText(text: "ZEEHO AE5i · \(snapshotClockText(s))", x: 968.0, y: grMid(58.0, 15.0), size: 15.0, weight: DashFontWeight.bold, color: rgba(139.0, 145.0, 154.0), align: DashTextAlign.right, kern: 2.0)

    grNumeral(canvas, s, mode, accent, musicMix, t, nm)

    let aR = 1.0 - smoothstep(dClamp(musicMix / 0.55, 0.0, 1.0))
    if aR > 0.01 {
        grRidingLeft(canvas, ctx, s, mode, accent, gearName, gearRaw, kw, isRegen, aR)
    }
    let aM = smoothstep(dClamp(musicMix / 0.7, 0.0, 1.0))
    if aM > 0.01 {
        grMusicStrip(canvas, ctx, s, mode, accent, gearName, gearRaw, kw, isRegen, aM)
        grMusicLyric(canvas, ctx, s, accent, acc2, aM)
    }

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.2 {
        grCinema(canvas, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}

// 氮气入口：套印色带溢出 + 右区速度发丝线 + 四角套准十字（零灯柱）
public func drawGridNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let nm = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if nm <= 0.01 { return }
    let sp = ctx.screen
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let mode = grModeFromGear(ctx.s.vehicleGear)
    let acc = grAccent(mode)
    let acc2 = grDuo2(mode)
    let nt = ctx.fx.effectTime
    let paper = rgba(244.0, 241.0, 234.0)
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

    // 两组速度发丝线（避开巨型数字主体，仅在右区上下横带）
    var b = 0
    while b < 2 {
        let isTop = b == 0
        let yA = isTop ? 124.0 : 412.0
        let yB = isTop ? 168.0 : 448.0
        let n = isTop ? 9 : 7
        var i = 0
        while i < n {
            let id = b * 20 + i
            let ph = grFrac(nt * (1.5 + grHash(id + 3) * 1.2) + grHash(id))
            let len = 110.0 + 220.0 * grHash(id + 7)
            let x = 1000.0 - ph * (600.0 + len)
            let y = yA + (yB - yA) * grHash(id + 11)
            let a = nm * 0.8 * dSin(pi * ph)
            if a > 0.01 {
                let col = i % 3 == 0 ? withAlpha(paper, a) : (i % 3 == 1 ? withAlpha(acc, a) : withAlpha(acc2, a))
                let lh = i % 4 == 0 ? 4.0 : 2.0
                canvas.fillRect(rect: DashRect(x: x, y: y, width: len, height: lh), color: col)
            }
            i = i + 1
        }
        b = b + 1
    }

    // 上下边缘套印色带溢出
    canvas.fillRect(rect: DashRect(x: 32.0, y: 8.0, width: 360.0 * nm, height: 8.0), color: withAlpha(acc, 0.95 * nm))
    canvas.fillRect(rect: DashRect(x: 992.0 - 260.0 * nm, y: 8.0, width: 260.0 * nm, height: 8.0), color: withAlpha(acc2, 0.9 * nm))
    canvas.fillRect(rect: DashRect(x: 32.0, y: 458.0, width: 960.0 * nm, height: 7.0), color: withAlpha(acc, 0.95 * nm))
    canvas.fillRect(rect: DashRect(x: 992.0 - 720.0 * nm, y: 468.0, width: 720.0 * nm, height: 6.0), color: withAlpha(acc2, 0.9 * nm))

    // 四角套准十字
    let cr = 8.0 + 7.0 * nm
    let ca = 0.75 * nm
    grCross(canvas, 32.0, 26.0, cr, rgba(244.0, 241.0, 234.0, ca), 1.6)
    grCross(canvas, 992.0, 26.0, cr, rgba(244.0, 241.0, 234.0, ca), 1.6)
    grCross(canvas, 32.0, 454.0, cr, rgba(244.0, 241.0, 234.0, ca), 1.6)
    grCross(canvas, 992.0, 454.0, cr, rgba(244.0, 241.0, 234.0, ca), 1.6)

    // 起爆闪白
    if nt >= 0.0 && nt < 0.14 {
        canvas.fillRect(rect: DashRect(x: 0.0, y: -70.0, width: 1024.0, height: 620.0), color: rgba(244.0, 241.0, 234.0, (1.0 - nt / 0.14) * 0.32))
    }
    canvas.restore()
}
