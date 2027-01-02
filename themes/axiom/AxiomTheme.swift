// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// AXIOM v1.0 — Minimal Aerospace Attitude Cluster for ZEEHO AE5i (1024x480)
// 1px titanium hairlines · 120-dot orbital ring + counter-rotating dashed ring · hairline needle
// attitude horizon inside plate · offset-frame cover · mach-lens nitro

import Foundation

// @ninebot-theme
// id: axiom
// name: AXIOM
// shortTag: AXIOM
// subtitle: 极简航天姿态仪 · 发丝细线 · 轨道环 · 姿态地平线 · 引力透镜氮气
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: minimal, instrument, gear, music
// entry: drawAxiomTheme
// nitroEntry: drawAxiomNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let axRad: Double = 0.017453292519943295
private let axTau: Double = 6.283185307179586
private let axPi: Double = 3.141592653589793

private let axPalette = DashThemePalette(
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

private func axModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func axMode(_ ctx: DashThemeContext) -> Int {
    return axModeFromGear(ctx.effectiveGear)
}

private func axAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func axName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func axRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func axLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func axLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func axLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func axMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func axMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func axFmtMMSS(_ totalSec: Double) -> String {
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



private func axPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func axPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func axSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func axSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func axDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func axRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func axTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func axQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func axQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func axHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func axSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        axPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                axPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            axPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func axSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        axQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            axQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func axBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func axBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        axQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            axQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            axQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}


// MARK: - 音乐舞台（三区之左：封面 + 歌名 + 大字蓝牙歌词）

private func axMedia(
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

    canvas.drawText(text: "NOW PLAYING", x: x0, y: y0 + 52.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: withAlpha(accent, 0.95 * alpha), align: DashTextAlign.left, kern: 3.0 * u)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "蓝牙歌词", x: x0 + 106.0 * sx, y: y0 + 52.0 * sy, size: 10.0 * u, weight: DashFontWeight.medium, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.left, kern: 1.0 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)

    var ei = 0
    while ei < 4 {
        let eh = 4.0 + 12.0 * dAbs(dSin(t * 3.1 + toDouble(ei) * 1.5))
        canvas.fillRect(rect: DashRect(x: x0 + (364.0 + toDouble(ei) * 6.0) * sx, y: y0 + (58.0 - eh) * sy, width: 2.0 * sx, height: eh * sy), color: withAlpha(accent, 0.82 * alpha))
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
    canvas.drawLine(x1: ax - 6.5 * sx, y1: ay - 6.5 * sy, x2: ax + asz + 0.5, y2: ay - 6.5 * sy, color: rgba(255.0, 255.0, 255.0, 0.20 * alpha), width: 1.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax - 6.5 * sx, y1: ay + asz + 0.5, x2: ax - 6.5 * sx, y2: ay - 6.5 * sy, color: rgba(255.0, 255.0, 255.0, 0.20 * alpha), width: 1.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax - 6.5 * sx, y1: ay + asz + 0.5, x2: ax + asz + 0.5, y2: ay + asz + 0.5, color: rgba(255.0, 255.0, 255.0, 0.20 * alpha), width: 1.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax + asz + 0.5, y1: ay + asz + 0.5, x2: ax + asz + 0.5, y2: ay - 6.5 * sy, color: rgba(255.0, 255.0, 255.0, 0.20 * alpha), width: 1.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax - 6.5 * sx, y1: ay - 6.5 * sy + 20.0 * sy, x2: ax - 6.5 * sx, y2: ay - 6.5 * sy, color: withAlpha(accent, 0.95 * alpha), width: 2.2 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax - 6.5 * sx, y1: ay - 6.5 * sy, x2: ax - 6.5 * sx + 20.0 * sx, y2: ay - 6.5 * sy, color: withAlpha(accent, 0.95 * alpha), width: 2.2 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax + asz - 13.5 * sx, y1: ay + asz + 5.5 * sy + 1.0, x2: ax + asz + 5.5 * sx, y2: ay + asz + 5.5 * sy + 1.0, color: withAlpha(accent, 0.95 * alpha), width: 2.2 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax + asz + 5.5 * sx, y1: ay + asz + 5.5 * sy + 1.0, x2: ax + asz + 5.5 * sx, y2: ay + asz - 14.5 * sy + 1.0, color: withAlpha(accent, 0.95 * alpha), width: 2.2 * u, cap: DashLineCap.butt)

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
    canvas.drawText(text: axFmtMMSS(s.mediaDurationSec * prog), x: px0, y: y0 + 165.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 155.0, 176.0, 0.90 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.6 * u)
    canvas.drawText(text: axFmtMMSS(s.mediaDurationSec), x: px0 + pw, y: y0 + 165.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 155.0, 176.0, 0.90 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u)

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
    axPill(canvas, x0, y0 + 244.0 * sy, 2.2 * sx, 86.0 * sy, 1.1 * sx, withAlpha(accent, 0.95 * alpha))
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

private func axStrip(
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
    canvas.drawText(text: "GEAR", x: xL, y: y0 + 52.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 2.4 * u)
    canvas.drawText(text: gearName, x: xR, y: y0 + 52.0 * sy, size: (strLen(gearName) > 8 ? 9.5 : 10.5) * u, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.right, kern: 1.2 * u)

    // 2. 电量 + 续航
    canvas.drawText(text: "BATTERY", x: xR, y: y0 + 76.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.right, kern: 2.0 * u)
    if ctx.battery.hasData {
        canvas.drawText(text: ctx.battery.percentText, x: xR, y: y0 + 110.0 * sy, size: 34.0 * u, weight: DashFontWeight.heavy, color: withAlpha(low ? rgba(255.0, 72.0, 88.0) : rgba(244.0, 248.0, 255.0), alpha), align: DashTextAlign.right, monoDigits: true)
        canvas.fillRect(rect: DashRect(x: xL, y: y0 + 133.0 * sy, width: wd, height: 1.2 * u), color: rgba(140.0, 160.0, 190.0, 0.18 * alpha))
        if batFrac > 0.004 {
            canvas.fillRect(rect: DashRect(x: xL, y: y0 + 132.6 * sy, width: wd * batFrac, height: 1.8 * u), color: withAlpha(barCol, 0.95 * alpha))
            axDot(canvas, xL + wd * batFrac, y0 + 133.5 * sy, 2.6 * u, rgba(255.0, 255.0, 255.0, alpha))
        }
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
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 248.0 * sy, width: wd, height: 1.2 * u), color: rgba(140.0, 160.0, 190.0, 0.18 * alpha))
    let zx = xL + wd * 0.12
    if hasPower && isRegen {
        let f = dClamp(-kw / 1.5, 0.0, 1.0) * wd * 0.12
        canvas.fillRect(rect: DashRect(x: zx - f, y: y0 + 247.4 * sy, width: dMax(1.5, f), height: 2.2 * u), color: withAlpha(green, 0.95 * alpha))
        axDot(canvas, zx - f, y0 + 248.5 * sy, 2.4 * u, withAlpha(lightenColor(green, 0.4), alpha))
    } else if hasPower {
        let f = dClamp(kw / 7.2, 0.0, 1.0) * wd * 0.88
        if f > 0.004 {
            canvas.fillRect(rect: DashRect(x: zx, y: y0 + 247.4 * sy, width: f, height: 2.2 * u), color: withAlpha(accent, 0.95 * alpha))
            axDot(canvas, zx + f, y0 + 248.5 * sy, 2.6 * u, rgba(255.0, 255.0, 255.0, alpha))
        }
    }
    canvas.fillRect(rect: DashRect(x: zx - 0.6, y: y0 + 244.0 * sy, width: 1.2, height: 8.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.5 * alpha))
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
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 364.0 * sy, width: wd, height: 1.2 * u), color: rgba(110.0, 228.0, 255.0, 0.18 * alpha))
    if nitroPct > 1.0 {
        canvas.fillRect(rect: DashRect(x: xL, y: y0 + 363.4 * sy, width: wd * nitroPct / 100.0, height: 2.2 * u), color: rgba(120.0, 224.0, 255.0, 0.95 * alpha))
        axDot(canvas, xL + wd * nitroPct / 100.0, y0 + 364.5 * sy, 2.4 * u, rgba(220.0, 246.0, 255.0, alpha))
    }
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 382.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 6. TRIP
    canvas.drawText(text: "TRIP", x: xL, y: y0 + 402.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xR, y: y0 + 402.0 * sy, size: 13.0 * u, weight: DashFontWeight.heavy, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
}

