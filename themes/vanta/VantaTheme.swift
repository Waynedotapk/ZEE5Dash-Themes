// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// VANTA v1.0 — Machined Chronograph Cluster for ZEEHO AE5i (1024x480)
// 300-deg sweep dial · 96-seg brushed bezel with three clamp lugs · floating diamond cursor
// bottom NITRO tank arc · lean horizon · music stage (400px dial) · sport cinema · non-pillar nitro

import Foundation

// @ninebot-theme
// id: vanta
// name: VANTA
// shortTag: VANTA
// subtitle: 黑钢计时码表 · 三爪卡钳 · 300° 全景扫角 · 激光开缝过场 · 无柱氮气
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: mechanical, racing, gear, music
// entry: drawVantaTheme
// nitroEntry: drawVantaNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let vaRad: Double = 0.017453292519943295
private let vaTau: Double = 6.283185307179586
private let vaPi: Double = 3.141592653589793

private let vaPalette = DashThemePalette(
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

private func vaModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func vaMode(_ ctx: DashThemeContext) -> Int {
    return vaModeFromGear(ctx.effectiveGear)
}

private func vaAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func vaName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func vaRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func vaLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func vaLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func vaLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func vaMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func vaMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func vaFmtMMSS(_ totalSec: Double) -> String {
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



private func vaPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func vaPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func vaSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func vaSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func vaDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func vaRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func vaTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func vaQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func vaQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func vaHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func vaSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        vaPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                vaPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            vaPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func vaSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        vaQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            vaQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func vaBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func vaBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        vaQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            vaQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            vaQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}


// MARK: - 音乐舞台（三区之左：封面 + 歌名 + 大字蓝牙歌词）

private func vaMedia(
    canvas: DashCanvas,
    work: DashRect,
    sx: Double,
    sy: Double,
    u: Double,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    alpha: Double,
    t: Double
) {
    let x0 = work.minX + 22.0 * sx - (1.0 - alpha) * 26.0 * sx
    let stageW = 386.0 * sx
    let y0 = work.minY
    let noCol = rgba(0.0, 0.0, 0.0, 0.0)

    canvas.drawText(text: "NOW PLAYING", x: x0, y: y0 + 52.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: withAlpha(accent, 0.95 * alpha), align: DashTextAlign.left, kern: 2.4 * u)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "蓝牙歌词", x: x0 + 106.0 * sx, y: y0 + 52.0 * sy, size: 10.0 * u, weight: DashFontWeight.medium, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.left, kern: 1.0 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)

    var ei = 0
    while ei < 5 {
        let eh = 4.0 + 11.0 * dAbs(dSin(t * 3.2 + toDouble(ei) * 1.35))
        vaPill(canvas, x0 + (352.0 + toDouble(ei) * 7.0) * sx, y0 + (60.0 - eh) * sy, 3.0 * sx, eh * sy, 1.5 * sx, withAlpha(accent, 0.85 * alpha))
        ei = ei + 1
    }

    // 封面（宿主动态专辑封面 / 占位卡）
    let ax = x0
    let ay = y0 + 74.0 * sy
    let asz = 116.0 * u
    if s.mediaHasArt {
        canvas.drawImage(name: "__media_album_art", cx: ax + asz * 0.5, cy: ay + asz * 0.5, width: asz, height: asz, alpha: alpha)
    } else {
        canvas.drawSolidCard(rect: DashRect(x: ax, y: ay, width: asz, height: asz), fill: rgba(20.0, 26.0, 44.0, alpha), stroke: rgba(255.0, 255.0, 255.0, 0.16 * alpha), radius: 9.0 * u)
        canvas.drawArc(cx: ax + asz * 0.5, cy: ay + asz * 0.5, radius: asz * 0.30, startDeg: 0.0, endDeg: 360.0, color: withAlpha(accent, 0.75 * alpha), lineWidth: 2.0 * u, cap: DashLineCap.butt)
        canvas.drawArc(cx: ax + asz * 0.5, cy: ay + asz * 0.5, radius: asz * 0.20, startDeg: 0.0, endDeg: 360.0, color: rgba(255.0, 255.0, 255.0, 0.22 * alpha), lineWidth: 1.2 * u, cap: DashLineCap.butt)
        canvas.fillCircle(cx: ax + asz * 0.5, cy: ay + asz * 0.5, radius: asz * 0.05, color: withAlpha(accent, 0.90 * alpha))
    }
    canvas.drawLine(x1: ax - 5.0 * sx, y1: ay - 5.0 * sy, x2: ax - 5.0 * sx + 13.0 * sx, y2: ay - 5.0 * sy, color: withAlpha(accent, 0.92 * alpha), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax - 5.0 * sx, y1: ay - 5.0 * sy, x2: ax - 5.0 * sx, y2: ay - 5.0 * sy + 13.0 * sy, color: withAlpha(accent, 0.92 * alpha), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax + asz + 5.0 * sx, y1: ay - 5.0 * sy, x2: ax + asz + 5.0 * sx - 13.0 * sx, y2: ay - 5.0 * sy, color: withAlpha(accent, 0.92 * alpha), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax + asz + 5.0 * sx, y1: ay - 5.0 * sy, x2: ax + asz + 5.0 * sx, y2: ay - 5.0 * sy + 13.0 * sy, color: withAlpha(accent, 0.92 * alpha), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax - 5.0 * sx, y1: ay + asz + 5.0 * sy, x2: ax - 5.0 * sx + 13.0 * sx, y2: ay + asz + 5.0 * sy, color: withAlpha(accent, 0.92 * alpha), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax - 5.0 * sx, y1: ay + asz + 5.0 * sy, x2: ax - 5.0 * sx, y2: ay + asz + 5.0 * sy - 13.0 * sy, color: withAlpha(accent, 0.92 * alpha), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax + asz + 5.0 * sx, y1: ay + asz + 5.0 * sy, x2: ax + asz + 5.0 * sx - 13.0 * sx, y2: ay + asz + 5.0 * sy, color: withAlpha(accent, 0.92 * alpha), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax + asz + 5.0 * sx, y1: ay + asz + 5.0 * sy, x2: ax + asz + 5.0 * sx, y2: ay + asz + 5.0 * sy - 13.0 * sy, color: withAlpha(accent, 0.92 * alpha), width: 2.0 * u, cap: DashLineCap.butt)

    let metaX = x0 + 130.0 * sx
    canvas.setFontDesign(design: DashFontDesign.standard)
    let titleRaw = strLen(s.mediaAlbum) > 0 ? s.mediaAlbum : (strLen(s.mediaTitle) > 0 ? s.mediaTitle : s.mediaArtist)
    let titleLine = strWrapLine(titleRaw, 12, 0)
    let artistLine = strWrapLine(s.mediaArtist, 18, 0)
    if strLen(titleLine) > 0 {
        canvas.drawText(text: titleLine, x: metaX, y: y0 + 102.0 * sy, size: 19.5 * u, weight: DashFontWeight.bold, color: rgba(244.0, 248.0, 255.0, alpha), align: DashTextAlign.left)
    }
    if strLen(artistLine) > 0 {
        canvas.drawText(text: artistLine, x: metaX, y: y0 + 128.0 * sy, size: 12.5 * u, weight: DashFontWeight.medium, color: rgba(160.0, 176.0, 198.0, 0.95 * alpha), align: DashTextAlign.left)
    }

    // 进度条 + 时间码
    let px0 = metaX
    let pw = 244.0 * sx
    let py = y0 + 146.0 * sy
    let ph = 3.4 * sy
    let prog = dClamp(s.mediaProgress, 0.0, 1.0)
    canvas.drawPill(rect: DashRect(x: px0, y: py, width: pw, height: ph), fill: rgba(38.0, 46.0, 60.0, 0.95 * alpha), stroke: noCol, radius: ph * 0.5)
    if prog > 0.004 {
        canvas.drawPill(rect: DashRect(x: px0, y: py, width: dMax(ph, pw * prog), height: ph), fill: withAlpha(accent, 0.95 * alpha), stroke: noCol, radius: ph * 0.5)
        canvas.fillCircle(cx: px0 + pw * prog, cy: py + ph * 0.5, radius: 3.6 * u, color: rgba(255.0, 255.0, 255.0, alpha))
    }
    canvas.drawText(text: vaFmtMMSS(s.mediaDurationSec * prog), x: px0, y: y0 + 165.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 155.0, 176.0, 0.90 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.6 * u)
    canvas.drawText(text: vaFmtMMSS(s.mediaDurationSec), x: px0 + pw, y: y0 + 165.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 155.0, 176.0, 0.90 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u)

    canvas.fillRect(rect: DashRect(x: x0, y: y0 + 196.0 * sy, width: stageW, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 上一句回显 + 当前歌词
    let prev = ctx.fx.previousMediaTitle
    let lyric = strLen(ctx.fx.currentMediaTitle) > 0 ? ctx.fx.currentMediaTitle : s.mediaTitle
    let lyricFade = smoothstep(dClamp(ctx.fx.mediaLyricElapsedSec / 0.40, 0.0, 1.0))
    let lyricY = (1.0 - lyricFade) * 10.0
    let lyricA = alpha * (0.25 + 0.75 * lyricFade)
    if strLen(prev) > 0 {
        canvas.drawText(text: strWrapLine(prev, 24, 0), x: x0, y: y0 + 222.0 * sy, size: 13.5 * u, weight: DashFontWeight.medium, color: rgba(150.0, 163.0, 182.0, 0.55 * alpha), align: DashTextAlign.left)
    }
    vaPill(canvas, x0, y0 + 244.0 * sy, 3.6 * sx, 86.0 * sy, 1.8 * sx, withAlpha(accent, 0.95 * alpha))
    let line0 = strWrapLine(lyric, 13, 0)
    let line1 = strWrapLine(lyric, 13, 1)
    if strLen(line0) > 0 {
        canvas.drawText(text: line0, x: x0 + 16.0 * sx, y: y0 + (278.0 + lyricY) * sy, size: 28.0 * u, weight: DashFontWeight.bold, color: rgba(255.0, 255.0, 255.0, lyricA), align: DashTextAlign.left, glowColor: withAlpha(accent, 0.38 * lyricA))
    }
    if strLen(line1) > 0 {
        canvas.drawText(text: line1, x: x0 + 16.0 * sx, y: y0 + (320.0 + lyricY) * sy, size: 28.0 * u, weight: DashFontWeight.bold, color: rgba(236.0, 243.0, 255.0, 0.92 * alpha), align: DashTextAlign.left)
    }

    canvas.fillRect(rect: DashRect(x: x0, y: y0 + 392.0 * sy, width: stageW, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))
    canvas.drawText(text: snapshotClockText(s), x: x0, y: y0 + 418.0 * sy, size: 18.0 * u, weight: DashFontWeight.heavy, color: rgba(224.0, 234.0, 248.0, 0.92 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8 * u)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "行程 \(fmt1(s.displayedTripDistanceKm)) km · 均速 \(roundInt(s.avgSpeedKmh)) km/h", x: x0 + stageW, y: y0 + 418.0 * sy, size: 12.0 * u, weight: DashFontWeight.medium, color: rgba(142.0, 158.0, 180.0, 0.90 * alpha), align: DashTextAlign.right)
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

// MARK: - 右侧紧凑遥测条（放歌时仍保留 电量% / 续航 / 电压 / 档位 / 功率 / NITRO / TRIP）

private func vaStrip(
    canvas: DashCanvas,
    work: DashRect,
    sx: Double,
    sy: Double,
    u: Double,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    gearName: String,
    hasPower: Bool,
    kw: Double,
    isRegen: Bool,
    alpha: Double,
    t: Double
) {
    let xR = work.maxX - 22.0 * sx + (1.0 - alpha) * 18.0 * sx
    let xL = xR - 158.0 * sx
    let wd = xR - xL
    let y0 = work.minY
    let green = rgba(46.0, 232.0, 158.0)
    let low = ctx.battery.hasData && (ctx.battery.percent ?? 0) <= 20
    let barCol = low ? rgba(255.0, 56.0, 76.0) : accent
    let batFrac = dClamp(toDouble(ctx.battery.percent ?? 0) / 100.0, 0.0, 1.0)
    let nitroPct = dClamp(s.nitro.levelPercent, 0.0, 100.0)

    // 1. 档位名（放歌时仍可读）
    canvas.drawText(text: "GEAR", x: xL, y: y0 + 52.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 2.2 * u)
    canvas.drawText(text: gearName, x: xR, y: y0 + 52.0 * sy, size: (strLen(gearName) > 8 ? 9.5 : 10.5) * u, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.right, kern: 1.2 * u)

    // 2. 电量 + 续航
    canvas.drawText(text: "BATTERY", x: xR, y: y0 + 76.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.right, kern: 2.0 * u)
    if ctx.battery.hasData {
        canvas.drawText(text: ctx.battery.percentText, x: xR, y: y0 + 110.0 * sy, size: 34.0 * u, weight: DashFontWeight.heavy, color: withAlpha(low ? rgba(255.0, 72.0, 88.0) : rgba(244.0, 248.0, 255.0), alpha), align: DashTextAlign.right, monoDigits: true)
        vaSegBarH(canvas, xL, y0 + 125.0 * sy, wd, 7.0 * sy, 10, batFrac, barCol, alpha, 2.5 * sx, 1.4 * sy, 1.0)
        if let rangeKm = s.vehicleRangeKm {
            canvas.setFontDesign(design: DashFontDesign.standard)
            canvas.drawText(text: "续航 \(fmt0(rangeKm)) km", x: xR, y: y0 + 152.0 * sy, size: 12.5 * u, weight: DashFontWeight.semibold, color: rgba(186.0, 200.0, 220.0, 0.92 * alpha), align: DashTextAlign.right)
            canvas.setFontDesign(design: DashFontDesign.mecha)
        }
    } else {
        canvas.drawText(text: "--", x: xR, y: y0 + 110.0 * sy, size: 34.0 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.9 * alpha), align: DashTextAlign.right)
    }
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 170.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 3. 功率
    canvas.drawText(text: "POWER", x: xR, y: y0 + 190.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.right, kern: 2.0 * u)
    if hasPower {
        canvas.drawText(text: "kW", x: xR, y: y0 + 224.0 * sy, size: 12.5 * u, weight: DashFontWeight.bold, color: withAlpha(isRegen ? rgba(70.0, 238.0, 176.0) : accent, alpha), align: DashTextAlign.right)
        let pv = isRegen ? "-\(fmt1(dAbs(kw)))" : fmt1(dAbs(kw))
        canvas.drawText(text: pv, x: xR - 24.0 * sx, y: y0 + 224.0 * sy, size: 32.0 * u, weight: DashFontWeight.heavy, color: withAlpha(isRegen ? rgba(143.0, 245.0, 204.0) : rgba(246.0, 250.0, 255.0), alpha), align: DashTextAlign.right, monoDigits: true, glowColor: withAlpha(isRegen ? green : accent, 0.28 * alpha))
    } else {
        canvas.drawText(text: "--", x: xR, y: y0 + 224.0 * sy, size: 30.0 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.9 * alpha), align: DashTextAlign.right)
    }
    vaBiBarH(canvas, xL, y0 + 240.0 * sy, wd, 8.0 * sy, 24, 5, kw, alpha, accent, green, 2.0 * sx, 1.0)
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 266.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 4. MAX / VOLT
    canvas.drawText(text: "MAX", x: xL, y: y0 + 288.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.6 * u)
    canvas.drawText(text: "\(roundInt(s.maxSpeedKmh)) km/h", x: xR, y: y0 + 288.0 * sy, size: 13.5 * u, weight: DashFontWeight.heavy, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
    canvas.drawText(text: "VOLT", x: xL, y: y0 + 312.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.6 * u)
    if let vt = ctx.battery.voltageText {
        canvas.drawText(text: vt, x: xR, y: y0 + 312.0 * sy, size: 13.5 * u, weight: DashFontWeight.heavy, color: rgba(206.0, 220.0, 238.0, 0.92 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
    } else {
        canvas.drawText(text: "--", x: xR, y: y0 + 312.0 * sy, size: 13.5 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
    }
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 330.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 5. NITRO
    canvas.drawText(text: "NITRO", x: xL, y: y0 + 352.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(nitroPct))%", x: xR, y: y0 + 352.0 * sy, size: 11.0 * u, weight: DashFontWeight.bold, color: rgba(110.0, 228.0, 255.0, 0.95 * alpha), align: DashTextAlign.right, monoDigits: true, glowColor: rgba(110.0, 228.0, 255.0, 0.25 * alpha))
    vaPill(canvas, xL, y0 + 363.0 * sy, wd, 5.5 * sy, 2.8 * sy, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
    if nitroPct > 1.0 {
        vaPill(canvas, xL, y0 + 363.0 * sy, wd * nitroPct / 100.0, 5.5 * sy, 2.8 * sy, rgba(120.0, 224.0, 255.0, 0.95 * alpha))
    }
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 382.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 6. TRIP
    canvas.drawText(text: "TRIP", x: xL, y: y0 + 402.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xR, y: y0 + 402.0 * sy, size: 13.0 * u, weight: DashFontWeight.heavy, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
}

// ============================================================================
// VANTA — 厚重机加工计时码表（300° 全景 · 三爪卡钳表圈 · 悬浮菱形光标 · 专属无柱氮气）
// ============================================================================

// MARK: - 背景脊柱与卡钳爪

private func vaSpines(canvas: DashCanvas, work: DashRect, sx: Double, sy: Double, u: Double, accent: DashColor, musicMix: Double) {
    let leftA = 1.0 - musicMix
    let xL = work.minX + 20.0 * sx
    let xR = work.minX + 1002.4 * sx
    let yT = work.minY + 34.0 * sy
    let hh = 412.0 * sy
    if leftA > 0.02 {
        canvas.fillLinearGradient(
            rect: DashRect(x: xL, y: yT, width: 1.6 * sx, height: hh),
            x1: xL, y1: yT, x2: xL, y2: yT + hh,
            colors: [withAlpha(accent, 0.55 * leftA), withAlpha(accent, 0.16 * leftA), withAlpha(accent, 0.03 * leftA)],
            locations: [0.0, 0.55, 1.0]
        )
    }
    canvas.fillLinearGradient(
        rect: DashRect(x: xR, y: yT, width: 1.6 * sx, height: hh),
        x1: xR, y1: yT, x2: xR, y2: yT + hh,
        colors: [withAlpha(accent, 0.55), withAlpha(accent, 0.16), withAlpha(accent, 0.03)],
        locations: [0.0, 0.55, 1.0]
    )
}

private func vaLug(canvas: DashCanvas, angDeg: Double, accent: DashColor, md: DashColor, ml: DashColor) {
    let a0 = (angDeg - 11.5) * vaRad
    let a1 = (angDeg + 11.5) * vaRad
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 204.0, startDeg: angDeg - 11.96, endDeg: angDeg + 11.96, color: rgba(3.0, 4.0, 6.0, 0.95), lineWidth: 27.0, cap: DashLineCap.butt)
    let span = a1 - a0
    var j = 0
    while j < 7 {
        let s0 = a0 + span * toDouble(j) / 7.0
        let s1 = a0 + span * toDouble(j + 1) / 7.0 + 0.004
        let sh = dSin((toDouble(j) + 0.5) / 7.0 * vaPi)
        let col = mixColor(md, ml, 0.22 + 0.68 * sh)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 204.0, startDeg: s0 / vaRad, endDeg: s1 / vaRad, color: col, lineWidth: 22.0, cap: DashLineCap.butt)
        j = j + 1
    }
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 215.2, startDeg: angDeg - 8.5, endDeg: angDeg + 8.5, color: rgba(255.0, 255.0, 255.0, 0.34), lineWidth: 1.4, cap: DashLineCap.round)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 194.4, startDeg: angDeg - 10.0, endDeg: angDeg + 10.0, color: rgba(4.0, 5.0, 8.0, 0.90), lineWidth: 2.2, cap: DashLineCap.butt)
    // 径向 LED 缝
    let a = angDeg * vaRad
    let nx = dCos(a)
    let ny = dSin(a)
    vaSegR(canvas, nx * 197.5, ny * 197.5, nx * 211.0, ny * 211.0, withAlpha(accent, 0.24), 8.0)
    vaSegR(canvas, nx * 197.5, ny * 197.5, nx * 211.0, ny * 211.0, withAlpha(lightenColor(accent, 0.18), 0.98), 2.4)
    vaDot(canvas, nx * 204.5, ny * 204.5, 1.5, rgba(255.0, 255.0, 255.0, 0.95))
}

// MARK: - 左翼（无音乐态）

private func vaLeft(
    canvas: DashCanvas,
    work: DashRect,
    sx: Double,
    sy: Double,
    u: Double,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    gearName: String,
    gearRaw: Int,
    alpha: Double,
    dy: Double
) {
    let xL = work.minX + 34.0 * sx
    let xR = work.minX + 248.0 * sx
    let wd = xR - xL
    let y0 = work.minY + dy + 12.0 * sy
    let mutCol = rgba(126.0, 140.0, 160.0, 0.95 * alpha)
    let white = rgba(255.0, 255.0, 255.0)

    canvas.drawText(text: "MODE", x: xL, y: y0 + 46.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.4 * u)
    if gearRaw >= 1 {
        canvas.drawText(text: "GEAR \(gearRaw) / 4", x: xR, y: y0 + 46.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: rgba(148.0, 162.0, 184.0, 0.85 * alpha), align: DashTextAlign.right, kern: 1.4 * u)
    }

    // 档位名
    let gs = (strLen(gearName) > 8 ? 20.0 : 22.0) * u
    canvas.drawText(text: gearName, x: xL, y: y0 + 80.0 * sy, size: gs, weight: DashFontWeight.bold, color: withAlpha(mixColor(accent, white, 0.10), alpha), align: DashTextAlign.left, kern: 1.4 * u)

    // 4 格斜切档位条
    var pi = 0
    while pi < 4 {
        let on = gearRaw >= 1 && pi < gearRaw
        let px = xL + (10.0 + toDouble(pi) * 42.0) * sx
        let py = y0 + 97.0 * sy
        let pw = 32.0 * sx
        let ph = 4.6 * sy
        let sk = 5.0 * sx
        if on {
            vaQuad(canvas, px + sk, py, px + sk + pw, py, px + pw, py + ph, px, py + ph, withAlpha(accent, 0.95 * alpha))
            canvas.drawLine(x1: px + sk + 0.5, y1: py + 0.6, x2: px + sk + pw - 0.5, y2: py + 0.6, color: rgba(255.0, 255.0, 255.0, 0.35 * alpha), width: 1.1 * u, cap: DashLineCap.butt)
        } else {
            vaQuad(canvas, px + sk, py, px + sk + pw, py, px + pw, py + ph, px, py + ph, rgba(36.0, 44.0, 58.0, 0.92 * alpha))
        }
        pi = pi + 1
    }

    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 120.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 时钟 + 数据源
    canvas.drawText(text: snapshotClockText(s), x: xL, y: y0 + 156.0 * sy, size: 46.0 * u, weight: DashFontWeight.heavy, color: rgba(244.0, 248.0, 255.0, alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8 * u)
    let src = sourceIndicator(s: s, darkStyle: true)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: src.label, x: xR, y: y0 + 150.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: withAlpha(src.color, 0.90 * alpha), align: DashTextAlign.right, kern: 0.8 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)

    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 190.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 电量
    canvas.drawText(text: "BATTERY", x: xL, y: y0 + 210.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.4 * u)
    if ctx.battery.hasData {
        let pct = ctx.battery.percent ?? 0
        let low = pct <= 20
        let pctCol = low ? rgba(255.0, 72.0, 88.0) : rgba(244.0, 248.0, 255.0)
        let pctTail = low ? rgba(255.0, 140.0, 150.0) : rgba(170.0, 186.0, 208.0)
        canvas.drawGradientText(text: ctx.battery.percentText, x: xL, y: y0 + 244.0 * sy, size: 40.0 * u, colors: [withAlpha(pctCol, alpha), withAlpha(mixColor(pctCol, pctTail, 0.55), alpha)], glowColor: rgba(0.0, 0.0, 0.0, 0.0), skew: 0.0, align: DashTextAlign.left, kern: 0.5 * u, horizontal: false)
        if let vt = ctx.battery.voltageText {
            canvas.drawText(text: vt, x: xR, y: y0 + 242.0 * sy, size: 14.0 * u, weight: DashFontWeight.semibold, color: rgba(206.0, 220.0, 238.0, 0.88 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u)
        }
        let gap = 3.0 * sx
        let segW = (wd - gap * 9.0) / 10.0
        let barY = y0 + 266.0 * sy
        let barH = 9.0 * sy
        let fp = dClamp(toDouble(pct) / 10.0, 0.0, 10.0)
        let barCol = low ? rgba(255.0, 56.0, 76.0) : accent
        var bi = 0
        while bi < 10 {
            let bx = xL + toDouble(bi) * (segW + gap)
            vaPill(canvas, bx, barY, segW, barH, 1.6 * sy, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
            let f = dClamp(fp - toDouble(bi), 0.0, 1.0)
            if f > 0.02 {
                let fw = dMax(segW * 0.18, segW * f)
                vaPill(canvas, bx - 1.0 * sy, barY - 1.5 * sy, fw + 2.0 * sy, barH + 3.0 * sy, 2.6 * sy, withAlpha(barCol, 0.20 * alpha))
                vaPill2(canvas, bx, barY, fw, barH, 1.6 * sy, withAlpha(barCol, 0.95 * alpha), withAlpha(lightenColor(barCol, 0.25), 0.5 * alpha))
            }
            bi = bi + 1
        }
    } else {
        canvas.drawText(text: "--", x: xL, y: y0 + 244.0 * sy, size: 40.0 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.9 * alpha), align: DashTextAlign.left)
    }

    // 续航
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "续航 RANGE", x: xL, y: y0 + 302.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 0.8 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "EST.", x: xR, y: y0 + 302.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: rgba(124.0, 138.0, 158.0, 0.75 * alpha), align: DashTextAlign.right, kern: 1.6 * u)
    if let rk = s.vehicleRangeKm {
        canvas.drawText(text: "\(fmt0(rk)) km", x: xL, y: y0 + 328.0 * sy, size: 22.0 * u, weight: DashFontWeight.bold, color: rgba(244.0, 248.0, 255.0, alpha), align: DashTextAlign.left, monoDigits: true)
    } else {
        canvas.drawText(text: "-- km", x: xL, y: y0 + 328.0 * sy, size: 22.0 * u, weight: DashFontWeight.bold, color: rgba(160.0, 176.0, 198.0, 0.85 * alpha), align: DashTextAlign.left)
    }

    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 352.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 行程
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "行程 TRIP", x: xL, y: y0 + 372.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 0.8 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: vaFmtMMSS(s.displayedTripDurationSec), x: xR, y: y0 + 372.0 * sy, size: 11.0 * u, weight: DashFontWeight.semibold, color: rgba(150.0, 164.0, 186.0, 0.90 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.8 * u)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xL, y: y0 + 398.0 * sy, size: 20.0 * u, weight: DashFontWeight.bold, color: rgba(244.0, 248.0, 255.0, alpha), align: DashTextAlign.left, monoDigits: true)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "均速 \(roundInt(s.avgSpeedKmh)) km/h", x: xR, y: y0 + 400.0 * sy, size: 11.5 * u, weight: DashFontWeight.medium, color: rgba(136.0, 150.0, 170.0, 0.92 * alpha), align: DashTextAlign.right)
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

// MARK: - 右翼（功率 / 统计 / 胎压 / 氮气）

private func vaRight(
    canvas: DashCanvas,
    work: DashRect,
    sx: Double,
    sy: Double,
    u: Double,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    hasPower: Bool,
    kw: Double,
    isRegen: Bool,
    tireMix: Double,
    alpha: Double,
    dy: Double
) {
    let xR = work.minX + 990.0 * sx
    let xL = work.minX + 772.0 * sx
    let wd = xR - xL
    let yb = work.minY + 14.0 * sy + dy
    let white = rgba(255.0, 255.0, 255.0)
    let green = rgba(46.0, 232.0, 158.0)
    let mutCol = rgba(126.0, 140.0, 160.0, 0.95 * alpha)

    canvas.drawText(text: "POWER", x: xR, y: yb + 46.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.right, kern: 2.4 * u)
    if hasPower {
        if isRegen {
            canvas.drawText(text: "kW", x: xR, y: yb + 102.0 * sy, size: 15.0 * u, weight: DashFontWeight.bold, color: rgba(70.0, 238.0, 176.0, alpha), align: DashTextAlign.right, kern: 0.4 * u)
            canvas.drawGradientText(text: "-\(fmt1(dAbs(kw)))", x: xR - 34.0 * sx, y: yb + 102.0 * sy, size: 46.0 * u, colors: [rgba(228.0, 255.0, 244.0, alpha), rgba(143.0, 245.0, 204.0, alpha), rgba(70.0, 220.0, 170.0, alpha)], glowColor: withAlpha(green, 0.32 * alpha), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false)
        } else {
            canvas.drawText(text: "kW", x: xR, y: yb + 102.0 * sy, size: 15.0 * u, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.right, kern: 0.4 * u)
            canvas.drawGradientText(text: fmt1(dAbs(kw)), x: xR - 34.0 * sx, y: yb + 102.0 * sy, size: 46.0 * u, colors: [rgba(255.0, 255.0, 255.0, alpha), rgba(240.0, 245.0, 252.0, alpha), rgba(190.0, 204.0, 224.0, alpha)], glowColor: withAlpha(accent, 0.32 * alpha), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false)
        }
    } else {
        canvas.drawText(text: "kW", x: xR, y: yb + 102.0 * sy, size: 15.0 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
        canvas.drawText(text: "--", x: xR - 34.0 * sx, y: yb + 102.0 * sy, size: 46.0 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
    }

    // 44 段双极功率条（0 点在 idx 8）
    let gap = 2.0 * sx
    let segW = (wd - gap * 43.0) / 44.0
    let barY = yb + 134.0 * sy
    let barH = 10.0 * sy
    var i = 0
    while i < 44 {
        canvas.fillRect(rect: DashRect(x: xL + toDouble(i) * (segW + gap), y: barY, width: segW, height: barH), color: rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    if hasPower && isRegen {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * 8.0)
        var j = 0
        while j < cnt {
            let bx = xL + toDouble(7 - j) * (segW + gap)
            canvas.fillRect(rect: DashRect(x: bx - 0.6, y: barY - 1.5 * sy, width: segW + 1.2, height: barH + 3.0 * sy), color: withAlpha(green, 0.22 * alpha))
            canvas.fillRect(rect: DashRect(x: bx, y: barY, width: segW, height: barH), color: withAlpha(green, 0.95 * alpha))
            j = j + 1
        }
    }
    if hasPower && !isRegen {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * 36.0)
        var j = 0
        while j < cnt {
            let tt = toDouble(j) / 35.0
            let col = mixColor(accent, white, 0.10 + 0.50 * tt * tt)
            let bx = xL + toDouble(8 + j) * (segW + gap)
            canvas.fillRect(rect: DashRect(x: bx - 0.6, y: barY - 1.5 * sy, width: segW + 1.2, height: barH + 3.0 * sy), color: withAlpha(col, 0.18 * alpha))
            canvas.fillRect(rect: DashRect(x: bx, y: barY, width: segW, height: barH), color: withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zeroX = xL + wd * (8.0 / 44.0)
    canvas.fillRect(rect: DashRect(x: zeroX - 0.7, y: barY - 4.0 * sy, width: 1.4, height: barH + 8.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
    canvas.drawText(text: "-1.5", x: xL, y: yb + 156.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(110.0, 126.0, 148.0, 0.82 * alpha), align: DashTextAlign.left)
    canvas.drawText(text: "+7.2 kW", x: xR, y: yb + 156.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(110.0, 126.0, 148.0, 0.82 * alpha), align: DashTextAlign.right)

    canvas.fillRect(rect: DashRect(x: xL, y: yb + 172.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 三行统计
    canvas.drawText(text: "MAX SPEED", x: xL, y: yb + 196.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(s.maxSpeedKmh)) km/h", x: xR, y: yb + 196.0 * sy, size: 14.5 * u, weight: DashFontWeight.heavy, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
    canvas.drawText(text: "AVG SPEED", x: xL, y: yb + 222.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(s.avgSpeedKmh)) km/h", x: xR, y: yb + 222.0 * sy, size: 14.5 * u, weight: DashFontWeight.heavy, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
    canvas.drawText(text: "LEAN ANGLE", x: xL, y: yb + 248.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(dAbs(s.leanAngleDeg)))°", x: xR, y: yb + 248.0 * sy, size: 14.5 * u, weight: DashFontWeight.heavy, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)

    canvas.fillRect(rect: DashRect(x: xL, y: yb + 266.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    if tireMix > 0.02 {
        // 胎压块
        canvas.drawText(text: "TIRE PRESSURE", x: xL, y: yb + 288.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * tireMix), align: DashTextAlign.left, kern: 2.0 * u)
        let tp = ctx.effectiveTires
        canvas.setFontDesign(design: DashFontDesign.standard)
        if let fp = tp.frontPressureBar {
            canvas.drawText(text: "前 \(fmt1(fp))", x: xL, y: yb + 314.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(233.0, 240.0, 250.0, tireMix), align: DashTextAlign.left)
        } else {
            canvas.drawText(text: "前 --", x: xL, y: yb + 314.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(160.0, 176.0, 198.0, tireMix), align: DashTextAlign.left)
        }
        if let rp = tp.rearPressureBar {
            canvas.drawText(text: "后 \(fmt1(rp))", x: xL + 92.0 * sx, y: yb + 314.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(233.0, 240.0, 250.0, tireMix), align: DashTextAlign.left)
        } else {
            canvas.drawText(text: "后 --", x: xL + 92.0 * sx, y: yb + 314.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(160.0, 176.0, 198.0, tireMix), align: DashTextAlign.left)
        }
        canvas.setFontDesign(design: DashFontDesign.mecha)
        canvas.drawText(text: "bar", x: xR, y: yb + 314.0 * sy, size: 10.0 * u, weight: DashFontWeight.semibold, color: rgba(160.0, 176.0, 198.0, 0.82 * alpha), align: DashTextAlign.right, kern: 0.8 * u)
    } else {
        // G-FORCE + PEAK POWER
        canvas.drawText(text: "G-FORCE", x: xL, y: yb + 290.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
        canvas.drawText(text: "\(fmt2(s.longitudinalG)) G", x: xR, y: yb + 290.0 * sy, size: 14.0 * u, weight: DashFontWeight.bold, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
        let ggap = 2.0 * sx
        let gsw = (wd - ggap * 19.0) / 20.0
        let gby = yb + 302.0 * sy
        let gbh = 5.0 * sy
        var gi = 0
        while gi < 20 {
            canvas.fillRect(rect: DashRect(x: xL + toDouble(gi) * (gsw + ggap), y: gby, width: gsw, height: gbh), color: rgba(26.0, 33.0, 46.0, 0.95 * alpha))
            gi = gi + 1
        }
        let gval = s.longitudinalG
        let gcol = gval >= 0.0 ? accent : green
        let gcnt = roundInt(dClamp(dAbs(gval) / 1.2, 0.0, 1.0) * 10.0)
        var gj = 0
        while gj < gcnt {
            let gidx = gval >= 0.0 ? (10 + gj) : (9 - gj)
            canvas.fillRect(rect: DashRect(x: xL + toDouble(gidx) * (gsw + ggap), y: gby, width: gsw, height: gbh), color: withAlpha(gcol, 0.95 * alpha))
            gj = gj + 1
        }
        canvas.fillRect(rect: DashRect(x: xL + wd * 0.5 - 0.6, y: gby - 2.5 * sy, width: 1.2, height: gbh + 5.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.5 * alpha))
        canvas.drawText(text: "PEAK POWER", x: xL, y: yb + 328.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
        canvas.drawText(text: "\(fmt1(s.peakPowerWatts / 1000.0)) kW", x: xR, y: yb + 328.0 * sy, size: 14.0 * u, weight: DashFontWeight.bold, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
    }

    canvas.fillRect(rect: DashRect(x: xL, y: yb + 348.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 氮气罐
    let nitroPct = dClamp(s.nitro.levelPercent, 0.0, 100.0)
    canvas.drawText(text: "NITRO", x: xL, y: yb + 372.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.2 * u)
    canvas.drawText(text: "\(roundInt(nitroPct))%", x: xR, y: yb + 372.0 * sy, size: 11.5 * u, weight: DashFontWeight.bold, color: rgba(110.0, 228.0, 255.0, 0.95 * alpha), align: DashTextAlign.right, monoDigits: true)
    let ny = yb + 385.0 * sy
    let nh = 7.0 * sy
    vaPill(canvas, xL, ny, wd, nh, 3.5 * sy, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
    let nf = nitroPct / 100.0
    if nf > 0.01 {
        vaPill(canvas, xL - 1.0, ny - 1.5, wd * nf + 2.0, nh + 3.0, 4.0 * sy, rgba(80.0, 200.0, 255.0, 0.22 * alpha))
        vaPill2(canvas, xL, ny, wd * nf, nh, 3.5 * sy, rgba(120.0, 224.0, 255.0, 0.95 * alpha), rgba(200.0, 244.0, 255.0, 0.80 * alpha))
    }
}

// MARK: - 中央表盘（300° 扫角 · 三爪卡钳 · 悬浮光标）

private func vaDial(
    canvas: DashCanvas,
    ctx: DashThemeContext,
    s: TelemetrySnapshot,
    accent: DashColor,
    cx: Double,
    cy: Double,
    radius: Double,
    mode: Int,
    gearName: String,
    gearRaw: Int,
    hasPower: Bool,
    kw: Double,
    isRegen: Bool,
    musicMix: Double,
    t: Double
) {
    let k = radius / 215.0
    let md = vaMd(mode)
    let ml = vaMl(mode)
    let white = rgba(255.0, 255.0, 255.0)
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let speed = dClamp(s.speedKmh, 0.0, scaleMax)
    let frac = speed / scaleMax
    let sweep = frac * 300.0
    let speedDeg = 120.0 + sweep
    let lean = dClamp(s.leanAngleDeg, -42.0, 42.0)
    let nitroMix = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let nitroOn = nitroMix > 0.35
    let delta = dClamp(ctx.fx.deltaSpeedFrac, 0.0, 1.0)

    canvas.save()
    canvas.translate(dx: cx, dy: cy)
    canvas.scale(sx: k, sy: k)

    // 表井
    vaDot(canvas, 0.0, 0.0, 190.0, rgba(7.0, 8.0, 12.0, 1.0))
    canvas.drawRadialGradient(cx: 0.0, cy: 0.0, radius: 190.0, colors: [rgba(4.0, 5.0, 8.0, 0.0), rgba(2.0, 3.0, 5.0, 0.66)], locations: [0.29, 1.0])

    // 刻度
    var v = 0
    while v <= 80 {
        let tFrac = toDouble(v) / 80.0
        let a = (120.0 + tFrac * 300.0) * vaRad
        let major = v % 10 == 0
        let mid = v % 5 == 0 && !major
        let passed = tFrac <= frac + 0.001
        let rIn = major ? 146.0 : (mid ? 152.5 : 157.5)
        let rOut = 164.0
        var col = rgba(150.0, 168.0, 194.0, 0.34)
        var lw = 0.9
        if major {
            col = passed ? withAlpha(mixColor(accent, white, 0.25), 0.98) : rgba(228.0, 238.0, 250.0, 0.86)
            lw = 2.6
        } else if mid {
            col = passed ? withAlpha(accent, 0.78) : rgba(176.0, 192.0, 214.0, 0.52)
            lw = 1.6
        } else {
            if passed { col = withAlpha(accent, 0.58) }
        }
        vaSeg(canvas, dCos(a) * rIn, dSin(a) * rIn, dCos(a) * rOut, dSin(a) * rOut, col, lw)
        v = v + 1
    }

    // 数字（动态适配 App 速度表满刻度）
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 105 ? 10 : 20)
    let bigMod = maxInt <= 30 ? 5 : 20
    v = 0
    while v <= maxInt {
        let a = (120.0 + (toDouble(v) / scaleMax) * 300.0) * vaRad
        let passed = toDouble(v) <= speed + 0.01
        if v % bigMod == 0 {
            let col = passed ? withAlpha(mixColor(accent, white, 0.30), 0.98) : rgba(196.0, 210.0, 228.0, 0.82)
            canvas.drawText(text: "\(v)", x: dCos(a) * 131.0, y: dSin(a) * 131.0, size: 22.0, weight: DashFontWeight.bold, color: col, align: DashTextAlign.center, monoDigits: true)
        } else {
            let col = passed ? withAlpha(accent, 0.82) : rgba(150.0, 166.0, 190.0, 0.52)
            canvas.drawText(text: "\(v)", x: dCos(a) * 134.0, y: dSin(a) * 134.0, size: 11.0, weight: DashFontWeight.bold, color: col, align: DashTextAlign.center, monoDigits: true)
        }
        v = v + nStep
    }

    // 速度弧 + 拖尾
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 174.0, startDeg: 120.0, endDeg: 420.0, color: rgba(118.0, 138.0, 168.0, 0.26), lineWidth: 5.0, cap: DashLineCap.round)
    if sweep > 0.6 {
        let tail = 6.0 + 34.0 * delta
        var si = 0
        while si < 10 {
            let f0 = dClamp((speedDeg - toDouble(si + 1) * tail / 10.0 - 120.0) / 300.0, 0.0, 1.0)
            let f1 = dClamp((speedDeg - toDouble(si) * tail / 10.0 - 120.0) / 300.0, 0.0, 1.0)
            if f1 > f0 {
                let fr = 1.0 - toDouble(si) / 10.0
                canvas.drawArc(cx: 0.0, cy: 0.0, radius: 174.0, startDeg: 120.0 + f0 * 300.0, endDeg: 120.0 + f1 * 300.0, color: withAlpha(mixColor(accent, white, 0.35), 0.34 * fr * fr), lineWidth: 4.5 + 3.2 * fr, cap: DashLineCap.round)
            }
            si = si + 1
        }
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 174.0, startDeg: 120.0, endDeg: speedDeg, color: withAlpha(accent, 0.20), lineWidth: 11.5, cap: DashLineCap.round)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 174.0, startDeg: 120.0, endDeg: speedDeg, color: withAlpha(accent, 0.97), lineWidth: 4.5, cap: DashLineCap.round)
    }

    // 悬浮菱形光标（无中心枢轴）
    let sa = speedDeg * vaRad
    let nx = dCos(sa)
    let ny = dSin(sa)
    let px = -ny
    let py = nx
    vaSegR(canvas, nx * 144.0, ny * 144.0, nx * 162.0, ny * 162.0, withAlpha(accent, 0.55), 1.5)
    vaDot(canvas, nx * 174.0, ny * 174.0, 6.4, withAlpha(accent, 0.26))
    vaQuad(canvas, nx * 180.0, ny * 180.0, nx * 164.0 + px * 5.6, ny * 164.0 + py * 5.6, nx * 147.0, ny * 147.0, nx * 164.0 - px * 5.6, ny * 164.0 - py * 5.6, withAlpha(lightenColor(mixColor(accent, white, 0.42), 0.12), 0.98))
    vaQuad(canvas, nx * 176.0, ny * 176.0, nx * 162.0 + px * 1.8, ny * 162.0 + py * 1.8, nx * 154.0, ny * 154.0, nx * 162.0 - px * 1.8, ny * 162.0 - py * 1.8, rgba(255.0, 255.0, 255.0, 0.95))
    vaDot(canvas, nx * 181.5, ny * 181.5, 1.7, rgba(255.0, 255.0, 255.0, 0.96))

    // 底部氮气弧（66°→114°）
    let lv = dClamp(s.nitro.levelPercent, 0.0, 100.0) / 100.0
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 174.0, startDeg: 66.0, endDeg: 114.0, color: rgba(118.0, 138.0, 168.0, 0.20), lineWidth: 4.5, cap: DashLineCap.round)
    if lv > 0.005 {
        let nc = nitroOn ? mixColor(rgba(120.0, 230.0, 255.0), white, 0.30) : rgba(120.0, 230.0, 255.0)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 174.0, startDeg: 66.0, endDeg: 66.0 + 48.0 * lv, color: withAlpha(nc, 0.95), lineWidth: 4.5, cap: DashLineCap.round)
    }
    canvas.drawText(text: "NITRO", x: 0.0, y: 148.0, size: 8.0, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.92), align: DashTextAlign.center, kern: 2.8)
    canvas.drawText(text: "\(roundInt(s.nitro.levelPercent))%", x: 0.0, y: 160.5, size: 10.5, weight: DashFontWeight.bold, color: nitroOn ? rgba(210.0, 246.0, 255.0, 0.98) : rgba(120.0, 228.0, 255.0, 0.95), align: DashTextAlign.center, monoDigits: true, kern: 0.4)

    // 内盘 r=112
    vaDot(canvas, 0.0, 0.0, 112.0, rgba(10.0, 12.0, 18.0, 1.0))
    canvas.drawRadialGradient(cx: -20.0, cy: -26.0, radius: 104.0, colors: [rgba(32.0, 40.0, 58.0, 0.95), rgba(16.0, 20.0, 30.0, 0.55), rgba(10.0, 12.0, 18.0, 0.0)], locations: [0.04, 0.58, 1.0])
    vaRing(canvas, 0.0, 0.0, 112.0, rgba(150.0, 172.0, 204.0, 0.30), 1.5)
    vaRing(canvas, 0.0, 0.0, 103.5, rgba(255.0, 255.0, 255.0, 0.05), 1.0)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 109.6, startDeg: -136.0, endDeg: -44.0, color: rgba(255.0, 255.0, 255.0, 0.10), lineWidth: 1.4, cap: DashLineCap.butt)

    // 倾角地平线
    let la = lean * vaRad
    let hx = dCos(la)
    let hy = dSin(la)
    vaSeg(canvas, -hx * 96.0, -hy * 96.0, hx * 96.0, hy * 96.0, rgba(255.0, 255.0, 255.0, 0.065), 1.2)
    vaDot(canvas, -hx * 96.0, -hy * 96.0, 1.9, withAlpha(accent, 0.62))
    vaDot(canvas, hx * 96.0, hy * 96.0, 1.9, withAlpha(accent, 0.62))

    // 盘面文字
    let gSize = (strLen(gearName) > 8 ? 12.5 : 14.5)
    let gMid = -82.0 - gSize * 0.36
    canvas.drawText(text: gearName, x: 0.0, y: gMid, size: gSize, weight: DashFontWeight.bold, color: withAlpha(mixColor(accent, white, 0.12), 1.0), align: DashTextAlign.center, kern: 2.8)
    let halfW = toDouble(strLen(gearName)) * (gSize * 0.62 + 2.8) * 0.5 + 9.0
    vaTri(canvas, -halfW - 7.0, gMid, -halfW, gMid - 3.2, -halfW, gMid + 3.2, withAlpha(accent, 0.72))
    vaTri(canvas, halfW + 7.0, gMid, halfW, gMid - 3.2, halfW, gMid + 3.2, withAlpha(accent, 0.72))

    let isLock = (mode == -2 || mode == 0) && speed < 0.8
    let glyph = isLock ? vaLockGlyph(mode) : "\(roundInt(speed))"
    if isLock {
        canvas.drawGradientText(text: glyph, x: 0.0, y: 4.0, size: 124.0, colors: [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.45), 1.0), withAlpha(accent, 1.0)], glowColor: withAlpha(accent, 0.42), skew: 0.0, align: DashTextAlign.center, kern: 0.0, horizontal: false)
    } else {
        canvas.drawGradientText(text: glyph, x: 0.0, y: 4.0, size: 124.0, colors: [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.45), 1.0), withAlpha(accent, 1.0)], glowColor: withAlpha(accent, 0.42), skew: (mode == 4 ? 0.12 : 0.0), align: DashTextAlign.center, kern: 0.0, horizontal: false)
    }
    if isLock {
        canvas.drawText(text: vaLockSub(mode), x: 0.0, y: 70.0, size: 13.5, weight: DashFontWeight.bold, color: withAlpha(accent, 0.96), align: DashTextAlign.center, kern: 4.4)
    } else {
        canvas.drawText(text: "KM/H", x: 0.0, y: 70.0, size: 13.5, weight: DashFontWeight.bold, color: withAlpha(accent, 0.85), align: DashTextAlign.center, kern: 4.4)
    }
    canvas.drawText(text: "VANTA", x: 0.0, y: 91.0, size: 8.0, weight: DashFontWeight.bold, color: rgba(150.0, 166.0, 192.0, 0.52), align: DashTextAlign.center, kern: 4.2)

    // 表圈：96 段拉丝
    var di = 0
    while di < 96 {
        let d = toDouble(di) * 3.75
        let rawK = 0.42 + 0.30 * dSin((d - 222.0) * vaRad) + 0.13 * dSin((d - 222.0) * 2.0 * vaRad + 0.6) + 0.07 * dSin((d + 30.0) * 3.0 * vaRad)
        let kk = dClamp(rawK, 0.05, 1.0)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 204.5, startDeg: d, endDeg: d + 3.95, color: mixColor(md, ml, kk), lineWidth: 16.0, cap: DashLineCap.butt)
        di = di + 1
    }
    vaRing(canvas, 0.0, 0.0, 213.6, rgba(6.0, 8.0, 12.0, 0.92), 2.4)
    vaRing(canvas, 0.0, 0.0, 196.3, rgba(6.0, 8.0, 12.0, 0.85), 2.0)
    vaRing(canvas, 0.0, 0.0, 211.8, rgba(255.0, 255.0, 255.0, 0.10), 1.0)
    vaRing(canvas, 0.0, 0.0, 197.6, rgba(255.0, 255.0, 255.0, 0.06), 1.0)
    vaRing(canvas, 0.0, 0.0, 191.8, rgba(4.0, 5.0, 7.0, 0.95), 4.0)
    vaRing(canvas, 0.0, 0.0, 193.4, withAlpha(accent, 0.55), 1.4)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 209.8, startDeg: 214.0, endDeg: 251.0, color: rgba(255.0, 255.0, 255.0, 0.30), lineWidth: 1.6, cap: DashLineCap.round)
    // 3 / 9 点激光刻线
    vaSeg(canvas, 198.0, 0.0, 210.5, 0.0, rgba(255.0, 255.0, 255.0, 0.22), 1.8)
    vaSeg(canvas, -198.0, 0.0, -210.5, 0.0, rgba(255.0, 255.0, 255.0, 0.22), 1.8)
    // 三爪卡钳
    vaLug(canvas, -90.0, accent, md, ml)
    vaLug(canvas, 30.0, accent, md, ml)
    vaLug(canvas, 150.0, accent, md, ml)

    canvas.restore()
}

// MARK: - ZEEHO SPORT 三幕过场（1.15s）

private func vaCinema(canvas: DashCanvas, work: DashRect, sx: Double, sy: Double, u: Double, elapsed: Double) {
    let acc = rgba(255.0, 32.0, 62.0)
    let cx = work.minX + 512.0 * sx
    let cy = work.minY + 240.0 * sy
    var veil = 0.0
    var wmA = 0.0
    var wmScale = 1.0
    var ring = 0.0
    var ringA = 0.0
    var open = 0.0
    var glint = -1.0
    var slash = 0.0
    var ghost = 0.0
    var kern = 2.0

    if elapsed < 0.28 {
        let p = elapsed / 0.28
        let e = smoothstep(p)
        veil = 0.97 * e
        wmScale = 1.42 - 0.42 * e
        wmA = dMin(1.0, p * 1.7)
        ring = 215.0 * (0.22 + 0.45 * e)
        ringA = (1.0 - p) * 0.55
        open = 1.0 - p
        ghost = e
    } else if elapsed < 0.70 {
        let p = (elapsed - 0.28) / 0.42
        veil = 0.97
        wmA = 1.0
        ring = 215.0 * (0.67 + p * 1.55)
        ringA = 0.45 * (1.0 - p)
        glint = smoothstep(p)
        ghost = 1.0
        kern = 2.0 + p * 6.0
    } else {
        let p = (elapsed - 0.70) / 0.45
        let e = smoothstep(p)
        veil = 0.97 * (1.0 - e)
        wmA = 1.0 - e
        wmScale = 1.0 - 0.16 * e
        ringA = 0.30 * (1.0 - e)
        slash = 1.0 - p
        ghost = 1.0 - e
    }

    if veil > 0.004 {
        canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(4.0, 5.0, 8.0, veil))
    }

    // 幽灵巨号「4」
    if ghost > 0.01 {
        canvas.drawGradientText(text: "4", x: cx, y: cy + 4.0 * sy, size: 300.0 * u, colors: [rgba(255.0, 255.0, 255.0, 0.055 * ghost), rgba(255.0, 255.0, 255.0, 0.018 * ghost)], glowColor: rgba(0.0, 0.0, 0.0, 0.0), skew: 0.12, align: DashTextAlign.center, kern: 0.0, horizontal: false)
    }

    // 第一幕：上下激光开缝
    if open > 0.01 {
        let e = 1.0 - open
        let half = (26.0 + e * 212.0) * sy
        let hw = (340.0 - e * 90.0) * sx
        canvas.drawLine(x1: cx - hw, y1: cy - half, x2: cx + hw, y2: cy - half, color: withAlpha(acc, 0.90 * open), width: 2.2 * u, cap: DashLineCap.round)
        canvas.drawLine(x1: cx - hw, y1: cy + half, x2: cx + hw, y2: cy + half, color: withAlpha(acc, 0.90 * open), width: 2.2 * u, cap: DashLineCap.round)
        canvas.drawLine(x1: cx - hw * 0.6, y1: cy - half, x2: cx + hw * 0.6, y2: cy - half, color: rgba(255.0, 255.0, 255.0, 0.55 * open), width: 1.0 * u, cap: DashLineCap.round)
        canvas.drawLine(x1: cx - hw * 0.6, y1: cy + half, x2: cx + hw * 0.6, y2: cy + half, color: rgba(255.0, 255.0, 255.0, 0.55 * open), width: 1.0 * u, cap: DashLineCap.round)
    }

    // 扩散环
    if ringA > 0.01 {
        canvas.drawArc(cx: cx, cy: cy, radius: ring * u, startDeg: 0.0, endDeg: 360.0, color: withAlpha(acc, ringA), lineWidth: 2.4 * u, cap: DashLineCap.butt)
    }

    // 第三幕：斜向速度线
    if slash > 0.01 {
        var i = 0
        while i < 11 {
            let seed = dRem(toDouble(i) * 0.6180339, 1.0)
            let yy = work.minY + (40.0 + seed * 400.0) * sy
            let xx = cx + (-160.0 + (1.0 - slash) * 900.0 * (0.4 + seed * 0.9)) * sx
            canvas.drawLine(x1: xx, y1: yy, x2: xx + 104.0 * sx, y2: yy - 40.0 * sy, color: withAlpha(acc, 0.38 * slash), width: 2.0 * u, cap: DashLineCap.round)
            i = i + 1
        }
    }

    // 字标
    if wmA > 0.01 {
        let sc = wmScale
        let sk = 0.14
        canvas.save()
        canvas.translate(dx: cx, dy: cy)
        canvas.scale(sx: sc, sy: sc)
        canvas.translate(dx: -cx, dy: -cy)
        canvas.drawGradientText(text: "ZEEHO", x: cx, y: cy - 16.0 * sy, size: 64.0 * u, colors: [rgba(246.0, 248.0, 252.0, wmA), rgba(226.0, 234.0, 246.0, wmA), rgba(148.0, 160.0, 180.0, wmA)], glowColor: withAlpha(acc, 0.50 * wmA), skew: sk, align: DashTextAlign.center, kern: kern * 2.2 * u, horizontal: false)
        canvas.drawText(text: "S P O R T", x: cx, y: cy + 34.0 * sy, size: 19.0 * u, weight: DashFontWeight.bold, color: withAlpha(acc, wmA), align: DashTextAlign.center, kern: kern * 1.2 * u)
        canvas.drawLine(x1: cx - 232.0 * sx, y1: cy + 46.0 * sy, x2: cx - 108.0 * sx, y2: cy + 46.0 * sy, color: withAlpha(acc, 0.72 * wmA), width: 1.6 * u, cap: DashLineCap.butt)
        canvas.drawLine(x1: cx + 108.0 * sx, y1: cy + 46.0 * sy, x2: cx + 232.0 * sx, y2: cy + 46.0 * sy, color: withAlpha(acc, 0.72 * wmA), width: 1.6 * u, cap: DashLineCap.butt)
        canvas.restore()
    }

    // 第二幕：金属扫光掠过字标
    if glint >= 0.0 {
        let gx = cx + (-260.0 + glint * 780.0) * sx
        let gy0 = cy - 56.0 * sy
        let gy1 = cy + 32.0 * sy
        vaQuad(canvas, gx, gy0, gx + 66.0 * sx, gy0, gx + 34.0 * sx, gy1, gx - 32.0 * sx, gy1, rgba(255.0, 255.0, 255.0, 0.17))
        vaQuad(canvas, gx + 86.0 * sx, gy0, gx + 104.0 * sx, gy0, gx + 72.0 * sx, gy1, gx + 54.0 * sx, gy1, rgba(255.0, 255.0, 255.0, 0.10))
    }
}

// MARK: - 专属氮气特效（无灯柱：表圈脉冲 + 马赫环 + 弧上彗星 + 速度线 + 角括号）

public func drawVantaNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }
    let sp = ctx.screen
    let mode = vaModeFromGear(ctx.s.vehicleGear)
    let accent = vaAccent(mode)
    let base = mixColor(rgba(110.0, 232.0, 255.0), accent, 0.12)
    let hi = mixColor(rgba(255.0, 255.0, 255.0), base, 0.14)
    let wW = sp.width - sp.leftInset - sp.rightInset
    let wH = sp.height - sp.topInset - sp.bottomInset
    let sx = wW / 1024.0
    let sy = wH / 480.0
    let u = dMin(sx, sy)
    let musicMix = smoothstep(dClamp(ctx.reactiveFX.mediaMix, 0.0, 1.0))
    let dialCx = dLerp(sp.leftInset + 512.0 * sx, sp.leftInset + 626.0 * sx, musicMix)
    let dialCy = sp.topInset + 238.0 * sy
    let is600 = (wH / dMax(1.0, wW)) > 0.52
    let dialR = dLerp(is600 ? 248.0 : 215.0, 196.0, musicMix) * u
    let t = ctx.fx.effectTime
    let pulse = 0.62 + 0.38 * dSin(t * 16.0)
    let x0 = sp.leftInset
    let y0 = sp.topInset
    let x1 = sp.leftInset + wW
    let y1 = sp.topInset + wH

    canvas.save()
    canvas.clipOutKeepouts()

    // 上下边缘辉光
    canvas.fillLinearGradient(rect: DashRect(x: x0, y: y0, width: wW, height: 24.0 * sy), x1: x0, y1: y0, x2: x0, y2: y0 + 24.0 * sy, colors: [withAlpha(base, 0.42 * mix * (0.7 + 0.3 * pulse)), withAlpha(base, 0.0)], locations: [0.0, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: x0, y: y1 - 24.0 * sy, width: wW, height: 24.0 * sy), x1: x0, y1: y1 - 24.0 * sy, x2: x0, y2: y1, colors: [withAlpha(base, 0.0), withAlpha(base, 0.42 * mix * (0.7 + 0.3 * pulse))], locations: [0.0, 1.0])

    // 四角括号
    let ins = 14.0
    canvas.drawLine(x1: x0 + ins * sx + 26.0 * sx, y1: y0 + ins * sy, x2: x0 + ins * sx, y2: y0 + ins * sy, color: withAlpha(base, 0.82 * mix * pulse), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + ins * sx, y1: y0 + ins * sy, x2: x0 + ins * sx, y2: y0 + ins * sy + 26.0 * sy, color: withAlpha(base, 0.82 * mix * pulse), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - ins * sx - 26.0 * sx, y1: y0 + ins * sy, x2: x1 - ins * sx, y2: y0 + ins * sy, color: withAlpha(base, 0.82 * mix * pulse), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - ins * sx, y1: y0 + ins * sy, x2: x1 - ins * sx, y2: y0 + ins * sy + 26.0 * sy, color: withAlpha(base, 0.82 * mix * pulse), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + ins * sx + 26.0 * sx, y1: y1 - ins * sy, x2: x0 + ins * sx, y2: y1 - ins * sy, color: withAlpha(base, 0.82 * mix * pulse), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + ins * sx, y1: y1 - ins * sy, x2: x0 + ins * sx, y2: y1 - ins * sy - 26.0 * sy, color: withAlpha(base, 0.82 * mix * pulse), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - ins * sx - 26.0 * sx, y1: y1 - ins * sy, x2: x1 - ins * sx, y2: y1 - ins * sy, color: withAlpha(base, 0.82 * mix * pulse), width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - ins * sx, y1: y1 - ins * sy, x2: x1 - ins * sx, y2: y1 - ins * sy - 26.0 * sy, color: withAlpha(base, 0.82 * mix * pulse), width: 2.0 * u, cap: DashLineCap.butt)

    // 表圈脉冲环
    let bezR = dialR * (204.5 / 215.0)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: bezR, startDeg: 0.0, endDeg: 360.0, color: withAlpha(base, 0.24 * mix * pulse), lineWidth: 10.5 * u, cap: DashLineCap.butt)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: bezR, startDeg: 0.0, endDeg: 360.0, color: withAlpha(hi, 0.92 * mix * pulse), lineWidth: 2.4 * u, cap: DashLineCap.butt)

    // 三层马赫环
    var j = 0
    while j < 3 {
        let ph = dRem(t * 0.82 + toDouble(j) / 3.0, 1.0)
        let rr = dialR + ph * 96.0 * u
        let ff = 1.0 - ph
        canvas.drawArc(cx: dialCx, cy: dialCy, radius: rr, startDeg: 0.0, endDeg: 360.0, color: withAlpha(base, ff * ff * ff * 0.62 * mix), lineWidth: (2.8 * ff + 0.5) * u, cap: DashLineCap.butt)
        j = j + 1
    }

    // 速度弧上的氮气彗星
    let arcR = dialR * (174.0 / 215.0)
    let scaleMaxN = dMax(25.0, ctx.s.maxScaleKmh)
    let speed = dClamp(ctx.s.speedKmh, 0.0, scaleMaxN)
    let sweep = speed / scaleMaxN * 300.0
    var ci = 0
    while ci < 3 {
        let head = dRem(t * 240.0 + toDouble(ci) * 140.0, 300.0)
        if sweep > 2.0 {
            var cs = 0
            while cs < 16 {
                let p1 = dMin(head - toDouble(cs) * 1.6, sweep)
                let p0 = dMin(head - toDouble(cs + 1) * 1.6, sweep)
                if p1 > p0 && p1 > 0.0 {
                    let q0 = dMax(0.0, p0)
                    let q1 = dMax(0.0, p1)
                    let f = 1.0 - toDouble(cs) / 16.0
                    canvas.drawArc(cx: dialCx, cy: dialCy, radius: arcR, startDeg: 120.0 + q0, endDeg: 120.0 + q1, color: withAlpha(mixColor(base, hi, 0.35 + 0.6 * f), f * f * 0.85 * mix), lineWidth: (4.4 - 2.4 * (1.0 - f)) * u, cap: DashLineCap.round)
                }
                cs = cs + 1
            }
        }
        ci = ci + 1
    }
    // 底部氮气弧增亮
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: arcR, startDeg: 66.0, endDeg: 114.0, color: withAlpha(hi, 0.85 * mix * (0.5 + 0.5 * pulse)), lineWidth: 2.2 * u, cap: DashLineCap.round)

    // 表盘两侧速度线
    var i = 0
    while i < 18 {
        let left = i % 2 == 0
        let seed = dRem(toDouble(i) * 0.6180339, 1.0)
        let yy = y0 + (22.0 + seed * 436.0) * sy
        let spd = 0.55 + toDouble((i * 7) % 5) * 0.16
        let ph = dRem(t * spd + seed * 3.1, 1.0)
        let len = (64.0 + toDouble((i * 37) % 88)) * sx
        let aa = dSin(ph * vaPi) * 0.60 * mix * (0.55 + 0.45 * pulse)
        if aa > 0.012 {
            let col = withAlpha(mixColor(base, hi, 0.45), aa)
            let lw = (1.4 + toDouble(i % 3) * 0.5) * u
            if left {
                let hd = dialCx - dialR - 22.0 * sx - ph * 340.0 * sx
                canvas.drawLine(x1: hd, y1: yy, x2: hd - len, y2: yy, color: col, width: lw, cap: DashLineCap.round)
            } else {
                let hd = dialCx + dialR + 22.0 * sx + ph * 340.0 * sx
                canvas.drawLine(x1: hd, y1: yy, x2: hd + len, y2: yy, color: col, width: lw, cap: DashLineCap.round)
            }
        }
        i = i + 1
    }

    canvas.restore()
}

