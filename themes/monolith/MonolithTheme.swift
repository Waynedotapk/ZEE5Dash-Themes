// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// MONOLITH v1.0 — Gate-Tunnel Industrial Cluster for ZEEHO AE5i (1024x480)
// 30 thick shutter slabs ringing the dial · inner precision arc · embossed nameplates
// chunky block telemetry · shutter-close sport cinema · overload-wave nitro

import Foundation

// @ninebot-theme
// id: monolith
// name: MONOLITH
// shortTag: MONOLITH
// subtitle: 闸门隧道工业盘 · 30 块闸板光圈 · 精密内弧 · 铭牌标签 · 过载波氮气
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: industrial, mechanical, gear, music
// entry: drawMonolithTheme
// nitroEntry: drawMonolithNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let moRad: Double = 0.017453292519943295
private let moTau: Double = 6.283185307179586
private let moPi: Double = 3.141592653589793

private let moPalette = DashThemePalette(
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

private func moModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func moMode(_ ctx: DashThemeContext) -> Int {
    return moModeFromGear(ctx.effectiveGear)
}

private func moAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func moName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func moRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func moLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func moLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func moLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func moMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func moMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func moFmtMMSS(_ totalSec: Double) -> String {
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



private func moPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func moPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func moSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func moSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func moDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func moRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func moTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func moQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func moQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func moHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func moSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        moPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                moPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            moPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func moSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        moQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            moQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func moBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func moBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        moQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            moQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            moQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}


// MARK: - 音乐舞台（三区之左：封面 + 歌名 + 大字蓝牙歌词）

private func moMedia(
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

    canvas.drawText(text: "NOW PLAYING", x: x0, y: y0 + 52.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: withAlpha(accent, 0.95 * alpha), align: DashTextAlign.left, kern: 2.6 * u)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "蓝牙歌词", x: x0 + 106.0 * sx, y: y0 + 52.0 * sy, size: 10.0 * u, weight: DashFontWeight.medium, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.left, kern: 1.0 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)

    var ei = 0
    while ei < 5 {
        let eh = 4.0 + 11.0 * dAbs(dSin(t * 3.2 + toDouble(ei) * 1.35))
        moPill(canvas, x0 + (352.0 + toDouble(ei) * 7.0) * sx, y0 + (60.0 - eh) * sy, 3.0 * sx, eh * sy, 1.5 * sx, withAlpha(accent, 0.85 * alpha))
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
    canvas.fillRect(rect: DashRect(x: ax, y: ay - 5.0 * sy, width: 44.0 * sx, height: 2.4 * sy), color: withAlpha(accent, 0.95 * alpha))
    canvas.fillRect(rect: DashRect(x: ax, y: ay - 4.2 * sy, width: asz - 36.0 * sx, height: 1.0 * sy), color: rgba(255.0, 255.0, 255.0, 0.18 * alpha))
    canvas.fillRect(rect: DashRect(x: ax + asz - 16.0 * sx, y: ay + asz + 2.5 * sy, width: 16.0 * sx, height: 2.4 * sy), color: withAlpha(accent, 0.95 * alpha))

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
    canvas.drawText(text: moFmtMMSS(s.mediaDurationSec * prog), x: px0, y: y0 + 165.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 155.0, 176.0, 0.90 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.6 * u)
    canvas.drawText(text: moFmtMMSS(s.mediaDurationSec), x: px0 + pw, y: y0 + 165.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 155.0, 176.0, 0.90 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u)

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
    moPill(canvas, x0, y0 + 244.0 * sy, 5.0 * sx, 86.0 * sy, 2.5 * sx, withAlpha(accent, 0.95 * alpha))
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

private func moStrip(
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
        let bgap = 3.0 * sx
        let bw = (wd - bgap * 4.0) / 5.0
        var bi = 0
        while bi < 5 {
            let bx = xL + toDouble(bi) * (bw + bgap)
            canvas.fillRect(rect: DashRect(x: bx, y: y0 + 124.0 * sy, width: bw, height: 12.0 * sy), color: rgba(28.0, 35.0, 48.0, 0.95 * alpha))
            let f = dClamp(batFrac * 5.0 - toDouble(bi), 0.0, 1.0)
            if f > 0.02 {
                canvas.fillRect(rect: DashRect(x: bx, y: y0 + 124.0 * sy, width: bw * f, height: 12.0 * sy), color: withAlpha(barCol, 0.95 * alpha))
            }
            bi = bi + 1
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
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 240.0 * sy, width: wd, height: 12.0 * sy), color: rgba(26.0, 33.0, 46.0, 0.95 * alpha))
    if hasPower && isRegen {
        let f = dClamp(-kw / 1.5, 0.0, 1.0) * wd * 0.12
        canvas.fillRect(rect: DashRect(x: xL + wd * 0.12 - f, y: y0 + 240.0 * sy, width: dMax(2.0, f), height: 12.0 * sy), color: withAlpha(green, 0.95 * alpha))
    } else if hasPower {
        let f = dClamp(kw / 7.2, 0.0, 1.0) * wd * 0.88
        if f > 0.004 {
            canvas.fillRect(rect: DashRect(x: xL + wd * 0.12, y: y0 + 240.0 * sy, width: f, height: 12.0 * sy), color: withAlpha(accent, 0.95 * alpha))
        }
    }
    let pzx = xL + wd * 0.12
    canvas.fillRect(rect: DashRect(x: pzx - 0.8, y: y0 + 237.0 * sy, width: 1.6, height: 18.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.5 * alpha))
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
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 361.0 * sy, width: wd, height: 7.0 * sy), color: rgba(26.0, 33.0, 46.0, 0.95 * alpha))
    if nitroPct > 1.0 {
        canvas.fillRect(rect: DashRect(x: xL, y: y0 + 361.0 * sy, width: wd * nitroPct / 100.0, height: 7.0 * sy), color: rgba(120.0, 224.0, 255.0, 0.95 * alpha))
    }
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 382.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 6. TRIP
    canvas.drawText(text: "TRIP", x: xL, y: y0 + 402.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xR, y: y0 + 402.0 * sy, size: 13.0 * u, weight: DashFontWeight.heavy, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
}