// ============================================================================
// AXIOM — 极简航天姿态仪（1px 钛银细线 · 120 点轨道环 · 姿态地平线 · 引力透镜氮气）
// ============================================================================

private func axCorners(canvas: DashCanvas, work: DashRect, sx: Double, sy: Double, a: Double) {
    let x0 = work.minX
    let y0 = work.minY
    let x1 = work.maxX
    let y1 = work.maxY
    let armX = 20.0 * sx
    let armY = 20.0 * sy
    let col = rgba(226.0, 236.0, 250.0, a)
    let w = dMax(1.2, 1.2 * sx)
    canvas.drawLine(x1: x0 + 15.0 * sx, y1: y0 + armY + 15.0 * sy, x2: x0 + 15.0 * sx, y2: y0 + 15.0 * sy, color: col, width: w, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + 15.0 * sx, y1: y0 + 15.0 * sy, x2: x0 + armX + 15.0 * sx, y2: y0 + 15.0 * sy, color: col, width: w, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - 15.0 * sx, y1: y0 + armY + 15.0 * sy, x2: x1 - 15.0 * sx, y2: y0 + 15.0 * sy, color: col, width: w, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - 15.0 * sx, y1: y0 + 15.0 * sy, x2: x1 - armX - 15.0 * sx, y2: y0 + 15.0 * sy, color: col, width: w, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + 15.0 * sx, y1: y1 - armY - 15.0 * sy, x2: x0 + 15.0 * sx, y2: y1 - 15.0 * sy, color: col, width: w, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + 15.0 * sx, y1: y1 - 15.0 * sy, x2: x0 + armX + 15.0 * sx, y2: y1 - 15.0 * sy, color: col, width: w, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - 15.0 * sx, y1: y1 - armY - 15.0 * sy, x2: x1 - 15.0 * sx, y2: y1 - 15.0 * sy, color: col, width: w, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - 15.0 * sx, y1: y1 - 15.0 * sy, x2: x1 - armX - 15.0 * sx, y2: y1 - 15.0 * sy, color: col, width: w, cap: DashLineCap.butt)
}

// MARK: - 左翼

