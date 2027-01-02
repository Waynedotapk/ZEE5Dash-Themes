// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// SPECTRA v1.0 — Radial Spectrum Cluster for ZEEHO AE5i (1024x480)
// 64 radial equalizer bars as speed ring · outer index ticks · white scan head · VU telemetry
// spectrum burst sport cinema · spectrum-bloom nitro

import Foundation

// @ninebot-theme
// id: spectra
// name: SPECTRA
// shortTag: SPECTRA
// subtitle: 径向律动光谱盘 · 64 柱速度环 · VU 遥测 · 声谱爆散过场 · 声谱绽放氮气
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: music, spectrum, gear, dynamic
// entry: drawSpectraTheme
// nitroEntry: drawSpectraNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let spRad: Double = 0.017453292519943295
private let spTau: Double = 6.283185307179586
private let spPi: Double = 3.141592653589793

private let spPalette = DashThemePalette(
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

private func spModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func spMode(_ ctx: DashThemeContext) -> Int {
    return spModeFromGear(ctx.effectiveGear)
}

private func spAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func spName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func spRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func spLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func spLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func spLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func spMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func spMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func spFmtMMSS(_ totalSec: Double) -> String {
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



private func spPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func spPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func spSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func spSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func spDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func spRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func spTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func spQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func spQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func spHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func spSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        spPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                spPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            spPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func spSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        spQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            spQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func spBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func spBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        spQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            spQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            spQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}


// MARK: - 音乐舞台（三区之左：封面 + 歌名 + 大字蓝牙歌词）

private func spMedia(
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
    while ei < 7 {
        let eh = 4.0 + 11.0 * dAbs(dSin(t * 3.4 + toDouble(ei) * 1.1)) * (0.55 + 0.45 * dAbs(dSin(toDouble(ei) * 1.7 + 0.4)))
        spPill(canvas, x0 + (350.0 + toDouble(ei) * 6.0) * sx, y0 + (60.0 - eh) * sy, 3.2 * sx, eh * sy, 1.2 * sx, withAlpha(mixColor(accent, rgba(255.0, 255.0, 255.0), 0.25), 0.85 * alpha))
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
    canvas.drawText(text: spFmtMMSS(s.mediaDurationSec * prog), x: px0, y: y0 + 165.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 155.0, 176.0, 0.90 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.6 * u)
    canvas.drawText(text: spFmtMMSS(s.mediaDurationSec), x: px0 + pw, y: y0 + 165.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 155.0, 176.0, 0.90 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u)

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
    spPill(canvas, x0, y0 + 244.0 * sy, 3.6 * sx, 86.0 * sy, 1.8 * sx, withAlpha(accent, 0.95 * alpha))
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

private func spStrip(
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
        let bn = 12
        let bgap = 2.2 * sx
        let bw = (wd - bgap * 11.0) / 12.0
        let bLit = roundInt(batFrac * 12.0)
        var bi = 0
        while bi < bn {
            canvas.fillRect(rect: DashRect(x: xL + toDouble(bi) * (bw + bgap), y: y0 + 126.0 * sy, width: bw, height: 10.0 * sy), color: bi < bLit ? withAlpha(barCol, 0.95 * alpha) : rgba(28.0, 35.0, 48.0, 0.95 * alpha))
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
    let pn = 20
    let pgap = 2.0 * sx
    let pw2 = (wd - pgap * 19.0) / 20.0
    var pi = 0
    while pi < pn {
        canvas.fillRect(rect: DashRect(x: xL + toDouble(pi) * (pw2 + pgap), y: y0 + 240.0 * sy, width: pw2, height: 11.0 * sy), color: rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        pi = pi + 1
    }
    if hasPower && isRegen {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * 5.0)
        var pj = 0
        while pj < cnt {
            canvas.fillRect(rect: DashRect(x: xL + toDouble(4 - pj) * (pw2 + pgap), y: y0 + 240.0 * sy, width: pw2, height: 11.0 * sy), color: withAlpha(green, 0.95 * alpha))
            pj = pj + 1
        }
    }
    if hasPower && !isRegen {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * 19.0)
        var pj = 0
        while pj < cnt {
            let tt = toDouble(pj) / 18.0
            canvas.fillRect(rect: DashRect(x: xL + toDouble(5 + pj) * (pw2 + pgap), y: y0 + 240.0 * sy, width: pw2, height: 11.0 * sy), color: withAlpha(mixColor(accent, rgba(255.0, 255.0, 255.0), 0.1 + 0.45 * tt * tt), 0.95 * alpha))
            pj = pj + 1
        }
    }
    let pzx = xL + wd * 0.25 - pgap * 0.5
    canvas.fillRect(rect: DashRect(x: pzx - 0.7, y: y0 + 237.0 * sy, width: 1.4, height: 17.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.5 * alpha))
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
    let nn = 16
    let ngap = 2.4 * sx
    let nw = (wd - ngap * 15.0) / 16.0
    let nLit = roundInt(nitroPct / 100.0 * 16.0)
    var ni = 0
    while ni < nn {
        canvas.fillRect(rect: DashRect(x: xL + toDouble(ni) * (nw + ngap), y: y0 + 361.0 * sy, width: nw, height: 6.0 * sy), color: ni < nLit ? rgba(120.0, 224.0, 255.0, 0.95 * alpha) : rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        ni = ni + 1
    }
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 382.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 6. TRIP
    canvas.drawText(text: "TRIP", x: xL, y: y0 + 402.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xR, y: y0 + 402.0 * sy, size: 13.0 * u, weight: DashFontWeight.heavy, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
}

// ============================================================================
// SPECTRA — 径向律动光谱盘（64 根律动柱 · VU 遥测 · 声谱爆散过场 · 声谱绽放氮气）
// ============================================================================

// MARK: - 左翼

private func spLeft(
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

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 52.0 * sy, width: 3.0 * sx, height: 12.0 * sy), color: withAlpha(accent, 0.95 * alpha))
    canvas.drawText(text: "MODE", x: xL + 11.0 * sx, y: yi + 58.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.6 * u)
    if gearRaw >= 1 {
        canvas.drawText(text: "GEAR \(gearRaw) / 4", x: xR, y: yi + 58.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(150.0, 164.0, 186.0, 0.85 * alpha), align: DashTextAlign.right, kern: 1.6 * u)
    }

    let gl = strLen(gearName)
    let gs = gl <= 6 ? 29.0 : (gl <= 8 ? 24.0 : 21.0)
    canvas.drawText(text: gearName, x: xL, y: yi + 92.0 * sy, size: gs * u, weight: DashFontWeight.bold, color: withAlpha(mixColor(accent, white, 0.08), alpha), align: DashTextAlign.left, kern: 1.2 * u)

    // 4 格方块档位灯
    var i = 0
    while i < 4 {
        let on = gearRaw >= 1 && i < gearRaw
        let bx = xL + toDouble(i) * 30.0 * sx
        if on {
            canvas.fillRect(rect: DashRect(x: bx - 1.5 * sx, y: yi + 108.5 * sy, width: 26.0 * sx, height: 8.0 * sy), color: withAlpha(accent, 0.22 * alpha))
        }
        canvas.fillRect(rect: DashRect(x: bx, y: yi + 110.0 * sy, width: 23.0 * sx, height: 5.0 * sy), color: on ? withAlpha(accent, 0.96 * alpha) : rgba(228.0, 238.0, 250.0, 0.13 * alpha))
        i = i + 1
    }

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 132.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    canvas.drawText(text: snapshotClockText(s), x: xL, y: yi + 176.0 * sy, size: 46.0 * u, weight: DashFontWeight.heavy, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.8 * u)
    let src = sourceIndicator(s: s, darkStyle: true)
    spDot(canvas, xR - 36.0 * sx, yi + 166.0 * sy, 1.8 * u, withAlpha(src.color, 0.92 * alpha))
    canvas.drawText(text: src.label, x: xR, y: yi + 166.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: withAlpha(src.color, 0.92 * alpha), align: DashTextAlign.right, kern: 1.4 * u)

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 202.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 电量 + 18 根 VU 柱
    canvas.drawText(text: "BATTERY", x: xL, y: yi + 222.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.2 * u)
    if let vt = ctx.battery.voltageText {
        canvas.drawText(text: vt, x: xR, y: yi + 222.0 * sy, size: 13.0 * u, weight: DashFontWeight.semibold, color: rgba(206.0, 220.0, 238.0, 0.88 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u)
    }
    let low = ctx.battery.hasData && (ctx.battery.percent ?? 0) <= 20
    let barCol = low ? rgba(255.0, 72.0, 88.0) : accent
    if ctx.battery.hasData {
        canvas.drawGradientText(text: ctx.battery.percentText, x: xL, y: yi + 258.0 * sy, size: 40.0 * u, colors: low ? [rgba(255.0, 120.0, 132.0, alpha), rgba(255.0, 72.0, 88.0, alpha)] : [rgba(255.0, 255.0, 255.0, 0.97 * alpha), rgba(190.0, 204.0, 224.0, alpha)], glowColor: withAlpha(barCol, 0.26 * alpha), skew: 0.0, align: DashTextAlign.left, kern: 0.5 * u, horizontal: false)
    } else {
        canvas.drawText(text: "--", x: xL, y: yi + 258.0 * sy, size: 40.0 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.9 * alpha), align: DashTextAlign.left)
    }
    if true {
        let n = 18
        let gap = 4.2 * sx
        let bw = (wd - gap * 17.0) / 18.0
        let by = yi + 280.0 * sy
        let bh = 12.0 * sy
        let frac = dClamp(toDouble(ctx.battery.percent ?? 0) / 100.0, 0.0, 1.0)
        let lit = roundInt(frac * 18.0)
        var bi = 0
        while bi < n {
            let bx = xL + toDouble(bi) * (bw + gap)
            let tt = toDouble(bi) / 17.0
            if bi < lit {
                spPill(canvas, bx - 0.8, by - 1.5, bw + 1.6, bh + 3.0, 2.4, withAlpha(barCol, 0.18 * alpha))
                spPill(canvas, bx, by, bw, bh, 1.6, withAlpha(mixColor(barCol, white, 0.06 + 0.30 * tt * tt), 0.95 * alpha))
            } else {
                spPill(canvas, bx, by, bw, bh, 1.6, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
            }
            bi = bi + 1
        }
    }

    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "续航 RANGE", x: xL, y: yi + 306.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.2 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "EST.", x: xR, y: yi + 306.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(140.0, 154.0, 176.0, 0.82 * alpha), align: DashTextAlign.right, kern: 1.8 * u)
    if let rk = s.vehicleRangeKm {
        canvas.drawText(text: "\(fmt0(rk)) km", x: xL, y: yi + 330.0 * sy, size: 22.0 * u, weight: DashFontWeight.bold, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.4 * u)
    } else {
        canvas.drawText(text: "-- km", x: xL, y: yi + 330.0 * sy, size: 22.0 * u, weight: DashFontWeight.bold, color: rgba(160.0, 176.0, 198.0, 0.85 * alpha), align: DashTextAlign.left)
    }

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 350.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "行程 TRIP", x: xL, y: yi + 370.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.2 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: spFmtMMSS(s.displayedTripDurationSec), x: xR, y: yi + 370.0 * sy, size: 11.0 * u, weight: DashFontWeight.semibold, color: rgba(150.0, 164.0, 186.0, 0.90 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 1.0 * u)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xL, y: yi + 396.0 * sy, size: 21.0 * u, weight: DashFontWeight.bold, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.4 * u)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "均速 \(roundInt(s.avgSpeedKmh)) km/h", x: xR, y: yi + 397.0 * sy, size: 11.0 * u, weight: DashFontWeight.medium, color: rgba(136.0, 150.0, 170.0, 0.92 * alpha), align: DashTextAlign.right)
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

// MARK: - 右翼

private func spRight(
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
    let white = rgba(255.0, 255.0, 255.0)
    let green = rgba(46.0, 232.0, 158.0)
    let mutCol = rgba(126.0, 140.0, 160.0, 0.95 * alpha)

    canvas.drawText(text: "POWER", x: xR, y: yi + 58.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.right, kern: 2.2 * u)
    if hasPower {
        if isRegen {
            canvas.drawText(text: "kW", x: xR, y: yi + 112.0 * sy, size: 13.0 * u, weight: DashFontWeight.bold, color: withAlpha(lightenColor(green, 0.25), alpha), align: DashTextAlign.right, kern: 0.4 * u)
            canvas.drawGradientText(text: "-\(fmt1(dAbs(kw)))", x: xR - 34.0 * sx, y: yi + 112.0 * sy, size: 50.0 * u, colors: [rgba(232.0, 255.0, 246.0, alpha), rgba(143.0, 245.0, 204.0, alpha), rgba(70.0, 220.0, 170.0, alpha)], glowColor: withAlpha(green, 0.30 * alpha), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false)
        } else {
            canvas.drawText(text: "kW", x: xR, y: yi + 112.0 * sy, size: 13.0 * u, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.right, kern: 0.4 * u)
            canvas.drawGradientText(text: fmt1(dAbs(kw)), x: xR - 34.0 * sx, y: yi + 112.0 * sy, size: 50.0 * u, colors: [rgba(255.0, 255.0, 255.0, alpha), rgba(238.0, 244.0, 252.0, alpha), rgba(188.0, 202.0, 224.0, alpha)], glowColor: withAlpha(accent, 0.30 * alpha), skew: 0.0, align: DashTextAlign.right, kern: 0.0, horizontal: false)
        }
    } else {
        canvas.drawText(text: "kW", x: xR, y: yi + 112.0 * sy, size: 13.0 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
        canvas.drawText(text: "--", x: xR - 34.0 * sx, y: yi + 112.0 * sy, size: 50.0 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
    }

    // 20 根 VU 功率柱（零位 idx 5）
    if true {
        let n = 20
        let gap = 2.2 * sx
        let bw = (wd - gap * 19.0) / 20.0
        let by = yi + 136.0 * sy
        let bh = 13.0 * sy
        var pi = 0
        while pi < n {
            spPill(canvas, xL + toDouble(pi) * (bw + gap), by, bw, bh, 1.4, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
            pi = pi + 1
        }
        if hasPower && isRegen {
            let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * 5.0)
            var pj = 0
            while pj < cnt {
                spPill(canvas, xL + toDouble(4 - pj) * (bw + gap), by, bw, bh, 1.4, withAlpha(green, 0.95 * alpha))
                pj = pj + 1
            }
        }
        if hasPower && !isRegen {
            let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * 14.0)
            var pj = 0
            while pj < cnt {
                let tt = toDouble(pj) / 13.0
                let col = mixColor(accent, white, 0.05 + 0.45 * tt * tt)
                if tt > 0.55 {
                    spPill(canvas, xL + toDouble(5 + pj) * (bw + gap) - 1.0, by - 1.2, bw + 2.0, bh + 2.4, 2.0, withAlpha(col, 0.20 * alpha))
                }
                spPill(canvas, xL + toDouble(5 + pj) * (bw + gap), by, bw, bh, 1.4, withAlpha(col, 0.96 * alpha))
                pj = pj + 1
            }
        }
        let zx = xL + wd * (5.0 / 20.0) - gap * 0.5
        canvas.fillRect(rect: DashRect(x: zx - 0.7, y: yi + 131.0 * sy, width: 1.4, height: bh + 10.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
    }
    canvas.drawText(text: "-1.5", x: xL, y: yi + 160.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(120.0, 134.0, 156.0, 0.85 * alpha), align: DashTextAlign.left, kern: 0.6 * u)
    canvas.drawText(text: "+7.2 kW", x: xR, y: yi + 160.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(120.0, 134.0, 156.0, 0.85 * alpha), align: DashTextAlign.right, kern: 0.6 * u)

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 176.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    canvas.drawText(text: "MAX SPEED", x: xL, y: yi + 200.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(s.maxSpeedKmh)) km/h", x: xR, y: yi + 200.0 * sy, size: 15.0 * u, weight: DashFontWeight.heavy, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    canvas.drawText(text: "AVG SPEED", x: xL, y: yi + 226.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(s.avgSpeedKmh)) km/h", x: xR, y: yi + 226.0 * sy, size: 15.0 * u, weight: DashFontWeight.heavy, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    canvas.drawText(text: "LEAN ANGLE", x: xL, y: yi + 252.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(dAbs(s.leanAngleDeg)))°", x: xR, y: yi + 252.0 * sy, size: 15.0 * u, weight: DashFontWeight.heavy, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 270.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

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
            canvas.drawText(text: "后 \(fmt1(rp))", x: xL + 92.0 * sx, y: yi + 318.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(236.0, 242.0, 252.0, tireMix), align: DashTextAlign.left)
        } else {
            canvas.drawText(text: "后 --", x: xL + 92.0 * sx, y: yi + 318.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(150.0, 164.0, 186.0, tireMix), align: DashTextAlign.left)
        }
        canvas.setFontDesign(design: DashFontDesign.mecha)
        canvas.drawText(text: "bar", x: xR, y: yi + 318.0 * sy, size: 10.0 * u, weight: DashFontWeight.semibold, color: rgba(160.0, 176.0, 198.0, 0.85 * tireMix), align: DashTextAlign.right, kern: 0.8 * u)
    } else {
        canvas.drawText(text: "G-FORCE", x: xL, y: yi + 292.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
        canvas.drawText(text: "\(fmt2(s.longitudinalG)) G", x: xR, y: yi + 292.0 * sy, size: 14.5 * u, weight: DashFontWeight.heavy, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
        let n = 20
        let gap = 2.2 * sx
        let bw = (wd - gap * 19.0) / 20.0
        let by = yi + 304.0 * sy
        let bh = 6.0 * sy
        var gi = 0
        while gi < n {
            canvas.fillRect(rect: DashRect(x: xL + toDouble(gi) * (bw + gap), y: by, width: bw, height: bh), color: rgba(26.0, 33.0, 46.0, 0.95 * alpha))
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
        canvas.fillRect(rect: DashRect(x: xL + wd * 0.5 - 0.6, y: by - 2.5 * sy, width: 1.2, height: bh + 5.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.50 * alpha))
        canvas.drawText(text: "PEAK POWER", x: xL, y: yi + 330.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
        canvas.drawText(text: "\(fmt1(s.peakPowerWatts / 1000.0)) kW", x: xR, y: yi + 330.0 * sy, size: 14.5 * u, weight: DashFontWeight.heavy, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    }

    canvas.fillRect(rect: DashRect(x: xL, y: yi + 350.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    let nitroPct = dClamp(s.nitro.levelPercent, 0.0, 100.0)
    canvas.drawText(text: "NITRO", x: xL, y: yi + 372.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.0 * u)
    canvas.drawText(text: "\(roundInt(nitroPct))%", x: xR, y: yi + 372.0 * sy, size: 11.5 * u, weight: DashFontWeight.bold, color: rgba(120.0, 228.0, 255.0, 0.95 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    if true {
        let n = 18
        let gap = 2.4 * sx
        let bw = (wd - gap * 17.0) / 18.0
        let by = yi + 384.0 * sy
        let bh = 8.0 * sy
        let lit = roundInt(nitroPct / 100.0 * 18.0)
        var ni = 0
        while ni < n {
            canvas.fillRect(rect: DashRect(x: xL + toDouble(ni) * (bw + gap), y: by, width: bw, height: bh), color: ni < lit ? rgba(120.0, 226.0, 255.0, 0.95 * alpha) : rgba(26.0, 33.0, 46.0, 0.95 * alpha))
            ni = ni + 1
        }
    }
}

// MARK: - 中央表盘（64 柱速度环）

private func spDial(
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
    let cyan = rgba(110.0, 232.0, 255.0)
    let scaleMax = dMax(25.0, s.maxScaleKmh)
    let speed = dClamp(s.speedKmh, 0.0, scaleMax)
    let frac = speed / scaleMax
    let sweep = frac * 270.0
    let speedDeg = 135.0 + sweep
    let lean = dClamp(s.leanAngleDeg, -42.0, 42.0)
    let nm = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let pf = dClamp(dAbs(kw) / 7.2, 0.0, 1.0)

    canvas.save()
    canvas.translate(dx: cx, dy: cy)
    canvas.scale(sx: k, sy: k)

    // 外圈细环
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 212.6, startDeg: 0.0, endDeg: 360.0, color: rgba(228.0, 238.0, 250.0, 0.26), lineWidth: 1.3, cap: DashLineCap.butt)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 205.0, startDeg: 135.0, endDeg: 405.0, color: withAlpha(accent, 0.42), lineWidth: 1.6, cap: DashLineCap.butt)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 205.0, startDeg: 45.0, endDeg: 135.0, color: rgba(228.0, 238.0, 250.0, 0.16), lineWidth: 1.6, cap: DashLineCap.butt)

    // 索引刻度（8 大格）
    var v = 0
    while v <= 80 {
        let tFrac = toDouble(v) / 80.0
        let a = (135.0 + tFrac * 270.0) * spRad
        let passed = tFrac <= frac + 0.008
        let major = v % 20 == 0
        let rIn = major ? 189.0 : 193.0
        let rOut = 199.0
        var col = rgba(228.0, 238.0, 250.0, major ? 0.34 : 0.20)
        if passed { col = withAlpha(accent, major ? 0.95 : 0.70) }
        spSeg(canvas, dCos(a) * rIn, dSin(a) * rIn, dCos(a) * rOut, dSin(a) * rOut, col, major ? 2.2 : 1.4)
        v = v + 10
    }
    v = 5
    while v <= 75 {
        let a = (135.0 + toDouble(v) * 3.375) * spRad
        spDot(canvas, dCos(a) * 194.0, dSin(a) * 194.0, 1.0, rgba(228.0, 238.0, 250.0, 0.30))
        v = v + 10
    }

    // 基线 + 底部氮气弧
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 150.0, startDeg: 135.0, endDeg: 405.0, color: rgba(228.0, 238.0, 250.0, 0.24), lineWidth: 1.2, cap: DashLineCap.butt)
    if true {
        let lv = dClamp(s.nitro.levelPercent, 0.0, 100.0) / 100.0
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 196.0, startDeg: 60.0, endDeg: 120.0, color: rgba(228.0, 238.0, 250.0, 0.14), lineWidth: 2.2, cap: DashLineCap.round)
        if lv > 0.005 {
            let nc = nm > 0.35 ? rgba(214.0, 246.0, 255.0, 0.95) : rgba(120.0, 228.0, 255.0, 0.92)
            let ed = 60.0 + 60.0 * lv
            canvas.drawArc(cx: 0.0, cy: 0.0, radius: 196.0, startDeg: 60.0, endDeg: ed, color: nc, lineWidth: 2.6, cap: DashLineCap.round)
            spDot(canvas, dCos(ed * spRad) * 196.0, dSin(ed * spRad) * 196.0, 2.6, rgba(224.0, 248.0, 255.0, 0.95))
        }
        canvas.drawText(text: "NITRO \(roundInt(s.nitro.levelPercent))%", x: 0.0, y: 171.0, size: 8.5, weight: DashFontWeight.bold, color: nm > 0.35 ? rgba(214.0, 246.0, 255.0, 0.95) : rgba(132.0, 146.0, 168.0, 0.90), align: DashTextAlign.center, kern: 2.2)
    }

    // 64 根律动柱
    let step = 270.0 / 64.0
    var i = 0
    while i < 64 {
        let ang = 135.0 + (toDouble(i) + 0.5) * step
        let a = ang * spRad
        let kmh = (toDouble(i) + 0.5) * scaleMax / 64.0
        let cs = dCos(a)
        let sn = dSin(a)
        if kmh <= speed + 0.35 {
            let wave = 0.5 + 0.5 * dSin(toDouble(i) * 0.92 - t * 5.4)
            let wave2 = 0.5 + 0.5 * dSin(toDouble(i) * 0.33 + t * 2.2)
            var hh = (8.0 + 5.0 * pf + (14.0 * pf + 1.6) * wave + 3.0 * wave2) * (1.0 + 0.42 * nm)
            hh = dClamp(hh, 7.0, 36.0)
            spSegR(canvas, cs * 150.0, sn * 150.0, cs * (150.0 + hh), sn * (150.0 + hh), withAlpha(accent, 0.92), 2.6)
            let t0 = 150.0 + hh * 0.60
            let hot = nm > 0.2 ? mixColor(white, cyan, 0.35) : white
            let tipCol = mixColor(accent, hot, 0.35 + 0.25 * wave)
            spSegR(canvas, cs * t0, sn * t0, cs * (150.0 + hh), sn * (150.0 + hh), withAlpha(tipCol, 0.95), 2.6)
            if hh > 27.0 {
                spDot(canvas, cs * (150.0 + hh), sn * (150.0 + hh), 1.5, rgba(255.0, 255.0, 255.0, 0.95))
            }
        } else {
            spSegR(canvas, cs * 150.0, sn * 150.0, cs * 155.2, sn * 155.2, rgba(126.0, 140.0, 164.0, 0.32), 2.2)
        }
        i = i + 1
    }

    // 白色径向读数头
    if true {
        let sa = speedDeg * spRad
        let cs = dCos(sa)
        let sn = dSin(sa)
        var hh = (12.0 + 9.0 * pf) * (1.0 + 0.25 * nm)
        if speed <= 0.2 { hh = hh + 4.0 }
        spSegR(canvas, cs * 150.0, sn * 150.0, cs * (150.0 + hh), sn * (150.0 + hh), withAlpha(accent, 0.35), 8.0)
        spSegR(canvas, cs * 140.0, sn * 140.0, cs * (150.0 + hh), sn * (150.0 + hh), rgba(255.0, 255.0, 255.0, 0.95), 2.0)
        spDot(canvas, cs * (150.0 + hh), sn * (150.0 + hh), 2.2, rgba(255.0, 255.0, 255.0, 0.98))
    }

    // 数字（动态适配 App 速度表满刻度）
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 105 ? 10 : 20)
    let bigMod = maxInt <= 30 ? 5 : 20
    v = 0
    while v <= maxInt {
        let a = (135.0 + (toDouble(v) / scaleMax) * 270.0) * spRad
        let passed = toDouble(v) <= speed + 0.6
        if v % bigMod == 0 {
            let col = passed ? withAlpha(mixColor(accent, white, 0.22), 0.98) : rgba(200.0, 212.0, 230.0, 0.84)
            canvas.drawText(text: "\(v)", x: dCos(a) * 131.0, y: dSin(a) * 131.0, size: 16.0, weight: DashFontWeight.heavy, color: col, align: DashTextAlign.center, monoDigits: true, kern: 0.4)
        } else {
            let col = passed ? withAlpha(accent, 0.80) : rgba(150.0, 166.0, 190.0, 0.50)
            canvas.drawText(text: "\(v)", x: dCos(a) * 133.5, y: dSin(a) * 133.5, size: 9.0, weight: DashFontWeight.heavy, color: col, align: DashTextAlign.center, monoDigits: true, kern: 0.3)
        }
        v = v + nStep
    }

    // 内盘 r=112
    spDot(canvas, 0.0, 0.0, 112.0, rgba(8.0, 9.0, 14.0, 1.0))
    canvas.drawRadialGradient(cx: -20.0, cy: -26.0, radius: 108.0, colors: [rgba(34.0, 42.0, 60.0, 0.90), rgba(16.0, 20.0, 30.0, 0.50), rgba(8.0, 9.0, 14.0, 0.0)], locations: [0.04, 0.58, 1.0])
    spRing(canvas, 0.0, 0.0, 112.0, rgba(228.0, 238.0, 250.0, 0.22), 1.4)
    spRing(canvas, 0.0, 0.0, 102.0, rgba(255.0, 255.0, 255.0, 0.05), 1.0)
    if true {
        let la = lean * spRad
        spSeg(canvas, -dCos(la) * 94.0, -dSin(la) * 94.0, dCos(la) * 94.0, dSin(la) * 94.0, rgba(255.0, 255.0, 255.0, 0.075), 1.2)
        spDot(canvas, -dCos(la) * 94.0, -dSin(la) * 94.0, 1.9, withAlpha(accent, 0.62))
        spDot(canvas, dCos(la) * 94.0, dSin(la) * 94.0, 1.9, withAlpha(accent, 0.62))
    }
    // 档位名
    let gcol = nm > 0.3 ? mixColor(accent, cyan, 0.35 * nm) : accent
    let gs = strLen(gearName) > 8 ? 11.0 : 12.0
    canvas.drawText(text: gearName, x: 0.0, y: -80.0, size: gs, weight: DashFontWeight.bold, color: withAlpha(mixColor(gcol, white, 0.12), 0.97), align: DashTextAlign.center, kern: 2.8)
    if true {
        let half = toDouble(strLen(gearName)) * (gs * 0.62 + 2.8) * 0.5 + 9.0
        spTri(canvas, -half - 7.0, -83.0, -half, -83.0, -half, -77.0, withAlpha(gcol, 0.78))
        spTri(canvas, half + 7.0, -83.0, half, -83.0, half, -77.0, withAlpha(gcol, 0.78))
    }
    let isLock = (mode == -2 || mode == 0) && speed < 0.8
    let glyph = isLock ? spLockGlyph(mode) : "\(roundInt(speed))"
    if isLock {
        canvas.drawGradientText(text: glyph, x: 0.0, y: 4.0, size: 132.0, colors: [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.45), 1.0), withAlpha(accent, 1.0)], glowColor: withAlpha(accent, 0.36), skew: 0.0, align: DashTextAlign.center, kern: 0.0, horizontal: false)
    } else {
        canvas.drawGradientText(text: glyph, x: 0.0, y: 4.0, size: 132.0, colors: [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.45), 1.0), withAlpha(accent, 1.0)], glowColor: withAlpha(accent, 0.36), skew: 0.0, align: DashTextAlign.center, kern: 0.0, horizontal: false)
    }
    if isLock {
        canvas.drawText(text: spLockSub(mode), x: 0.0, y: 68.0, size: 11.5, weight: DashFontWeight.bold, color: withAlpha(accent, 0.96), align: DashTextAlign.center, kern: 5.0)
    } else {
        canvas.drawText(text: "KM/H", x: 0.0, y: 68.0, size: 11.5, weight: DashFontWeight.bold, color: withAlpha(accent, 0.85), align: DashTextAlign.center, kern: 5.0)
    }
    canvas.drawText(text: "SPECTRA", x: 0.0, y: 90.0, size: 8.0, weight: DashFontWeight.bold, color: rgba(170.0, 186.0, 210.0, 0.34), align: DashTextAlign.center, kern: 4.6)

    canvas.restore()
}

// MARK: - ZEEHO SPORT 过场：声谱爆散（1.1s）

private func spCinema(canvas: DashCanvas, work: DashRect, sx: Double, sy: Double, u: Double, elapsed: Double) {
    let acc = rgba(255.0, 32.0, 62.0)
    let white = rgba(255.0, 255.0, 255.0)
    let cx = work.minX + 512.0 * sx
    let cy = work.minY + 240.0 * sy
    var veil = 0.0
    var burst = 0.0
    var wmA = 0.0
    var sc = 1.0
    var kern = 14.0
    var retract = 0.0

    if elapsed < 0.34 {
        let p = elapsed / 0.34
        let e = smoothstep(p)
        veil = 0.97 * e
        burst = e
    } else if elapsed < 0.74 {
        let p = (elapsed - 0.34) / 0.40
        veil = 0.97
        burst = 1.0
        wmA = dMin(1.0, p * 3.4)
        let q = 1.0 - (1.0 - p) * (1.0 - p) * (1.0 - p)
        sc = 1.24 - 0.24 * q
        kern = 14.0 - 10.0 * q
    } else {
        let p = (elapsed - 0.74) / 0.36
        let e = smoothstep(p)
        veil = 0.97 * (1.0 - e)
        burst = 1.0
        retract = e
        wmA = 1.0 - e
    }
    if veil > 0.004 {
        canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(4.0, 5.0, 8.0, veil))
    }

    // 64 道放射声谱
    if burst > 0.01 {
        var i = 0
        while i < 64 {
            let a = (toDouble(i) * 5.625 + elapsed * 4.0) * spRad
            let cs = dCos(a)
            let sn = dSin(a)
            let seed = toDouble((i * 37) % 240) / 240.0
            let rIn = (46.0 + seed * 30.0) * (0.5 + 0.5 * burst) + retract * 230.0
            let full = (120.0 + seed * 260.0) * burst
            let len = full - retract * 300.0
            if len >= 6.0 {
                var col = acc
                if i % 4 == 0 {
                    col = white
                } else if i % 4 == 1 {
                    col = mixColor(acc, white, 0.35)
                }
                let aa = (0.5 + 0.35 * (1.0 - seed)) * (0.35 + 0.65 * burst) * (1.0 - retract * 0.8)
                let w = (i % 4 == 0 ? 1.4 : 2.4) * u
                spSegR(canvas, cx + cs * rIn * u, cy + sn * rIn * u, cx + cs * (rIn + len) * u, cy + sn * (rIn + len) * u, withAlpha(col, aa), w)
            }
            i = i + 1
        }
    }

    // 字标（青/红双色错位残影）
    if wmA > 0.01 {
        canvas.save()
        canvas.translate(dx: cx, dy: cy)
        canvas.scale(sx: sc, sy: sc)
        canvas.translate(dx: -cx, dy: -cy)
        canvas.drawGradientText(text: "ZEEHO", x: cx - 5.0 * sx, y: cy - 12.0 * sy, size: 66.0 * u, colors: [rgba(110.0, 228.0, 255.0, 0.45 * wmA)], glowColor: rgba(0.0, 0.0, 0.0, 0.0), skew: 0.0, align: DashTextAlign.center, kern: kern * u, horizontal: false)
        canvas.drawGradientText(text: "ZEEHO", x: cx + 5.0 * sx, y: cy - 12.0 * sy, size: 66.0 * u, colors: [rgba(255.0, 32.0, 62.0, 0.55 * wmA)], glowColor: rgba(0.0, 0.0, 0.0, 0.0), skew: 0.0, align: DashTextAlign.center, kern: kern * u, horizontal: false)
        canvas.drawGradientText(text: "ZEEHO", x: cx, y: cy - 14.0 * sy, size: 66.0 * u, colors: [rgba(250.0, 252.0, 255.0, wmA), rgba(224.0, 232.0, 244.0, wmA), rgba(150.0, 162.0, 182.0, wmA)], glowColor: rgba(255.0, 255.0, 255.0, 0.28 * wmA), skew: 0.0, align: DashTextAlign.center, kern: kern * u, horizontal: false)
        canvas.drawText(text: "S P O R T", x: cx, y: cy + 38.0 * sy, size: 17.0 * u, weight: DashFontWeight.bold, color: withAlpha(acc, wmA), align: DashTextAlign.center, kern: 10.0 * u)
        spSegR(canvas, cx - 190.0 * sx, cy + 54.0 * sy, cx - 60.0 * sx, cy + 54.0 * sy, rgba(228.0, 238.0, 250.0, 0.45 * wmA), 1.4 * u)
        spSegR(canvas, cx + 60.0 * sx, cy + 54.0 * sy, cx + 190.0 * sx, cy + 54.0 * sy, rgba(228.0, 238.0, 250.0, 0.45 * wmA), 1.4 * u)
        canvas.restore()
    }
}

// MARK: - 专属氮气：声谱绽放

public func drawSpectraNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }
    let sp = ctx.screen
    let mode = spModeFromGear(ctx.s.vehicleGear)
    let accent = spAccent(mode)
    let base = mixColor(rgba(110.0, 232.0, 255.0), accent, 0.08)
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
    canvas.fillLinearGradient(rect: DashRect(x: x0, y: y0, width: wW, height: 22.0 * sy), x1: x0, y1: y0, x2: x0, y2: y0 + 22.0 * sy, colors: [withAlpha(base, 0.36 * mix * (0.7 + 0.3 * pulse)), withAlpha(base, 0.0)], locations: [0.0, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: x0, y: y1 - 22.0 * sy, width: wW, height: 22.0 * sy), x1: x0, y1: y1 - 22.0 * sy, x2: x0, y2: y1, colors: [withAlpha(base, 0.0), withAlpha(base, 0.36 * mix * (0.7 + 0.3 * pulse))], locations: [0.0, 1.0])

    // 四角括号
    let cc = withAlpha(base, 0.82 * mix * pulse)
    let m = 14.0
    let arm = 26.0
    canvas.drawLine(x1: x0 + (m + arm) * sx, y1: y0 + m * sy, x2: x0 + m * sx, y2: y0 + m * sy, color: cc, width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + m * sx, y1: y0 + m * sy, x2: x0 + m * sx, y2: y0 + (m + arm) * sy, color: cc, width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - (m + arm) * sx, y1: y0 + m * sy, x2: x1 - m * sx, y2: y0 + m * sy, color: cc, width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - m * sx, y1: y0 + m * sy, x2: x1 - m * sx, y2: y0 + (m + arm) * sy, color: cc, width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + (m + arm) * sx, y1: y1 - m * sy, x2: x0 + m * sx, y2: y1 - m * sy, color: cc, width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + m * sx, y1: y1 - m * sy, x2: x0 + m * sx, y2: y1 - (m + arm) * sy, color: cc, width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - (m + arm) * sx, y1: y1 - m * sy, x2: x1 - m * sx, y2: y1 - m * sy, color: cc, width: 2.0 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - m * sx, y1: y1 - m * sy, x2: x1 - m * sx, y2: y1 - (m + arm) * sy, color: cc, width: 2.0 * u, cap: DashLineCap.butt)

    // 3 层马赫环
    var j = 0
    while j < 3 {
        let ph = dRem(t * 0.85 + toDouble(j) / 3.0, 1.0)
        let rr = dialR + ph * 92.0 * u
        let ff = 1.0 - ph
        canvas.drawArc(cx: dialCx, cy: dialCy, radius: rr, startDeg: 0.0, endDeg: 360.0, color: withAlpha(base, ff * ff * 0.50 * mix), lineWidth: (2.4 * ff + 0.5) * u, cap: DashLineCap.butt)
        j = j + 1
    }

    // 表圈脉冲
    let bz = dialR * (205.0 / 215.0)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: bz, startDeg: 0.0, endDeg: 360.0, color: withAlpha(base, 0.20 * mix * pulse), lineWidth: 12.0 * u, cap: DashLineCap.butt)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: bz, startDeg: 0.0, endDeg: 360.0, color: withAlpha(hi, 0.90 * mix * pulse), lineWidth: 2.2 * u, cap: DashLineCap.butt)

    // 两圈回声谱柱环
    var layer = 0
    while layer < 2 {
        let rr = dialR * (1.075 + 0.085 * toDouble(layer))
        let dir = layer == 1 ? -1.0 : 1.0
        var i = 0
        while i < 48 {
            let a = (toDouble(i) * 7.5 + t * 16.0 * dir + toDouble(layer) * 3.75) * spRad
            let wv = 0.5 + 0.5 * dSin(toDouble(i) * 0.82 + t * 6.2 + toDouble(layer) * 1.6)
            let hh = (4.0 + 13.0 * wv * pulse) * mix * (1.0 - toDouble(layer) * 0.32)
            let cs = dCos(a)
            let sn = dSin(a)
            spSegR(canvas, dialCx + cs * rr, dialCy + sn * rr, dialCx + cs * (rr + hh * u), dialCy + sn * (rr + hh * u), withAlpha(mixColor(base, hi, 0.2 + 0.6 * wv), 0.50 * mix * (1.0 - toDouble(layer) * 0.25)), 2.0 * u)
            i = i + 1
        }
        layer = layer + 1
    }

    // 外侧细速度线（8 条）
    var i = 0
    while i < 8 {
        let left = i % 2 == 0
        let seed = dRem(toDouble(i) * 0.6180339, 1.0)
        let yy = y0 + (28.0 + seed * 424.0) * sy
        let ph = dRem(t * 0.62 + seed * 2.3, 1.0)
        let len = (62.0 + toDouble((i * 41) % 80)) * sx
        let aa = dSin(ph * spPi) * 0.42 * mix * (0.55 + 0.45 * pulse)
        if aa > 0.012 {
            if left {
                let hd = dialCx - dialR - 30.0 * sx - ph * 320.0 * sx
                spSegR(canvas, hd, yy, hd - len, yy, withAlpha(mixColor(base, hi, 0.4), aa), 1.4 * u)
            } else {
                let hd = dialCx + dialR + 30.0 * sx + ph * 320.0 * sx
                spSegR(canvas, hd, yy, hd + len, yy, withAlpha(mixColor(base, hi, 0.4), aa), 1.4 * u)
            }
        }
        i = i + 1
    }

    canvas.restore()
}