// ============================================================================
// MONOLITH — 闸门隧道工业表盘（30 块闸板光圈 · 精密内弧 · 铭牌标签 · 过载波氮气）
// ============================================================================

// 压印铭牌标签（深色底板 + 2.6px 档位色左标）
private func moPlate(canvas: DashCanvas, x: Double, y: Double, text: String, rightAlign: Bool, alpha: Double, accent: DashColor) {
    let tw = toDouble(strLen(text)) * 7.9 + 20.0
    let bx = rightAlign ? x - tw : x
    canvas.fillRect(rect: DashRect(x: bx, y: y - 8.5, width: tw, height: 17.0), color: rgba(18.0, 22.0, 31.0, 0.96 * alpha))
    canvas.drawLine(x1: bx + 0.5, y1: y - 8.0, x2: bx + tw - 0.5, y2: y - 8.0, color: rgba(160.0, 178.0, 204.0, 0.16 * alpha), width: 1.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: bx + 0.5, y1: y + 8.0, x2: bx + tw - 0.5, y2: y + 8.0, color: rgba(160.0, 178.0, 204.0, 0.16 * alpha), width: 1.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: bx + 0.5, y1: y - 8.0, x2: bx + 0.5, y2: y + 8.0, color: rgba(160.0, 178.0, 204.0, 0.16 * alpha), width: 1.0, cap: DashLineCap.butt)
    canvas.drawLine(x1: bx + tw - 0.5, y1: y - 8.0, x2: bx + tw - 0.5, y2: y + 8.0, color: rgba(160.0, 178.0, 204.0, 0.16 * alpha), width: 1.0, cap: DashLineCap.butt)
    canvas.fillRect(rect: DashRect(x: bx, y: y - 8.5, width: 2.6, height: 17.0), color: withAlpha(accent, 0.95 * alpha))
    canvas.drawText(text: text, x: bx + 12.0, y: y, size: 9.5, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 2.2)
}

// MARK: - 左翼

private func moLeft(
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
    let xR = work.minX + 250.0 * sx
    let wd = xR - xL
    let yi = work.minY + dy
    let white = rgba(255.0, 255.0, 255.0)
    let mutCol = rgba(126.0, 140.0, 160.0, 0.95 * alpha)
    let railCol = rgba(18.0, 22.0, 31.0, 0.96 * alpha)

    moPlate(canvas, xL, yi + 58.0 * sy, "MODE", false, alpha, accent)
    if gearRaw >= 1 {
        moPlate(canvas, xR, yi + 58.0 * sy, "GEAR \(gearRaw)/4", true, alpha, accent)
    }

    let gl = strLen(gearName)
    let gs = gl <= 6 ? 30.0 : (gl <= 8 ? 25.0 : 22.0)
    canvas.drawText(text: gearName, x: xL, y: yi + 96.0 * sy, size: gs * u, weight: DashFontWeight.heavy, color: withAlpha(mixColor(accent, white, 0.08), alpha), align: DashTextAlign.left, kern: 0.8 * u)

    // 4 格块状档位条
    var pi = 0
    while pi < 4 {
        let on = gearRaw >= 1 && pi < gearRaw
        let bx = xL + toDouble(pi) * 40.0 * sx
        canvas.fillRect(rect: DashRect(x: bx, y: yi + 111.0 * sy, width: 34.0 * sx, height: 7.0 * sy), color: on ? withAlpha(accent, 0.96 * alpha) : rgba(24.0, 29.0, 40.0, 0.95 * alpha))
        if on {
            canvas.fillRect(rect: DashRect(x: bx, y: yi + 111.0 * sy, width: 34.0 * sx, height: 1.6 * sy), color: withAlpha(lightenColor(accent, 0.45), 0.55 * alpha))
        }
        pi = pi + 1
    }

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 134.0 * sy, width: wd, height: 2.0 * sy), color: railCol)
    canvas.fillRect(rect: DashRect(x: xL, y: yi + 134.0 * sy, width: 30.0 * sx, height: 2.0 * sy), color: withAlpha(accent, 0.95 * alpha))

    // 时钟
    canvas.drawText(text: snapshotClockText(s), x: xL, y: yi + 178.0 * sy, size: 46.0 * u, weight: DashFontWeight.heavy, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8 * u)
    let src = sourceIndicator(s: s, darkStyle: true)
    canvas.drawText(text: src.label, x: xR, y: yi + 166.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: withAlpha(src.color, 0.95 * alpha), align: DashTextAlign.right, kern: 1.6 * u)

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 204.0 * sy, width: wd, height: 2.0 * sy), color: railCol)
    canvas.fillRect(rect: DashRect(x: xL, y: yi + 204.0 * sy, width: 30.0 * sx, height: 2.0 * sy), color: withAlpha(accent, 0.95 * alpha))

    // 电量
    moPlate(canvas, xL, yi + 226.0 * sy, "BATTERY", false, alpha, accent)
    if let vt = ctx.battery.voltageText {
        canvas.drawText(text: vt, x: xR, y: yi + 226.0 * sy, size: 13.0 * u, weight: DashFontWeight.semibold, color: rgba(206.0, 220.0, 238.0, 0.90 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u)
    }
    let low = ctx.battery.hasData && (ctx.battery.percent ?? 0) <= 20
    let barCol = low ? rgba(255.0, 72.0, 88.0) : accent
    if ctx.battery.hasData {
        canvas.drawGradientText(text: ctx.battery.percentText, x: xL, y: yi + 262.0 * sy, size: 40.0 * u, colors: low ? [rgba(255.0, 120.0, 132.0, alpha), rgba(255.0, 72.0, 88.0, alpha)] : [rgba(255.0, 255.0, 255.0, 0.97 * alpha), rgba(190.0, 204.0, 224.0, alpha)], glowColor: withAlpha(barCol, 0.26 * alpha), skew: 0.0, align: DashTextAlign.left, kern: 0.4 * u, horizontal: false)
    } else {
        canvas.drawText(text: "--", x: xL, y: yi + 262.0 * sy, size: 40.0 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.9 * alpha), align: DashTextAlign.left)
    }
    // 5 格厚块电量
    if true {
        let gap = 3.0 * sx
        let bw = (wd - gap * 4.0) / 5.0
        let by = yi + 283.0 * sy
        let bh = 11.0 * sy
        let pct = toDouble(ctx.battery.percent ?? 0)
        var bi = 0
        while bi < 5 {
            let bx = xL + toDouble(bi) * (bw + gap)
            canvas.fillRect(rect: DashRect(x: bx, y: by, width: bw, height: bh), color: rgba(24.0, 29.0, 40.0, 0.95 * alpha))
            let f = dClamp(pct / 20.0 - toDouble(bi), 0.0, 1.0)
            if f > 0.02 {
                canvas.fillRect(rect: DashRect(x: bx, y: by, width: bw * f, height: bh), color: withAlpha(barCol, 0.95 * alpha))
                canvas.fillRect(rect: DashRect(x: bx, y: by, width: bw * f, height: 1.6 * sy), color: withAlpha(lightenColor(barCol, 0.4), 0.5 * alpha))
            }
            bi = bi + 1
        }
    }

    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "续航 RANGE", x: xL, y: yi + 307.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.2 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "EST.", x: xR, y: yi + 307.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(140.0, 154.0, 176.0, 0.85 * alpha), align: DashTextAlign.right, kern: 1.8 * u)
    if let rk = s.vehicleRangeKm {
        canvas.drawText(text: "\(fmt0(rk)) km", x: xL, y: yi + 331.0 * sy, size: 22.0 * u, weight: DashFontWeight.bold, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.4 * u)
    } else {
        canvas.drawText(text: "-- km", x: xL, y: yi + 331.0 * sy, size: 22.0 * u, weight: DashFontWeight.bold, color: rgba(160.0, 176.0, 198.0, 0.85 * alpha), align: DashTextAlign.left)
    }

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 351.0 * sy, width: wd, height: 2.0 * sy), color: railCol)
    canvas.fillRect(rect: DashRect(x: xL, y: yi + 351.0 * sy, width: 30.0 * sx, height: 2.0 * sy), color: withAlpha(accent, 0.95 * alpha))

    moPlate(canvas, xL, yi + 371.0 * sy, "TRIP", false, alpha, accent)
    canvas.drawText(text: moFmtMMSS(s.displayedTripDurationSec), x: xR, y: yi + 371.0 * sy, size: 11.0 * u, weight: DashFontWeight.semibold, color: rgba(150.0, 164.0, 186.0, 0.92 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 1.0 * u)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xL, y: yi + 397.0 * sy, size: 21.0 * u, weight: DashFontWeight.bold, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.4 * u)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "均速 \(roundInt(s.avgSpeedKmh)) km/h", x: xR, y: yi + 398.0 * sy, size: 11.0 * u, weight: DashFontWeight.medium, color: rgba(136.0, 150.0, 170.0, 0.92 * alpha), align: DashTextAlign.right)
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