private func axLeft(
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
    let xL = work.minX + 40.0 * sx
    let xR = work.minX + 254.0 * sx
    let yi = work.minY + dy
    let white = rgba(255.0, 255.0, 255.0)
    let mutCol = rgba(126.0, 140.0, 160.0, 0.95 * alpha)

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 55.0 * sy, width: 6.0 * sx, height: 6.0 * sy), color: withAlpha(accent, 0.95 * alpha))
    canvas.drawText(text: "MODE", x: xL + 14.0 * sx, y: yi + 58.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 3.4 * u)
    if gearRaw >= 1 {
        canvas.drawText(text: "GEAR 0\(gearRaw) / 04", x: xR, y: yi + 58.0 * sy, size: 8.5 * u, weight: DashFontWeight.semibold, color: rgba(150.0, 164.0, 186.0, 0.85 * alpha), align: DashTextAlign.right, kern: 2.0 * u)
    }

    // 轻字重宽字距档位名
    let gl = strLen(gearName)
    let gs = gl <= 6 ? 31.0 : (gl <= 8 ? 27.0 : 22.0)
    canvas.drawText(text: gearName, x: xL, y: yi + 96.0 * sy, size: gs * u, weight: DashFontWeight.semibold, color: withAlpha(mixColor(accent, white, 0.34), alpha), align: DashTextAlign.left, kern: 3.0 * u)

    // 档位梯线
    var i = 0
    while i < 4 {
        let on = gearRaw >= 1 && i < gearRaw
        canvas.fillRect(rect: DashRect(x: xL + toDouble(i) * 54.0 * sx, y: yi + (on ? 115.0 : 116.0) * sy, width: 44.0 * sx, height: on ? 2.0 * sy : dMax(1.0, 1.0 * sy)), color: on ? withAlpha(accent, 0.98 * alpha) : rgba(228.0, 238.0, 250.0, 0.16 * alpha))
        i = i + 1
    }

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 138.0 * sy, width: xR - xL, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.12 * alpha))

    // 时钟
    canvas.drawText(text: snapshotClockText(s), x: xL, y: yi + 182.0 * sy, size: 48.0 * u, weight: DashFontWeight.medium, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 1.5 * u)
    let src = sourceIndicator(s: s, darkStyle: true)
    axDot(canvas, xR - 38.0 * sx, yi + 168.0 * sy, 1.8 * u, withAlpha(src.color, 0.90 * alpha))
    canvas.drawText(text: src.label, x: xR, y: yi + 168.0 * sy, size: 8.5 * u, weight: DashFontWeight.semibold, color: withAlpha(src.color, 0.90 * alpha), align: DashTextAlign.right, kern: 1.6 * u)

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 208.0 * sy, width: xR - xL, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.12 * alpha))

    // 电量
    canvas.drawText(text: "BATTERY", x: xL, y: yi + 228.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 3.2 * u)
    if let vt = ctx.battery.voltageText {
        canvas.drawText(text: vt, x: xR, y: yi + 228.0 * sy, size: 12.5 * u, weight: DashFontWeight.medium, color: rgba(206.0, 220.0, 238.0, 0.85 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u)
    }
    if ctx.battery.hasData {
        let pct = ctx.battery.percent ?? 0
        let low = pct <= 20
        let pctCol = low ? rgba(255.0, 72.0, 88.0) : rgba(244.0, 248.0, 255.0)
        let pctTail = low ? rgba(255.0, 120.0, 132.0) : rgba(160.0, 176.0, 200.0)
        canvas.drawGradientText(text: ctx.battery.percentText, x: xL, y: yi + 264.0 * sy, size: 42.0 * u, colors: [withAlpha(pctCol, alpha), withAlpha(mixColor(pctCol, pctTail, 0.6), alpha)], glowColor: low ? withAlpha(rgba(255.0, 72.0, 88.0), 0.30 * alpha) : rgba(0.0, 0.0, 0.0, 0.0), skew: 0.0, align: DashTextAlign.left, kern: 0.6 * u, horizontal: false)
    } else {
        canvas.drawText(text: "--", x: xL, y: yi + 264.0 * sy, size: 42.0 * u, weight: DashFontWeight.medium, color: rgba(126.0, 140.0, 160.0, 0.9 * alpha), align: DashTextAlign.left)
    }
    // 细电量线
    if true {
        let bw = xR - xL
        let fp = dClamp(toDouble(ctx.battery.percent ?? 0) / 100.0, 0.0, 1.0)
        canvas.fillRect(rect: DashRect(x: xL, y: yi + 284.0 * sy, width: bw, height: dMax(1.0, 1.0 * sy)), color: rgba(228.0, 238.0, 250.0, 0.16 * alpha))
        if fp > 0.005 {
            let lineCol = (ctx.battery.percent ?? 0) <= 20 ? rgba(255.0, 72.0, 88.0) : accent
            canvas.fillRect(rect: DashRect(x: xL, y: yi + 283.0 * sy, width: bw * fp, height: 2.2 * sy), color: withAlpha(lineCol, 0.96 * alpha))
            axDot(canvas, xL + bw * fp, yi + 284.1 * sy, 2.8 * u, rgba(255.0, 255.0, 255.0, 0.96 * alpha))
        }
    }

    // 续航
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "续航 RANGE", x: xL, y: yi + 306.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.0 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "EST.", x: xR, y: yi + 306.0 * sy, size: 8.0 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 154.0, 176.0, 0.80 * alpha), align: DashTextAlign.right, kern: 1.8 * u)
    if let rk = s.vehicleRangeKm {
        canvas.drawText(text: "\(fmt0(rk)) km", x: xL, y: yi + 330.0 * sy, size: 24.0 * u, weight: DashFontWeight.medium, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.4 * u)
    } else {
        canvas.drawText(text: "-- km", x: xL, y: yi + 330.0 * sy, size: 24.0 * u, weight: DashFontWeight.medium, color: rgba(160.0, 176.0, 198.0, 0.85 * alpha), align: DashTextAlign.left)
    }

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 350.0 * sy, width: xR - xL, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.12 * alpha))

    // 行程
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "行程 TRIP", x: xL, y: yi + 370.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.0 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: axFmtMMSS(s.displayedTripDurationSec), x: xR, y: yi + 370.0 * sy, size: 10.5 * u, weight: DashFontWeight.medium, color: rgba(150.0, 164.0, 186.0, 0.90 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 1.0 * u)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xL, y: yi + 396.0 * sy, size: 22.0 * u, weight: DashFontWeight.medium, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.4 * u)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "均速 \(roundInt(s.avgSpeedKmh)) km/h", x: xR, y: yi + 398.0 * sy, size: 11.0 * u, weight: DashFontWeight.medium, color: rgba(136.0, 150.0, 170.0, 0.92 * alpha), align: DashTextAlign.right)
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

// MARK: - 右翼