// MARK: - 主入口

public func drawSpectraTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "spectra", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let mode = spMode(ctx)
    let isSport = mode == 4
    let accent = spAccent(mode)
    let gearName = spName(mode)
    let gearRaw = spRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: spPalette.bgPrimary)
    canvas.drawRadialGlow(cx: dialCx, cy: dialCy, radius: 460.0 * u, innerColor: withAlpha(accent, 0.048), outerColor: withAlpha(accent, 0.0))
    canvas.fillLinearGradient(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: 54.0 * sy), x1: work.minX, y1: work.minY, x2: work.minX, y2: work.minY + 54.0 * sy, colors: [rgba(0.0, 0.0, 0.0, 0.26), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: work.minX, y: work.maxY - 54.0 * sy, width: work.width, height: 54.0 * sy), x1: work.minX, y1: work.maxY - 54.0 * sy, x2: work.minX, y2: work.maxY, colors: [rgba(0.0, 0.0, 0.0, 0.0), rgba(0.0, 0.0, 0.0, 0.30)], locations: [0.0, 1.0])

    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()

    let leftAlpha = 1.0 - musicMix
    if leftAlpha > 0.02 {
        spLeft(canvas, work, sx, sy, u, ctx, s, accent, gearName, gearRaw, leftAlpha, -10.0 * sy * musicMix)
        spRight(canvas, work, sx, sy, u, ctx, s, accent, hasPower, kw, isRegen, tireMix, leftAlpha, -10.0 * sy * musicMix)
    }
    if musicMix > 0.02 {
        spMedia(canvas, work, sx, sy, u, ctx, s, accent, musicMix, t)
        spStrip(canvas, work, sx, sy, u, ctx, s, accent, gearName, hasPower, kw, isRegen, musicMix, t)
    }

    spDial(canvas, ctx, s, accent, dialCx, dialCy, dialR, mode, gearName, gearRaw, hasPower, kw, isRegen, musicMix, t)

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.1 {
        spCinema(canvas, work, sx, sy, u, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}