// MARK: - 右翼

private func moRight(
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
    let xL = work.minX + 768.0 * sx
    let wd = xR - xL
    let yi = work.minY + dy
    let green = rgba(46.0, 232.0, 158.0)
    let mutCol = rgba(126.0, 140.0, 160.0, 0.95 * alpha)
    let railCol = rgba(18.0, 22.0, 31.0, 0.96 * alpha)

    moPlate(canvas, xR, yi + 58.0 * sy, "POWER", true, alpha, accent)
    if hasPower {
        if isRegen {
            canvas.drawText(text: "kW", x: xR, y: yi + 112.0 * sy, size: 14.0 * u, weight: DashFontWeight.bold, color: withAlpha(lightenColor(green, 0.25), alpha), align: DashTextAlign.right, kern: 0.4 * u)
            canvas.drawGradientText(text: "-\(fmt1(dAbs(kw)))", x: xR - 36.0 * sx, y: yi + 112.0 * sy, size: 50.0 * u, colors: [rgba(232.0, 255.0, 246.0, alpha), rgba(143.0, 245.0, 204.0, alpha), rgba(70.0, 220.0, 170.0, alpha)], glowColor: withAlpha(green, 0.30 * alpha), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false)
        } else {
            canvas.drawText(text: "kW", x: xR, y: yi + 112.0 * sy, size: 14.0 * u, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.right, kern: 0.4 * u)
            canvas.drawGradientText(text: fmt1(dAbs(kw)), x: xR - 36.0 * sx, y: yi + 112.0 * sy, size: 50.0 * u, colors: [rgba(255.0, 255.0, 255.0, alpha), rgba(238.0, 244.0, 252.0, alpha), rgba(188.0, 202.0, 224.0, alpha)], glowColor: withAlpha(accent, 0.30 * alpha), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false)
        }
    } else {
        canvas.drawText(text: "kW", x: xR, y: yi + 112.0 * sy, size: 14.0 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
        canvas.drawText(text: "--", x: xR - 36.0 * sx, y: yi + 112.0 * sy, size: 50.0 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
    }

    moBiBarH(canvas, xL, yi + 136.0 * sy, wd, 12.0 * sy, 36, 6, kw, alpha, accent, green, 2.0 * sx, 0.0)
    canvas.drawText(text: "-1.5", x: xL, y: yi + 160.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(120.0, 134.0, 156.0, 0.85 * alpha), align: DashTextAlign.left, kern: 0.6 * u)
    canvas.drawText(text: "+7.2 kW", x: xR, y: yi + 160.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(120.0, 134.0, 156.0, 0.85 * alpha), align: DashTextAlign.right, kern: 0.6 * u)

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 176.0 * sy, width: wd, height: 2.0 * sy), color: railCol)
    canvas.fillRect(rect: DashRect(x: xL, y: yi + 176.0 * sy, width: 30.0 * sx, height: 2.0 * sy), color: withAlpha(accent, 0.95 * alpha))

    canvas.drawText(text: "MAX SPEED", x: xL, y: yi + 200.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(s.maxSpeedKmh)) km/h", x: xR, y: yi + 200.0 * sy, size: 15.0 * u, weight: DashFontWeight.bold, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    canvas.drawText(text: "AVG SPEED", x: xL, y: yi + 226.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(s.avgSpeedKmh)) km/h", x: xR, y: yi + 226.0 * sy, size: 15.0 * u, weight: DashFontWeight.bold, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    canvas.drawText(text: "LEAN ANGLE", x: xL, y: yi + 252.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(dAbs(s.leanAngleDeg)))°", x: xR, y: yi + 252.0 * sy, size: 15.0 * u, weight: DashFontWeight.bold, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 270.0 * sy, width: wd, height: 2.0 * sy), color: railCol)
    canvas.fillRect(rect: DashRect(x: xL, y: yi + 270.0 * sy, width: 30.0 * sx, height: 2.0 * sy), color: withAlpha(accent, 0.95 * alpha))

    if tireMix > 0.02 {
        canvas.drawText(text: "TIRE PRESSURE", x: xL, y: yi + 292.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * tireMix), align: DashTextAlign.left, kern: 2.0 * u)
        let tp = ctx.effectiveTires
        canvas.setFontDesign(design: DashFontDesign.standard)
        if let fp = tp.frontPressureBar {
            canvas.drawText(text: "前 \(fmt1(fp))", x: xL, y: yi + 318.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(236.0, 242.0, 252.0, tireMix), align: DashTextAlign.left)
        } else {
            canvas.drawText(text: "前 --", x: xL, y: yi + 318.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(150.0, 164.0, 186.0, tireMix), align: DashTextAlign.left)
        }
        if let rp = tp.rearPressureBar {
            canvas.drawText(text: "后 \(fmt1(rp))", x: xL + 94.0 * sx, y: yi + 318.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(236.0, 242.0, 252.0, tireMix), align: DashTextAlign.left)
        } else {
            canvas.drawText(text: "后 --", x: xL + 94.0 * sx, y: yi + 318.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(150.0, 164.0, 186.0, tireMix), align: DashTextAlign.left)
        }
        canvas.setFontDesign(design: DashFontDesign.mecha)
        canvas.drawText(text: "bar", x: xR, y: yi + 318.0 * sy, size: 10.0 * u, weight: DashFontWeight.semibold, color: rgba(160.0, 176.0, 198.0, 0.85 * tireMix), align: DashTextAlign.right, kern: 0.8 * u)
    } else {
        canvas.drawText(text: "G-FORCE", x: xL, y: yi + 292.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
        canvas.drawText(text: "\(fmt2(s.longitudinalG)) G", x: xR, y: yi + 292.0 * sy, size: 14.5 * u, weight: DashFontWeight.bold, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
        let n = 20
        let gap = 2.0 * sx
        let bw = (wd - gap * 19.0) / 20.0
        let by = yi + 304.0 * sy
        let bh = 7.0 * sy
        var gi = 0
        while gi < n {
            canvas.fillRect(rect: DashRect(x: xL + toDouble(gi) * (bw + gap), y: by, width: bw, height: bh), color: rgba(24.0, 29.0, 40.0, 0.95 * alpha))
            gi = gi + 1
        }
        let gval = s.longitudinalG
        let gcol = gval >= 0.0 ? accent : green
        let gcnt = roundInt(dClamp(dAbs(gval) / 1.2, 0.0, 1.0) * 10.0)
        var gj = 0
        while gj < gcnt {
            let gidx = gval >= 0.0 ? (10 + gj) : (9 - gj)
            canvas.fillRect(rect: DashRect(x: xL + toDouble(gidx) * (bw + gap), y: by, width: bw, height: bh), color: withAlpha(gcol, 0.95 * alpha))
            gj = gj + 1
        }
        canvas.fillRect(rect: DashRect(x: xL + wd * 0.5 - 0.7, y: by - 3.0 * sy, width: 1.4, height: bh + 6.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.50 * alpha))
        canvas.drawText(text: "PEAK POWER", x: xL, y: yi + 330.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
        canvas.drawText(text: "\(fmt1(s.peakPowerWatts / 1000.0)) kW", x: xR, y: yi + 330.0 * sy, size: 14.5 * u, weight: DashFontWeight.bold, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    }

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 350.0 * sy, width: wd, height: 2.0 * sy), color: railCol)
    canvas.fillRect(rect: DashRect(x: xL, y: yi + 350.0 * sy, width: 30.0 * sx, height: 2.0 * sy), color: withAlpha(accent, 0.95 * alpha))

    let nitroPct = dClamp(s.nitro.levelPercent, 0.0, 100.0)
    moPlate(canvas, xL, yi + 372.0 * sy, "NITRO", false, alpha, accent)
    canvas.drawText(text: "\(roundInt(nitroPct))%", x: xR, y: yi + 372.0 * sy, size: 11.5 * u, weight: DashFontWeight.bold, color: rgba(120.0, 228.0, 255.0, 0.95 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    if true {
        let n = 24
        let gap = 2.0 * sx
        let bw = (wd - gap * 23.0) / 24.0
        let by = yi + 384.0 * sy
        let bh = 7.5 * sy
        let lit = roundInt(nitroPct / 100.0 * 24.0)
        var ni = 0
        while ni < n {
            canvas.fillRect(rect: DashRect(x: xL + toDouble(ni) * (bw + gap), y: by, width: bw, height: bh), color: ni < lit ? rgba(118.0, 226.0, 255.0, 0.95 * alpha) : rgba(24.0, 29.0, 40.0, 0.95 * alpha))
            ni = ni + 1
        }
    }
}

// MARK: - 中央表盘（30 块闸板光圈）

private func moDial(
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
    let frac = speed / scaleMax
    let speedDeg = 135.0 + frac * 270.0
    let lean = dClamp(s.leanAngleDeg, -42.0, 42.0)
    let nitroMix = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let nitroOn = nitroMix > 0.35

    canvas.save()
    canvas.translate(dx: cx, dy: cy)
    canvas.scale(sx: k, sy: k)

    // 30 块闸板（r 170..212，三段折面）
    var i = 0
    while i < 30 {
        let a0 = 135.0 + toDouble(i) * 9.0 + 0.9
        let a1 = 135.0 + toDouble(i + 1) * 9.0 - 0.9
        let kmhMid = (toDouble(i) + 0.5) * scaleMax / 30.0
        let passed = kmhMid <= speed + 0.15
        let dist = speed - kmhMid
        let hot = passed ? dClamp(1.0 - dist / (scaleMax * 0.1125), 0.0, 1.0) : 0.0
        var cIn = rgba(10.0, 12.0, 17.0, 1.0)
        var cMid = rgba(16.0, 19.0, 26.0, 1.0)
        var cOut = rgba(22.0, 26.0, 35.0, 1.0)
        var edge = rgba(255.0, 255.0, 255.0, 0.07)
        if passed {
            cIn = mixColor(mixColor(accent, rgba(4.0, 5.0, 8.0), 0.50), accent, 0.25 + 0.55 * hot)
            cMid = mixColor(mixColor(accent, rgba(4.0, 5.0, 8.0), 0.26), accent, 0.72 + 0.28 * hot)
            cOut = mixColor(lightenColor(accent, 0.12), lightenColor(accent, 0.62), hot)
            edge = withAlpha(lightenColor(accent, 0.55), 0.42 + 0.50 * hot)
        }
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 177.0, startDeg: a0, endDeg: a1, color: cIn, lineWidth: 13.0, cap: DashLineCap.butt)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 191.0, startDeg: a0, endDeg: a1, color: cMid, lineWidth: 13.0, cap: DashLineCap.butt)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 205.0, startDeg: a0, endDeg: a1, color: cOut, lineWidth: 13.0, cap: DashLineCap.butt)
        // 外沿切线高光
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 211.4, startDeg: a0, endDeg: a1, color: edge, lineWidth: 1.2, cap: DashLineCap.butt)
        // 折面中缝阴影
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 184.0, startDeg: a0, endDeg: a1, color: rgba(4.0, 5.0, 8.0, 0.55), lineWidth: 1.0, cap: DashLineCap.butt)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 198.0, startDeg: a0, endDeg: a1, color: rgba(4.0, 5.0, 8.0, 0.55), lineWidth: 1.0, cap: DashLineCap.butt)
        i = i + 1
    }
    // 外唇
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 214.2, startDeg: 0.0, endDeg: 360.0, color: rgba(4.0, 5.0, 7.0, 0.96), lineWidth: 2.6, cap: DashLineCap.butt)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 215.6, startDeg: 0.0, endDeg: 360.0, color: rgba(228.0, 238.0, 250.0, 0.13), lineWidth: 1.2, cap: DashLineCap.butt)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 213.2, startDeg: 222.0, endDeg: 318.0, color: rgba(255.0, 255.0, 255.0, 0.14), lineWidth: 1.3, cap: DashLineCap.round)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 168.6, startDeg: 135.0, endDeg: 405.0, color: rgba(228.0, 238.0, 250.0, 0.10), lineWidth: 1.2, cap: DashLineCap.butt)

    // 内圈刻度 r 142..158
    var v = 0
    while v <= 80 {
        let tFrac = toDouble(v) / 80.0
        let a = (135.0 + tFrac * 270.0) * moRad
        let passed = tFrac <= frac + 0.001
        let major = v % 10 == 0
        let mid = v % 5 == 0 && !major
        let rIn = major ? 142.0 : (mid ? 148.0 : 152.0)
        let rOut = 158.0
        var col = rgba(150.0, 168.0, 194.0, 0.28)
        var lw = 0.8
        if major {
            col = passed ? withAlpha(accent, 0.96) : rgba(228.0, 238.0, 250.0, 0.78)
            lw = 1.8
        } else if mid {
            col = passed ? withAlpha(accent, 0.68) : rgba(176.0, 192.0, 214.0, 0.46)
            lw = 1.2
        } else {
            if passed { col = withAlpha(accent, 0.46) }
        }
        moSeg(canvas, dCos(a) * rIn, dSin(a) * rIn, dCos(a) * rOut, dSin(a) * rOut, col, lw)
        v = v + 1
    }

    // 精密内弧 r=135
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 135.0, startDeg: 135.0, endDeg: 405.0, color: rgba(228.0, 238.0, 250.0, 0.11), lineWidth: 2.0, cap: DashLineCap.round)
    if speed > 0.05 {
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 135.0, startDeg: 135.0, endDeg: speedDeg, color: withAlpha(accent, 0.16), lineWidth: 8.0, cap: DashLineCap.round)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 135.0, startDeg: 135.0, endDeg: speedDeg, color: withAlpha(accent, 0.92), lineWidth: 2.2, cap: DashLineCap.round)
        let sa = speedDeg * moRad
        moDot(canvas, dCos(sa) * 135.0, dSin(sa) * 135.0, 5.0, withAlpha(accent, 0.30))
        moDot(canvas, dCos(sa) * 135.0, dSin(sa) * 135.0, 2.2, rgba(255.0, 255.0, 255.0, 0.96))
    }

    // 数字 r=121（动态适配 App 速度表满刻度）
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 105 ? 10 : 20)
    let bigMod = maxInt <= 30 ? 5 : 20
    v = 0
    while v <= maxInt {
        let a = (135.0 + (toDouble(v) / scaleMax) * 270.0) * moRad
        let passed = toDouble(v) <= speed + 0.6
        if v % bigMod == 0 {
            let col = passed ? withAlpha(mixColor(accent, white, 0.22), 0.98) : rgba(200.0, 212.0, 230.0, 0.84)
            canvas.drawText(text: "\(v)", x: dCos(a) * 121.0, y: dSin(a) * 121.0, size: 16.0, weight: DashFontWeight.bold, color: col, align: DashTextAlign.center, monoDigits: true, kern: 0.3)
        } else {
            let col = passed ? withAlpha(accent, 0.82) : rgba(150.0, 166.0, 190.0, 0.50)
            canvas.drawText(text: "\(v)", x: dCos(a) * 124.0, y: dSin(a) * 124.0, size: 9.0, weight: DashFontWeight.bold, color: col, align: DashTextAlign.center, monoDigits: true, kern: 0.3)
        }
        v = v + nStep
    }

    // 内盘 r=108
    moDot(canvas, 0.0, 0.0, 108.0, rgba(10.0, 12.0, 17.0, 1.0))
    canvas.drawRadialGradient(cx: -22.0, cy: -28.0, radius: 104.0, colors: [rgba(34.0, 40.0, 56.0, 0.92), rgba(16.0, 19.0, 28.0, 0.52), rgba(8.0, 9.0, 14.0, 0.0)], locations: [0.04, 0.58, 1.0])
    moRing(canvas, 0.0, 0.0, 108.0, rgba(228.0, 238.0, 250.0, 0.24), 1.5)
    moRing(canvas, 0.0, 0.0, 99.0, rgba(255.0, 255.0, 255.0, 0.05), 1.0)
    moRing(canvas, 0.0, 0.0, 80.0, rgba(255.0, 255.0, 255.0, 0.05), 1.0)
    if true {
        let la = lean * moRad
        moSeg(canvas, -dCos(la) * 90.0, -dSin(la) * 90.0, dCos(la) * 90.0, dSin(la) * 90.0, rgba(255.0, 255.0, 255.0, 0.075), 1.2)
        moDot(canvas, -dCos(la) * 90.0, -dSin(la) * 90.0, 1.9, withAlpha(accent, 0.62))
        moDot(canvas, dCos(la) * 90.0, dSin(la) * 90.0, 1.9, withAlpha(accent, 0.62))
    }
    // 档位名 + 菱标
    let gs = strLen(gearName) > 8 ? 10.5 : 11.5
    canvas.drawText(text: gearName, x: 0.0, y: -72.0, size: gs, weight: DashFontWeight.bold, color: withAlpha(mixColor(accent, white, 0.12), 0.96), align: DashTextAlign.center, kern: 2.6)
    if true {
        let half = toDouble(strLen(gearName)) * (gs * 0.62 + 2.6) * 0.5 + 8.0
        moTri(canvas, -half - 6.0, -75.0, -half, -72.0, -half - 6.0, -69.0, withAlpha(accent, 0.75))
        moTri(canvas, half + 6.0, -75.0, half, -72.0, half + 6.0, -69.0, withAlpha(accent, 0.75))
    }
    let isLock = (mode == -2 || mode == 0) && speed < 0.8
    let glyph = isLock ? moLockGlyph(mode) : "\(roundInt(speed))"
    if isLock {
        canvas.drawGradientText(text: glyph, x: 0.0, y: 4.0, size: 114.0, colors: [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.45), 1.0), withAlpha(accent, 1.0)], glowColor: withAlpha(accent, 0.34), skew: 0.0, align: DashTextAlign.center, kern: 0.0, horizontal: false)
    } else {
        canvas.drawGradientText(text: glyph, x: 0.0, y: 4.0, size: 114.0, colors: [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.45), 1.0), withAlpha(accent, 1.0)], glowColor: withAlpha(accent, 0.34), skew: (mode == 4 ? 0.06 : 0.0), align: DashTextAlign.center, kern: 0.0, horizontal: false)
    }
    if isLock {
        canvas.drawText(text: moLockSub(mode), x: 0.0, y: 62.0, size: 11.5, weight: DashFontWeight.bold, color: withAlpha(accent, 0.96), align: DashTextAlign.center, kern: 4.4)
    } else {
        canvas.drawText(text: "KM/H", x: 0.0, y: 62.0, size: 11.5, weight: DashFontWeight.bold, color: withAlpha(accent, 0.85), align: DashTextAlign.center, kern: 4.4)
    }
    canvas.drawText(text: "MONOLITH", x: 0.0, y: 83.0, size: 7.5, weight: DashFontWeight.bold, color: rgba(170.0, 186.0, 210.0, 0.36), align: DashTextAlign.center, kern: 4.2)

    // 底部闸位坞
    if gearRaw >= 1 {
        canvas.drawText(text: "G E A R", x: 0.0, y: 126.0, size: 7.5, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.90), align: DashTextAlign.center, kern: 3.0)
        var di = 0
        while di < 4 {
            let on = di < gearRaw
            let bx = -45.5 + toDouble(di) * 24.0
            canvas.fillRect(rect: DashRect(x: bx, y: 137.0, width: 19.0, height: 7.0), color: on ? withAlpha(accent, 0.96) : rgba(228.0, 238.0, 250.0, 0.12))
            if on {
                canvas.fillRect(rect: DashRect(x: bx, y: 137.0, width: 19.0, height: 1.6), color: withAlpha(lightenColor(accent, 0.45), 0.55))
            }
            di = di + 1
        }
    } else {
        let ch = moLetter(mode)
        if strLen(ch) > 0 {
            canvas.drawText(text: ch, x: 0.0, y: 141.0, size: 24.0, weight: DashFontWeight.bold, color: withAlpha(accent, 0.98), align: DashTextAlign.center, glowColor: withAlpha(accent, 0.34))
        }
    }
    canvas.drawText(text: "NITRO \(roundInt(s.nitro.levelPercent))%", x: 0.0, y: 159.0, size: 7.5, weight: DashFontWeight.bold, color: nitroOn ? rgba(214.0, 246.0, 255.0, 0.95) : rgba(132.0, 146.0, 168.0, 0.90), align: DashTextAlign.center, kern: 2.0)

    canvas.restore()
}