private func axRight(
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
    let xR = work.minX + 984.0 * sx
    let xL = work.minX + 772.0 * sx
    let wd = xR - xL
    let yi = work.minY + dy
    let green = rgba(46.0, 232.0, 158.0)
    let mutCol = rgba(126.0, 140.0, 160.0, 0.95 * alpha)

    canvas.drawText(text: "POWER", x: xR, y: yi + 58.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.right, kern: 3.4 * u)
    if hasPower {
        if isRegen {
            canvas.drawText(text: "kW", x: xR, y: yi + 112.0 * sy, size: 12.0 * u, weight: DashFontWeight.semibold, color: withAlpha(lightenColor(green, 0.25), alpha), align: DashTextAlign.right, kern: 0.6 * u)
            canvas.drawGradientText(text: "-\(fmt1(dAbs(kw)))", x: xR - 38.0 * sx, y: yi + 112.0 * sy, size: 50.0 * u, colors: [rgba(232.0, 255.0, 246.0, alpha), rgba(143.0, 245.0, 204.0, alpha), rgba(70.0, 220.0, 170.0, alpha)], glowColor: withAlpha(green, 0.30 * alpha), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false)
        } else {
            canvas.drawText(text: "kW", x: xR, y: yi + 112.0 * sy, size: 12.0 * u, weight: DashFontWeight.semibold, color: withAlpha(accent, alpha), align: DashTextAlign.right, kern: 0.6 * u)
            canvas.drawGradientText(text: fmt1(dAbs(kw)), x: xR - 38.0 * sx, y: yi + 112.0 * sy, size: 50.0 * u, colors: [rgba(255.0, 255.0, 255.0, alpha), rgba(236.0, 242.0, 250.0, alpha), rgba(186.0, 200.0, 222.0, alpha)], glowColor: withAlpha(accent, 0.30 * alpha), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false)
        }
    } else {
        canvas.drawText(text: "kW", x: xR, y: yi + 112.0 * sy, size: 12.0 * u, weight: DashFontWeight.semibold, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
        canvas.drawText(text: "--", x: xR - 38.0 * sx, y: yi + 112.0 * sy, size: 50.0 * u, weight: DashFontWeight.medium, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
    }

    // 细功率线（零位在 12%）
    if true {
        let zx = xL + wd * 0.12
        canvas.fillRect(rect: DashRect(x: xL, y: yi + 136.0 * sy, width: wd, height: dMax(1.0, 1.0 * sy)), color: rgba(228.0, 238.0, 250.0, 0.16 * alpha))
        if hasPower && isRegen {
            let f = dClamp(-kw / 1.5, 0.0, 1.0) * wd * 0.12
            canvas.fillRect(rect: DashRect(x: zx - f, y: yi + 135.0 * sy, width: dMax(2.0, f), height: 2.6 * sy), color: withAlpha(green, 0.96 * alpha))
            axDot(canvas, zx - f, yi + 136.3 * sy, 2.6 * u, rgba(232.0, 255.0, 246.0, 0.96 * alpha))
        }
        if hasPower && !isRegen {
            let f = dClamp(kw / 7.2, 0.0, 1.0) * wd * 0.88
            if f > 0.004 {
                canvas.fillRect(rect: DashRect(x: zx, y: yi + 135.0 * sy, width: f, height: 2.6 * sy), color: withAlpha(accent, 0.96 * alpha))
                axDot(canvas, zx + f, yi + 136.3 * sy, 2.8 * u, rgba(255.0, 255.0, 255.0, 0.96 * alpha))
            }
        }
        canvas.fillRect(rect: DashRect(x: zx - 0.6, y: yi + 131.0 * sy, width: 1.2, height: 10.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.50 * alpha))
    }
    canvas.drawText(text: "-1.5", x: xL, y: yi + 152.0 * sy, size: 8.0 * u, weight: DashFontWeight.semibold, color: rgba(120.0, 134.0, 156.0, 0.85 * alpha), align: DashTextAlign.left, kern: 0.6 * u)
    canvas.drawText(text: "+7.2 kW", x: xR, y: yi + 152.0 * sy, size: 8.0 * u, weight: DashFontWeight.semibold, color: rgba(120.0, 134.0, 156.0, 0.85 * alpha), align: DashTextAlign.right, kern: 0.6 * u)

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 172.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.12 * alpha))

    canvas.drawText(text: "MAX SPEED", x: xL, y: yi + 198.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.4 * u)
    canvas.drawText(text: "\(roundInt(s.maxSpeedKmh)) km/h", x: xR, y: yi + 198.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(238.0, 244.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    canvas.drawText(text: "AVG SPEED", x: xL, y: yi + 226.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.4 * u)
    canvas.drawText(text: "\(roundInt(s.avgSpeedKmh)) km/h", x: xR, y: yi + 226.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(238.0, 244.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    canvas.drawText(text: "LEAN ANGLE", x: xL, y: yi + 254.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.4 * u)
    canvas.drawText(text: "\(roundInt(dAbs(s.leanAngleDeg)))°", x: xR, y: yi + 254.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(238.0, 244.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 274.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.12 * alpha))

    if tireMix > 0.02 {
        canvas.drawText(text: "TIRE PRESSURE", x: xL, y: yi + 296.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * tireMix), align: DashTextAlign.left, kern: 2.4 * u)
        let tp = ctx.effectiveTires
        canvas.setFontDesign(design: DashFontDesign.standard)
        if let fp = tp.frontPressureBar {
            canvas.drawText(text: "前 \(fmt1(fp))", x: xL, y: yi + 322.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(238.0, 244.0, 252.0, tireMix), align: DashTextAlign.left)
        } else {
            canvas.drawText(text: "前 --", x: xL, y: yi + 322.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(150.0, 164.0, 186.0, tireMix), align: DashTextAlign.left)
        }
        if let rp = tp.rearPressureBar {
            canvas.drawText(text: "后 \(fmt1(rp))", x: xL + 92.0 * sx, y: yi + 322.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(238.0, 244.0, 252.0, tireMix), align: DashTextAlign.left)
        } else {
            canvas.drawText(text: "后 --", x: xL + 92.0 * sx, y: yi + 322.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(150.0, 164.0, 186.0, tireMix), align: DashTextAlign.left)
        }
        canvas.setFontDesign(design: DashFontDesign.mecha)
        canvas.drawText(text: "bar", x: xR, y: yi + 322.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(160.0, 176.0, 198.0, 0.85 * tireMix), align: DashTextAlign.right, kern: 0.8 * u)
    } else {
        canvas.drawText(text: "G-FORCE", x: xL, y: yi + 298.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.4 * u)
        canvas.drawText(text: "\(fmt2(s.longitudinalG)) G", x: xR, y: yi + 298.0 * sy, size: 14.5 * u, weight: DashFontWeight.medium, color: rgba(238.0, 244.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
        let zx = xL + wd * 0.5
        canvas.fillRect(rect: DashRect(x: xL, y: yi + 312.0 * sy, width: wd, height: dMax(1.0, 1.0 * sy)), color: rgba(228.0, 238.0, 250.0, 0.16 * alpha))
        let gval = s.longitudinalG
        let gcol = gval >= 0.0 ? accent : green
        let gf = dClamp(dAbs(gval) / 1.2, 0.0, 1.0) * wd * 0.5
        if gval >= 0.0 {
            canvas.fillRect(rect: DashRect(x: zx, y: yi + 311.0 * sy, width: dMax(2.0, gf), height: 2.2 * sy), color: withAlpha(gcol, 0.96 * alpha))
            axDot(canvas, zx + gf, yi + 312.1 * sy, 2.4 * u, rgba(255.0, 255.0, 255.0, 0.94 * alpha))
        } else {
            canvas.fillRect(rect: DashRect(x: zx - dMax(2.0, gf), y: yi + 311.0 * sy, width: dMax(2.0, gf), height: 2.2 * sy), color: withAlpha(gcol, 0.96 * alpha))
            axDot(canvas, zx - gf, yi + 312.1 * sy, 2.4 * u, rgba(255.0, 255.0, 255.0, 0.94 * alpha))
        }
        canvas.fillRect(rect: DashRect(x: zx - 0.6, y: yi + 308.0 * sy, width: 1.2, height: 8.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.50 * alpha))
        canvas.drawText(text: "PEAK POWER", x: xL, y: yi + 334.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.4 * u)
        canvas.drawText(text: "\(fmt1(s.peakPowerWatts / 1000.0)) kW", x: xR, y: yi + 334.0 * sy, size: 14.5 * u, weight: DashFontWeight.medium, color: rgba(238.0, 244.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    }

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 352.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.12 * alpha))

    let nitroPct = dClamp(s.nitro.levelPercent, 0.0, 100.0)
    canvas.drawText(text: "NITRO", x: xL, y: yi + 374.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 3.0 * u)
    canvas.drawText(text: "\(roundInt(nitroPct))%", x: xR, y: yi + 374.0 * sy, size: 11.0 * u, weight: DashFontWeight.semibold, color: rgba(120.0, 228.0, 255.0, 0.95 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    canvas.fillRect(rect: DashRect(x: xL, y: yi + 386.0 * sy, width: wd, height: dMax(1.0, 1.0 * sy)), color: rgba(110.0, 228.0, 255.0, 0.18 * alpha))
    if nitroPct > 1.0 {
        canvas.fillRect(rect: DashRect(x: xL, y: yi + 385.0 * sy, width: wd * nitroPct / 100.0, height: 2.5 * sy), color: rgba(120.0, 226.0, 255.0, 0.95 * alpha))
        axDot(canvas, xL + wd * nitroPct / 100.0, yi + 386.2 * sy, 2.6 * u, rgba(224.0, 248.0, 255.0, 0.96 * alpha))
    }
}

// MARK: - 中央表盘（发丝线轨道仪）

private func axDial(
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
    let white = rgba(255.0, 255.0, 255.0)
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let speed = dClamp(s.speedKmh, 0.0, scaleMax)
    let sweep = speed / scaleMax * 270.0
    let speedDeg = 135.0 + sweep
    let lean = dClamp(s.leanAngleDeg, -42.0, 42.0)
    let nitroMix = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let nitroOn = nitroMix > 0.35
    let delta = dClamp(ctx.fx.deltaSpeedFrac, 0.0, 1.0)

    canvas.save()
    canvas.translate(dx: cx, dy: cy)
    canvas.scale(sx: k, sy: k)

    axDot(canvas, 0.0, 0.0, 188.0, rgba(6.0, 7.0, 11.0, 0.72))

    // 外发丝环 + 扫角高亮弧
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 213.4, startDeg: 0.0, endDeg: 360.0, color: rgba(228.0, 238.0, 250.0, 0.34), lineWidth: 1.2, cap: DashLineCap.butt)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 213.4, startDeg: 135.0, endDeg: 405.0, color: withAlpha(accent, 0.62), lineWidth: 2.6, cap: DashLineCap.round)

    // 120 点轨道环
    var i = 0
    while i < 120 {
        let deg = toDouble(i) * 3.0
        let a = deg * axRad
        let inSweep = deg >= 135.0 && deg <= 405.0
        let major = i % 5 == 0
        let passed = inSweep && deg <= speedDeg + 0.01
        let rr = major ? 1.5 : 0.85
        let col = passed ? withAlpha(accent, major ? 0.95 : 0.60) : rgba(228.0, 238.0, 250.0, major ? 0.52 : 0.24)
        axDot(canvas, dCos(a) * 202.0, dSin(a) * 202.0, rr, col)
        i = i + 1
    }

    // 反旋虚线环 r=186
    let rot = 360.0 - dRem(t * 7.0, 360.0)
    let span = 270.0 / 48.0
    i = 0
    while i < 48 {
        let a0d = 135.0 + toDouble(i) * span + rot
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 186.0, startDeg: a0d, endDeg: a0d + span * 0.52, color: withAlpha(accent, 0.30), lineWidth: 1.6, cap: DashLineCap.butt)
        i = i + 1
    }

    // 刻度 135→405（动态映射 App 速度表满刻度）
    let frac = speed / scaleMax
    var v = 0
    while v <= 80 {
        let tFrac = toDouble(v) / 80.0
        let a = (135.0 + tFrac * 270.0) * axRad
        let passed = tFrac <= frac + 0.001
        let major = v % 10 == 0
        let mid = v % 5 == 0 && !major
        let rIn = major ? 150.0 : (mid ? 154.0 : 158.0)
        let rOut = 163.0
        var col = rgba(170.0, 186.0, 208.0, 0.22)
        var lw = 0.8
        if major {
            col = passed ? withAlpha(accent, 0.96) : rgba(228.0, 238.0, 250.0, 0.70)
            lw = 1.5
        } else if mid {
            col = passed ? withAlpha(accent, 0.66) : rgba(180.0, 194.0, 214.0, 0.36)
            lw = 1.1
        } else {
            if passed { col = withAlpha(accent, 0.42) }
        }
        axSeg(canvas, dCos(a) * rIn, dSin(a) * rIn, dCos(a) * rOut, dSin(a) * rOut, col, lw)
        v = v + 1
    }

    // 数字（动态适配 25/60/80/100/120）
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 65 ? 15 : 20)
    v = 0
    while v <= maxInt {
        let a = (135.0 + (toDouble(v) / scaleMax) * 270.0) * axRad
        let passed = toDouble(v) <= speed + 0.01
        let col = passed ? withAlpha(accent, 0.98) : rgba(214.0, 224.0, 238.0, 0.72)
        canvas.drawText(text: "\(v)", x: dCos(a) * 131.0, y: dSin(a) * 131.0, size: 13.0, weight: DashFontWeight.semibold, color: col, align: DashTextAlign.center, monoDigits: true, kern: 1.5)
        v = v + nStep
    }

    // 速度弧
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 171.0, startDeg: 135.0, endDeg: 405.0, color: rgba(200.0, 214.0, 234.0, 0.14), lineWidth: 1.6, cap: DashLineCap.round)
    if sweep > 0.4 {
        let tail = 8.0 + 30.0 * delta
        var si = 0
        while si < 7 {
            let f1 = dClamp(speedDeg - toDouble(si) * tail / 7.0, 135.0, speedDeg)
            let f0 = dClamp(speedDeg - toDouble(si + 1) * tail / 7.0, 135.0, speedDeg)
            if f1 > f0 {
                let fr = 1.0 - toDouble(si) / 7.0
                canvas.drawArc(cx: 0.0, cy: 0.0, radius: 171.0, startDeg: f0, endDeg: f1, color: withAlpha(accent, 0.30 * fr * fr), lineWidth: 2.2 + 2.6 * fr, cap: DashLineCap.round)
            }
            si = si + 1
        }
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 171.0, startDeg: 135.0, endDeg: speedDeg, color: withAlpha(accent, 0.16), lineWidth: 9.0, cap: DashLineCap.round)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 171.0, startDeg: 135.0, endDeg: speedDeg, color: withAlpha(accent, 0.98), lineWidth: 2.2, cap: DashLineCap.round)
        let sa = speedDeg * axRad
        axDot(canvas, dCos(sa) * 171.0, dSin(sa) * 171.0, 7.5, withAlpha(accent, 0.28))
        axDot(canvas, dCos(sa) * 171.0, dSin(sa) * 171.0, 3.0, rgba(255.0, 255.0, 255.0, 0.97))
    }

    // 发丝指针
    if true {
        let sa = speedDeg * axRad
        axSegR(canvas, dCos(sa) * 113.0, dSin(sa) * 113.0, dCos(sa) * 169.0, dSin(sa) * 169.0, withAlpha(accent, 0.72), 1.1)
        axSegR(canvas, dCos(sa) * 113.0, dSin(sa) * 113.0, dCos(sa) * 120.0, dSin(sa) * 120.0, withAlpha(accent, 0.95), 2.2)
    }

    // 底部氮气细弧（66→114）
    if true {
        let lv = dClamp(s.nitro.levelPercent, 0.0, 100.0) / 100.0
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 171.0, startDeg: 66.0, endDeg: 114.0, color: rgba(200.0, 214.0, 234.0, 0.14), lineWidth: 1.6, cap: DashLineCap.round)
        if lv > 0.005 {
            let nc = nitroOn ? rgba(214.0, 246.0, 255.0, 0.95) : rgba(120.0, 228.0, 255.0, 0.92)
            canvas.drawArc(cx: 0.0, cy: 0.0, radius: 171.0, startDeg: 66.0, endDeg: 66.0 + 48.0 * lv, color: nc, lineWidth: 2.2, cap: DashLineCap.round)
        }
        canvas.drawText(text: "NITRO \(roundInt(s.nitro.levelPercent))%", x: 0.0, y: 140.0, size: 8.5, weight: DashFontWeight.semibold, color: nitroOn ? rgba(214.0, 246.0, 255.0, 0.95) : rgba(132.0, 146.0, 168.0, 0.90), align: DashTextAlign.center, kern: 2.2)
    }

    // 内盘 r=108
    axDot(canvas, 0.0, 0.0, 108.0, rgba(8.0, 9.0, 14.0, 1.0))
    canvas.drawRadialGradient(cx: -22.0, cy: -28.0, radius: 104.0, colors: [rgba(34.0, 42.0, 60.0, 0.90), rgba(16.0, 20.0, 30.0, 0.50), rgba(8.0, 9.0, 14.0, 0.0)], locations: [0.04, 0.58, 1.0])
    axRing(canvas, 0.0, 0.0, 108.0, rgba(228.0, 238.0, 250.0, 0.22), 1.2)
    axRing(canvas, 0.0, 0.0, 99.0, rgba(255.0, 255.0, 255.0, 0.05), 1.0)
    axRing(canvas, 0.0, 0.0, 76.0, rgba(255.0, 255.0, 255.0, 0.06), 1.0)

    // 姿态地平线 r=72
    if true {
        let la = lean * axRad
        let hx = dCos(la)
        let hy = dSin(la)
        let px = -hy
        let py = hx
        axSeg(canvas, -hx * 72.0, -hy * 72.0, hx * 72.0, hy * 72.0, rgba(255.0, 255.0, 255.0, 0.13), 1.2)
        axDot(canvas, -hx * 72.0, -hy * 72.0, 2.0, withAlpha(accent, 0.72))
        axDot(canvas, hx * 72.0, hy * 72.0, 2.0, withAlpha(accent, 0.72))
        axSeg(canvas, hx * -22.0 - px * 4.0, hy * -22.0 - py * 4.0, hx * -22.0 + px * 4.0, hy * -22.0 + py * 4.0, rgba(255.0, 255.0, 255.0, 0.15), 1.0)
        axSeg(canvas, hx * 22.0 - px * 4.0, hy * 22.0 - py * 4.0, hx * 22.0 + px * 4.0, hy * 22.0 + py * 4.0, rgba(255.0, 255.0, 255.0, 0.15), 1.0)
        axSeg(canvas, 0.0, -80.0, 0.0, -72.0, withAlpha(accent, 0.55), 1.4)
    }

    // 文字
    let gk = strLen(gearName) > 8 ? 3.2 : 5.0
    canvas.drawText(text: gearName, x: 0.0, y: -82.0, size: 11.5, weight: DashFontWeight.semibold, color: withAlpha(accent, 0.95), align: DashTextAlign.center, kern: gk)
    if true {
        let half = toDouble(strLen(gearName)) * (11.5 * 0.62 + gk) * 0.5 + 10.0
        let len = dClamp(68.0 - half, 4.0, 22.0)
        axSegR(canvas, -half - len, -82.0, -half, -82.0, rgba(228.0, 238.0, 250.0, 0.22), 1.0)
        axSegR(canvas, half, -82.0, half + len, -82.0, rgba(228.0, 238.0, 250.0, 0.22), 1.0)
    }
    let isLock = (mode == -2 || mode == 0) && speed < 0.8
    let glyph = isLock ? axLockGlyph(mode) : "\(roundInt(speed))"
    if isLock {
        canvas.drawGradientText(text: glyph, x: 0.0, y: 4.0, size: 134.0, colors: [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.50), 1.0), withAlpha(accent, 1.0)], glowColor: withAlpha(accent, 0.34), skew: 0.0, align: DashTextAlign.center, kern: 0.0, horizontal: false)
    } else {
        canvas.drawGradientText(text: glyph, x: 0.0, y: 4.0, size: 134.0, colors: [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.50), 1.0), withAlpha(accent, 1.0)], glowColor: withAlpha(accent, 0.34), skew: 0.0, align: DashTextAlign.center, kern: 0.0, horizontal: false)
    }
    if isLock {
        canvas.drawText(text: axLockSub(mode), x: 0.0, y: 70.0, size: 10.5, weight: DashFontWeight.medium, color: withAlpha(accent, 0.96), align: DashTextAlign.center, kern: 5.5)
    } else {
        canvas.drawText(text: "KM/H", x: 0.0, y: 70.0, size: 10.5, weight: DashFontWeight.medium, color: withAlpha(accent, 0.85), align: DashTextAlign.center, kern: 5.5)
    }
    canvas.drawText(text: "AXIOM", x: 0.0, y: 90.0, size: 7.5, weight: DashFontWeight.semibold, color: rgba(170.0, 186.0, 210.0, 0.36), align: DashTextAlign.center, kern: 5.0)

    canvas.restore()
}