// MARK: - 主入口

public func drawVantaTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "vanta", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let mode = vaMode(ctx)
    let isSport = mode == 4
    let accent = vaAccent(mode)
    let gearName = vaName(mode)
    let gearRaw = vaRaw(mode)
    let musicMix = smoothstep(dClamp(ctx.fx.mediaMix, 0.0, 1.0))
    let tireMix = dClamp(ctx.fx.tireMix, 0.0, 1.0)
    let hasPower = ctx.signals.hasPower
    let rawWatts = s.vehiclePowerWatts ?? ctx.fx.lastValidPowerWatts
    let activeWatts = hasPower ? rawWatts : 0.0
    let smoothWatts = hasPower ? ctx.fx.powerDialWattsSmooth + (activeWatts - ctx.fx.powerDialWattsSmooth) * 0.4 : 0.0
    let kw = smoothWatts / 1000.0
    let isRegen = hasPower && kw < -0.03
    let sx = work.width / 1024.0
    let sy = work.height / 480.0
    let u = dMin(sx, sy)
    let dialCx = dLerp(work.minX + 512.0 * sx, work.minX + 626.0 * sx, musicMix)
    let dialCy = work.minY + 238.0 * sy
    let is600 = (work.height / dMax(1.0, work.width)) > 0.52
    let dialR = dLerp(is600 ? 248.0 : 215.0, 200.0, musicMix) * u
    let t = ctx.now

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: vaPalette.bgPrimary)
    canvas.drawRadialGlow(cx: dialCx, cy: dialCy, radius: 460.0 * u, innerColor: withAlpha(accent, 0.045), outerColor: withAlpha(accent, 0.0))
    canvas.fillLinearGradient(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: 56.0 * sy), x1: work.minX, y1: work.minY, x2: work.minX, y2: work.minY + 56.0 * sy, colors: [rgba(0.0, 0.0, 0.0, 0.26), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: work.minX, y: work.maxY - 56.0 * sy, width: work.width, height: 56.0 * sy), x1: work.minX, y1: work.maxY - 56.0 * sy, x2: work.minX, y2: work.maxY, colors: [rgba(0.0, 0.0, 0.0, 0.0), rgba(0.0, 0.0, 0.0, 0.30)], locations: [0.0, 1.0])
    vaSpines(canvas, work, sx, sy, u, accent, musicMix)

    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()

    let leftAlpha = 1.0 - musicMix
    if leftAlpha > 0.02 {
        vaLeft(canvas, work, sx, sy, u, ctx, s, accent, gearName, gearRaw, leftAlpha, -10.0 * sy * musicMix)
        vaRight(canvas, work, sx, sy, u, ctx, s, accent, hasPower, kw, isRegen, tireMix, leftAlpha, -10.0 * sy * musicMix)
    }
    if musicMix > 0.02 {
        vaMedia(canvas, work, sx, sy, u, ctx, s, accent, musicMix, t)
        vaStrip(canvas, work, sx, sy, u, ctx, s, accent, gearName, hasPower, kw, isRegen, musicMix, t)
    }

    vaDial(canvas, ctx, s, accent, dialCx, dialCy, dialR, mode, gearName, gearRaw, hasPower, kw, isRegen, musicMix, t)

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.15 {
        vaCinema(canvas, work, sx, sy, u, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}