// MARK: - ZEEHO SPORT 过场：快门合拢（1.15s）

private func moCinema(canvas: DashCanvas, work: DashRect, sx: Double, sy: Double, u: Double, elapsed: Double) {
    let acc = rgba(255.0, 32.0, 62.0)
    let cx = work.minX + 512.0 * sx
    let cy = work.minY + 240.0 * sy
    let x0 = work.minX
    let y0 = work.minY
    var slip = 0.0
    var wmA = 0.0
    var sc = 1.0

    if elapsed < 0.30 {
        let p = elapsed / 0.30
        slip = 1.0 - smoothstep(p)
        wmA = 0.0
    } else if elapsed < 0.72 {
        let p = (elapsed - 0.30) / 0.42
        slip = 0.0
        wmA = dMin(1.0, p * 4.0)
        let q = 1.0 - (1.0 - p) * (1.0 - p) * (1.0 - p)
        sc = 1.30 - 0.30 * q
    } else {
        let e = smoothstep((elapsed - 0.72) / 0.43)
        slip = e
        wmA = 1.0 - e
        sc = 1.0 - 0.06 * e
    }
    canvas.fillRect(rect: DashRect(x: x0, y: y0, width: work.width, height: work.height), color: rgba(4.0, 5.0, 8.0, 0.97))

    // 6 片闸板（上下各 3）向中线合拢
    let halfGap = (24.0 + slip * (240.0 + 10.0)) * sy
    let th = (240.0 * sy - halfGap) / 3.0
    if th > 0.5 {
        var j = 0
        while j < 3 {
            let yT = y0 + toDouble(j) * th
            let yB = y0 + 480.0 * sy - toDouble(j + 1) * th
            canvas.fillRect(rect: DashRect(x: x0, y: yT, width: work.width, height: th - 2.0), color: rgba(4.0, 5.0, 10.0, 1.0))
            canvas.fillRect(rect: DashRect(x: x0, y: yB + 2.0, width: work.width, height: th - 2.0), color: rgba(4.0, 5.0, 10.0, 1.0))
            canvas.fillRect(rect: DashRect(x: x0, y: yT + 0.5, width: work.width, height: 1.0), color: rgba(255.0, 255.0, 255.0, 0.05))
            canvas.fillRect(rect: DashRect(x: x0, y: yB + th - 1.5, width: work.width, height: 1.0), color: rgba(255.0, 255.0, 255.0, 0.05))
            j = j + 1
        }
    }
    // 中缝档位色边线
    canvas.fillRect(rect: DashRect(x: cx - 330.0 * sx, y: cy - halfGap - 1.5 * sy, width: 660.0 * sx, height: 2.2 * sy), color: withAlpha(acc, 0.95))
    canvas.fillRect(rect: DashRect(x: cx - 330.0 * sx, y: cy + halfGap - 0.7 * sy, width: 660.0 * sx, height: 2.2 * sy), color: withAlpha(acc, 0.95))
    canvas.fillRect(rect: DashRect(x: cx - 330.0 * sx, y: cy - halfGap - 6.0 * sy, width: 660.0 * sx, height: 1.0 * sy), color: withAlpha(acc, 0.35))
    canvas.fillRect(rect: DashRect(x: cx - 330.0 * sx, y: cy + halfGap + 5.0 * sy, width: 660.0 * sx, height: 1.0 * sy), color: withAlpha(acc, 0.35))

    // 字标（重压砸入）
    if wmA > 0.01 {
        canvas.save()
        canvas.translate(dx: cx, dy: cy)
        canvas.scale(sx: sc, sy: sc)
        canvas.translate(dx: -cx, dy: -cy)
        canvas.drawGradientText(text: "ZEEHO", x: cx, y: cy - 12.0 * sy, size: 64.0 * u, colors: [rgba(250.0, 252.0, 255.0, wmA), rgba(226.0, 234.0, 246.0, wmA), rgba(148.0, 160.0, 180.0, wmA)], glowColor: withAlpha(acc, 0.45 * wmA), skew: 0.06, align: DashTextAlign.center, kern: 10.0 * u, horizontal: false)
        canvas.drawText(text: "S P O R T", x: cx, y: cy + 38.0 * sy, size: 19.0 * u, weight: DashFontWeight.bold, color: withAlpha(acc, wmA), align: DashTextAlign.center, kern: 9.0 * u)
        canvas.restore()
    }
}