// MARK: - ZEEHO SPORT 过场：轨道收束（1.15s）

private func axCinema(canvas: DashCanvas, work: DashRect, sx: Double, sy: Double, u: Double, elapsed: Double) {
    let acc = rgba(255.0, 32.0, 62.0)
    let cx = work.minX + 512.0 * sx
    let cy = work.minY + 238.0 * sy
    var veil = 0.0
    var wmA = 0.0
    var cross = 0.0
    var rules = 0.0
    var kern = 26.0

    if elapsed < 0.28 {
        let p = elapsed / 0.28
        let e = smoothstep(p)
        veil = 0.97 * e
        wmA = dMin(1.0, p * 1.6)
        cross = e
        rules = 0.0
        kern = 26.0 - 10.0 * e
    } else if elapsed < 0.72 {
        let p = (elapsed - 0.28) / 0.44
        veil = 0.97
        wmA = 1.0
        cross = 1.0
        rules = dMin(1.0, p * 3.0)
        kern = 16.0 - 5.0 * p
    } else {
        let p = (elapsed - 0.72) / 0.43
        let e = smoothstep(p)
        veil = 0.97 * (1.0 - e)
        wmA = 1.0 - e
        cross = 1.0 - e
        rules = 1.0 - e
        kern = 11.0
    }
    if veil > 0.004 {
        canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(4.0, 5.0, 8.0, veil))
    }

    // 扩散细环
    let ph = elapsed / 1.15
    var j = 0
    while j < 3 {
        let f = dRem(ph * 1.25 + toDouble(j) * 0.3, 1.0)
        let rr = (42.0 + f * 300.0) * u
        let aa = (1.0 - f) * 0.42 * wmA
        if aa > 0.01 {
            canvas.drawArc(cx: cx, cy: cy, radius: rr, startDeg: 0.0, endDeg: 360.0, color: withAlpha(acc, aa), lineWidth: 1.3 * u, cap: DashLineCap.butt)
        }
        j = j + 1
    }

    // 十字丝
    if cross > 0.01 {
        let hw = (110.0 + cross * 330.0) * sx
        let vh = (54.0 + cross * 170.0) * sy
        canvas.drawLine(x1: cx - hw, y1: cy, x2: cx - 70.0 * sx, y2: cy, color: rgba(228.0, 238.0, 250.0, 0.30), width: 1.0 * u, cap: DashLineCap.round)
        canvas.drawLine(x1: cx + 70.0 * sx, y1: cy, x2: cx + hw, y2: cy, color: rgba(228.0, 238.0, 250.0, 0.30), width: 1.0 * u, cap: DashLineCap.round)
        canvas.drawLine(x1: cx, y1: cy - vh, x2: cx, y2: cy - 56.0 * sy, color: rgba(228.0, 238.0, 250.0, 0.22), width: 1.0 * u, cap: DashLineCap.round)
        canvas.drawLine(x1: cx, y1: cy + 56.0 * sy, x2: cx, y2: cy + vh, color: rgba(228.0, 238.0, 250.0, 0.22), width: 1.0 * u, cap: DashLineCap.round)
        axDot(canvas, cx, cy, 2.2 * u, withAlpha(acc, 0.9 * cross))
    }

    if wmA > 0.01 {
        canvas.drawText(text: "M O D E  0 4", x: cx, y: cy - 66.0 * sy, size: 9.0 * u, weight: DashFontWeight.semibold, color: rgba(228.0, 238.0, 250.0, 0.55 * wmA), align: DashTextAlign.center, kern: 4.0 * u)
        canvas.drawGradientText(text: "ZEEHO", x: cx, y: cy - 8.0 * sy, size: 58.0 * u, colors: [rgba(248.0, 250.0, 255.0, wmA), rgba(212.0, 222.0, 238.0, wmA)], glowColor: withAlpha(acc, 0.42 * wmA), skew: 0.0, align: DashTextAlign.center, kern: kern * u, horizontal: false)
        canvas.drawText(text: "S P O R T", x: cx, y: cy + 38.0 * sy, size: 15.0 * u, weight: DashFontWeight.semibold, color: withAlpha(acc, wmA), align: DashTextAlign.center, kern: 8.0 * u)
        if rules > 0.01 {
            let rw = 200.0 * rules * sx
            axSegR(canvas, cx - rw - 24.0 * sx, cy + 52.0 * sy, cx - 24.0 * sx, cy + 52.0 * sy, withAlpha(acc, 0.70 * wmA), 1.4 * u)
            axSegR(canvas, cx + 24.0 * sx, cy + 52.0 * sy, cx + rw + 24.0 * sx, cy + 52.0 * sy, withAlpha(acc, 0.70 * wmA), 1.4 * u)
        }
    }
}