// MARK: - 专属氮气：闸板过载波（无灯柱）

public func drawMonolithNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }
    let sp = ctx.screen
    let mode = moModeFromGear(ctx.s.vehicleGear)
    let accent = moAccent(mode)
    let base = mixColor(rgba(110.0, 232.0, 255.0), accent, 0.10)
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
    let k = dialR / 215.0

    canvas.save()
    canvas.clipOutKeepouts()

    // 上下排气格栅（3 道渐变横线）
    var j = 0
    while j < 3 {
        let yA = y0 + (5.0 + toDouble(j) * 4.5) * sy
        let yB = y1 - (6.5 + toDouble(j) * 4.5) * sy
        let aa = (0.75 - toDouble(j) * 0.20) * mix * pulse
        canvas.fillLinearGradient(rect: DashRect(x: x0, y: yA, width: wW, height: 1.6 * sy), x1: x0, y1: y0, x2: x1, y2: y0, colors: [withAlpha(base, 0.0), withAlpha(base, aa), withAlpha(base, 0.0)], locations: [0.0, 0.5, 1.0])
        canvas.fillLinearGradient(rect: DashRect(x: x0, y: yB, width: wW, height: 1.6 * sy), x1: x0, y1: y0, x2: x1, y2: y0, colors: [withAlpha(base, 0.0), withAlpha(base, aa), withAlpha(base, 0.0)], locations: [0.0, 0.5, 1.0])
        j = j + 1
    }

    // 四角厚括号
    let cc = withAlpha(base, 0.85 * mix * pulse)
    let m = 14.0
    let arm = 24.0
    canvas.drawLine(x1: x0 + (m + arm) * sx, y1: y0 + m * sy, x2: x0 + m * sx, y2: y0 + m * sy, color: cc, width: 3.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + m * sx, y1: y0 + m * sy, x2: x0 + m * sx, y2: y0 + (m + arm) * sy, color: cc, width: 3.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - (m + arm) * sx, y1: y0 + m * sy, x2: x1 - m * sx, y2: y0 + m * sy, color: cc, width: 3.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - m * sx, y1: y0 + m * sy, x2: x1 - m * sx, y2: y0 + (m + arm) * sy, color: cc, width: 3.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + (m + arm) * sx, y1: y1 - m * sy, x2: x0 + m * sx, y2: y1 - m * sy, color: cc, width: 3.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + m * sx, y1: y1 - m * sy, x2: x0 + m * sx, y2: y1 - (m + arm) * sy, color: cc, width: 3.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - (m + arm) * sx, y1: y1 - m * sy, x2: x1 - m * sx, y2: y1 - m * sy, color: cc, width: 3.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - m * sx, y1: y1 - m * sy, x2: x1 - m * sx, y2: y1 - (m + arm) * sy, color: cc, width: 3.0 * u, cap: DashLineCap.butt)

    // 闸板过载波（局部坐标）
    canvas.save()
    canvas.translate(dx: dialCx, dy: dialCy)
    canvas.scale(sx: k, sy: k)
    let scaleMaxN = dMax(25.0, ctx.s.maxScaleKmh)
    let speed = dClamp(ctx.s.speedKmh, 0.0, scaleMaxN)
    var i = 0
    while i < 30 {
        let a0 = 135.0 + toDouble(i) * 9.0 + 0.9
        let a1 = 135.0 + toDouble(i + 1) * 9.0 - 0.9
        let kmhMid = (toDouble(i) + 0.5) * scaleMaxN / 30.0
        let passed = kmhMid <= speed + 0.15
        let rawPh = t * 1.1 - toDouble(i) * 0.05
        let fr = rawPh - toDouble(floorInt(rawPh))
        let wOne = 1.0 - fr
        let wv = wOne * wOne * wOne
        let baseA = (passed ? 0.20 : 0.07) * mix
        let waveA = 0.55 * wv * mix
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 205.0, startDeg: a0, endDeg: a1, color: withAlpha(mixColor(base, hi, 0.25), baseA), lineWidth: 13.0, cap: DashLineCap.butt)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 205.0, startDeg: a0, endDeg: a1, color: withAlpha(base, waveA), lineWidth: 13.0, cap: DashLineCap.butt)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 205.0, startDeg: a0, endDeg: a1, color: withAlpha(hi, waveA * 0.92), lineWidth: 12.4, cap: DashLineCap.butt)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 191.0, startDeg: a0, endDeg: a1, color: withAlpha(base, waveA * 0.55), lineWidth: 13.0, cap: DashLineCap.butt)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 177.0, startDeg: a0, endDeg: a1, color: withAlpha(base, waveA * 0.32), lineWidth: 13.0, cap: DashLineCap.butt)
        i = i + 1
    }
    // 闸板缝外缘刻度脉冲
    i = 0
    while i < 30 {
        let a = (135.0 + toDouble(i) * 9.0) * moRad
        let aa = 0.50 * mix * pulse * (0.6 + 0.4 * dSin(toDouble(i) * 0.9 + t * 8.0))
        moSegR(canvas, dCos(a) * 217.0, dSin(a) * 217.0, dCos(a) * 226.0, dSin(a) * 226.0, withAlpha(base, aa), 1.6)
        i = i + 1
    }
    // 闸位坞泛青
    var di = 0
    while di < 4 {
        canvas.fillRect(rect: DashRect(x: -45.5 + toDouble(di) * 24.0, y: 137.0, width: 19.0, height: 7.0), color: withAlpha(hi, 0.35 * mix * pulse))
        di = di + 1
    }
    canvas.restore()

    // 两圈分段装甲冲击环
    var layer = 0
    while layer < 2 {
        let ph = dRem(t * 0.72 + toDouble(layer) * 0.5, 1.0)
        let rr = dialR + 10.0 * u + ph * 66.0 * u
        let dir = layer == 0 ? 1.0 : -1.0
        let aa = (1.0 - ph) * (1.0 - ph) * 0.62 * mix * (1.0 - toDouble(layer) * 0.30)
        let lw = (3.4 * (1.0 - ph) + 0.8) * u
        var bi = 0
        while bi < 36 {
            let a0 = t * 22.0 * dir + toDouble(bi) * 10.0
            let a1 = a0 + 10.0 - 1.6
            canvas.drawArc(cx: dialCx, cy: dialCy, radius: rr, startDeg: a0, endDeg: a1, color: withAlpha(mixColor(base, hi, 0.2), aa), lineWidth: lw, cap: DashLineCap.butt)
            bi = bi + 1
        }
        layer = layer + 1
    }

    // 表圈细脉冲
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: dialR * (214.0 / 215.0), startDeg: 0.0, endDeg: 360.0, color: withAlpha(hi, 0.55 * mix * (0.5 + 0.5 * pulse)), lineWidth: 1.6 * u, cap: DashLineCap.butt)

    canvas.restore()
}

// MARK: - 主入口

public func drawMonolithTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "monolith", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let mode = moMode(ctx)
    let isSport = mode == 4
    let accent = moAccent(mode)
    let gearName = moName(mode)
    let gearRaw = moRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: moPalette.bgPrimary)
    canvas.drawRadialGlow(cx: dialCx, cy: dialCy, radius: 460.0 * u, innerColor: withAlpha(accent, 0.045), outerColor: withAlpha(accent, 0.0))
    canvas.fillLinearGradient(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: 54.0 * sy), x1: work.minX, y1: work.minY, x2: work.minX, y2: work.minY + 54.0 * sy, colors: [rgba(0.0, 0.0, 0.0, 0.26), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: work.minX, y: work.maxY - 54.0 * sy, width: work.width, height: 54.0 * sy), x1: work.minX, y1: work.maxY - 54.0 * sy, x2: work.minX, y2: work.maxY, colors: [rgba(0.0, 0.0, 0.0, 0.0), rgba(0.0, 0.0, 0.0, 0.30)], locations: [0.0, 1.0])

    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()

    let leftAlpha = 1.0 - musicMix
    if leftAlpha > 0.02 {
        moLeft(canvas, work, sx, sy, u, ctx, s, accent, gearName, gearRaw, leftAlpha, -10.0 * sy * musicMix)
        moRight(canvas, work, sx, sy, u, ctx, s, accent, hasPower, kw, isRegen, tireMix, leftAlpha, -10.0 * sy * musicMix)
    }
    if musicMix > 0.02 {
        moMedia(canvas, work, sx, sy, u, ctx, s, accent, musicMix, t)
        moStrip(canvas, work, sx, sy, u, ctx, s, accent, gearName, hasPower, kw, isRegen, musicMix, t)
    }

    moDial(canvas, ctx, s, accent, dialCx, dialCy, dialR, mode, gearName, gearRaw, hasPower, kw, isRegen, musicMix, t)

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.15 {
        moCinema(canvas, work, sx, sy, u, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}