// MARK: - 专属氮气：引力透镜

public func drawAxiomNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }
    let sp = ctx.screen
    let mode = axModeFromGear(ctx.s.vehicleGear)
    let accent = axAccent(mode)
    let base = mixColor(rgba(110.0, 232.0, 255.0), accent, 0.08)
    let hi = mixColor(rgba(255.0, 255.0, 255.0), base, 0.12)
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

    // 上下发丝线
    canvas.fillLinearGradient(rect: DashRect(x: x0, y: y0 + 5.0 * sy, width: wW, height: 1.4 * sy), x1: x0, y1: y0, x2: x1, y2: y0, colors: [withAlpha(base, 0.0), withAlpha(base, 0.85 * mix * pulse), withAlpha(base, 0.0)], locations: [0.0, 0.5, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: x0, y: y1 - 6.4 * sy, width: wW, height: 1.4 * sy), x1: x0, y1: y0, x2: x1, y2: y0, colors: [withAlpha(base, 0.0), withAlpha(base, 0.85 * mix * pulse), withAlpha(base, 0.0)], locations: [0.0, 0.5, 1.0])

    // 四角角标
    let ins = 15.0
    let arm = 26.0
    let cc = withAlpha(base, 0.85 * mix * pulse)
    canvas.drawLine(x1: x0 + (ins + arm) * sx, y1: y0 + ins * sy, x2: x0 + ins * sx, y2: y0 + ins * sy, color: cc, width: 1.6 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + ins * sx, y1: y0 + ins * sy, x2: x0 + ins * sx, y2: y0 + (ins + arm) * sy, color: cc, width: 1.6 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - (ins + arm) * sx, y1: y0 + ins * sy, x2: x1 - ins * sx, y2: y0 + ins * sy, color: cc, width: 1.6 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - ins * sx, y1: y0 + ins * sy, x2: x1 - ins * sx, y2: y0 + (ins + arm) * sy, color: cc, width: 1.6 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + (ins + arm) * sx, y1: y1 - ins * sy, x2: x0 + ins * sx, y2: y1 - ins * sy, color: cc, width: 1.6 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + ins * sx, y1: y1 - ins * sy, x2: x0 + ins * sx, y2: y1 - (ins + arm) * sy, color: cc, width: 1.6 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - (ins + arm) * sx, y1: y1 - ins * sy, x2: x1 - ins * sx, y2: y1 - ins * sy, color: cc, width: 1.6 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - ins * sx, y1: y1 - ins * sy, x2: x1 - ins * sx, y2: y1 - (ins + arm) * sy, color: cc, width: 1.6 * u, cap: DashLineCap.butt)

    // 5 层马赫细环
    var j = 0
    while j < 5 {
        let ph = dRem(t * 0.6 + toDouble(j) * 0.2, 1.0)
        let rr = dialR - 8.0 * u + ph * 120.0 * u
        let ff = 1.0 - ph
        canvas.drawArc(cx: dialCx, cy: dialCy, radius: rr, startDeg: 0.0, endDeg: 360.0, color: withAlpha(base, ff * ff * 0.52 * mix), lineWidth: (2.2 * ff + 0.4) * u, cap: DashLineCap.butt)
        j = j + 1
    }

    // 表圈发丝脉冲
    let bz = dialR * (213.4 / 215.0)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: bz, startDeg: 0.0, endDeg: 360.0, color: withAlpha(base, 0.16 * mix * pulse), lineWidth: 10.0 * u, cap: DashLineCap.butt)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: bz, startDeg: 0.0, endDeg: 360.0, color: withAlpha(hi, 0.92 * mix * pulse), lineWidth: 2.0 * u, cap: DashLineCap.butt)

    // 轨道粒子（沿 202 点环加速绕行）
    let orR = dialR * (202.0 / 215.0)
    var pi = 0
    while pi < 3 {
        let deg = t * 220.0 + toDouble(pi) * 120.0
        let a = deg * axRad
        canvas.drawArc(cx: dialCx, cy: dialCy, radius: orR, startDeg: deg - 19.5, endDeg: deg, color: withAlpha(base, 0.55 * mix), lineWidth: 2.0 * u, cap: DashLineCap.round)
        axDot(canvas, dialCx + dCos(a) * orR, dialCy + dSin(a) * orR, 7.0 * u, withAlpha(base, 0.22 * mix))
        axDot(canvas, dialCx + dCos(a) * orR, dialCy + dSin(a) * orR, 3.0 * u, withAlpha(hi, 0.95 * mix))
        pi = pi + 1
    }

    // 径向刻度爆发
    let r1 = dialR + 9.0 * u
    var ri = 0
    while ri < 32 {
        let a = (toDouble(ri) * 11.25 + t * 14.0) * axRad
        let ln = (ri % 2 == 0 ? 16.0 : 8.0) * (0.6 + 0.4 * pulse) * u
        axSegR(canvas, dialCx + dCos(a) * r1, dialCy + dSin(a) * r1, dialCx + dCos(a) * (r1 + ln), dialCy + dSin(a) * (r1 + ln), withAlpha(mixColor(base, hi, 0.4), 0.48 * mix * pulse), 1.2 * u)
        ri = ri + 1
    }

    // 两侧细速度线（8 条）
    var i = 0
    while i < 8 {
        let left = i % 2 == 0
        let seed = dRem(toDouble(i) * 0.6180339, 1.0)
        let yy = y0 + (30.0 + seed * 420.0) * sy
        let ph = dRem(t * 0.7 + seed * 2.3, 1.0)
        let len = (70.0 + toDouble((i * 41) % 80)) * sx
        let aa = dSin(ph * axPi) * 0.42 * mix * (0.5 + 0.5 * pulse)
        if aa > 0.012 {
            if left {
                let hd = dialCx - dialR - 20.0 * sx - ph * 310.0 * sx
                axSegR(canvas, hd, yy, hd - len, yy, withAlpha(mixColor(base, hi, 0.4), aa), 1.2 * u)
            } else {
                let hd = dialCx + dialR + 20.0 * sx + ph * 310.0 * sx
                axSegR(canvas, hd, yy, hd + len, yy, withAlpha(mixColor(base, hi, 0.4), aa), 1.2 * u)
            }
        }
        i = i + 1
    }

    // 底部氮气弧增亮
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: dialR * (171.0 / 215.0), startDeg: 66.0, endDeg: 114.0, color: withAlpha(hi, 0.85 * mix * (0.5 + 0.5 * pulse)), lineWidth: 2.0 * u, cap: DashLineCap.round)

    canvas.restore()
}

// MARK: - 主入口

public func drawAxiomTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "axiom", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let mode = axMode(ctx)
    let isSport = mode == 4
    let accent = axAccent(mode)
    let gearName = axName(mode)
    let gearRaw = axRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: axPalette.bgPrimary)
    canvas.drawRadialGlow(cx: dialCx, cy: dialCy, radius: 460.0 * u, innerColor: withAlpha(accent, 0.042), outerColor: withAlpha(accent, 0.0))
    canvas.fillLinearGradient(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: 54.0 * sy), x1: work.minX, y1: work.minY, x2: work.minX, y2: work.minY + 54.0 * sy, colors: [rgba(0.0, 0.0, 0.0, 0.26), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: work.minX, y: work.maxY - 54.0 * sy, width: work.width, height: 54.0 * sy), x1: work.minX, y1: work.maxY - 54.0 * sy, x2: work.minX, y2: work.maxY, colors: [rgba(0.0, 0.0, 0.0, 0.0), rgba(0.0, 0.0, 0.0, 0.30)], locations: [0.0, 1.0])
    axCorners(canvas, work, sx, sy, 0.15 + 0.03 * dSin(t * 1.3))

    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()

    let leftAlpha = 1.0 - musicMix
    if leftAlpha > 0.02 {
        axLeft(canvas, work, sx, sy, u, ctx, s, accent, gearName, gearRaw, leftAlpha, -10.0 * sy * musicMix)
        axRight(canvas, work, sx, sy, u, ctx, s, accent, hasPower, kw, isRegen, tireMix, leftAlpha, -10.0 * sy * musicMix)
    }
    if musicMix > 0.02 {
        axMedia(canvas, work, sx, sy, u, ctx, s, accent, musicMix, t)
        axStrip(canvas, work, sx, sy, u, ctx, s, accent, gearName, hasPower, kw, isRegen, musicMix, t)
    }

    axDial(canvas, ctx, s, accent, dialCx, dialCy, dialR, mode, gearName, gearRaw, hasPower, kw, isRegen, musicMix, t)

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.15 {
        axCinema(canvas, work, sx, sy, u, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}
