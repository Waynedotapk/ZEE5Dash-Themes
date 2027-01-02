// Copyright (c) 2026 MUSE & ZEE5Dash Contributors
// RONIN v1.0 — Blade-Type Racing Cluster for ZEEHO AE5i (1024x480)
// 240-deg open dial · 12px blade speed band · skewed heavy italic type · bottom gear throat
// slanted telemetry · single-slash sport cinema · slash-wind nitro

import Foundation

// @ninebot-theme
// id: ronin
// name: RONIN
// shortTag: RONIN
// subtitle: 刀刃式竞速盘 · 240° 开口 · 宽刃速度带 · 斜切分区 · 斩线氮气
// author: MUSE
// appearance: dark
// brands: all
// screens: all
// tags: racing, blade, gear, music
// entry: drawRoninTheme
// nitroEntry: drawRoninNitro
// nitroOpaqueTakeover: false
// reactive: true
// navigation: false
// mapBackdrop: false
// continuousDynamic: false
// usesGear: true
// customWallpaper: false


private let roRad: Double = 0.017453292519943295
private let roTau: Double = 6.283185307179586
private let roPi: Double = 3.141592653589793

private let roPalette = DashThemePalette(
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

private func roModeFromGear(_ gear: VehicleGearReading) -> Int {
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

private func roMode(_ ctx: DashThemeContext) -> Int {
    return roModeFromGear(ctx.effectiveGear)
}

private func roAccent(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(138.0, 174.0, 214.0) }
    if mode == 0 || mode == 5 { return rgba(56.0, 178.0, 255.0) }
    if mode == -1 { return rgba(255.0, 122.0, 28.0) }
    if mode == 1 { return rgba(154.0, 166.0, 182.0) }
    if mode == 2 { return rgba(34.0, 232.0, 188.0) }
    if mode == 4 { return rgba(255.0, 32.0, 62.0) }
    return rgba(255.0, 182.0, 48.0)
}

private func roName(_ mode: Int) -> String {
    if mode == -2 { return "PARK" }
    if mode == 0 { return "HILL HOLD" }
    if mode == 5 { return "NEUTRAL" }
    if mode == -1 { return "REVERSE" }
    if mode == 1 { return "ASSIST" }
    if mode == 2 { return "ECO" }
    if mode == 4 { return "ZEEHO SPORT" }
    return "STREET"
}

private func roRaw(_ mode: Int) -> Int {
    if mode >= 1 && mode <= 4 { return mode }
    return 0
}

private func roLockGlyph(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    return ""
}

private func roLockSub(_ mode: Int) -> String {
    if mode == -2 { return "LOCKED" }
    if mode == 0 { return "HOLD" }
    return ""
}

private func roLetter(_ mode: Int) -> String {
    if mode == -2 { return "P" }
    if mode == 0 { return "H" }
    if mode == 5 { return "N" }
    if mode == -1 { return "R" }
    return ""
}

private func roMd(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(40.0, 48.0, 62.0) }
    if mode == 0 || mode == 5 { return rgba(38.0, 50.0, 68.0) }
    if mode == 2 { return rgba(42.0, 60.0, 70.0) }
    if mode == 3 { return rgba(62.0, 56.0, 46.0) }
    if mode == 4 { return rgba(40.0, 42.0, 50.0) }
    if mode == -1 { return rgba(66.0, 48.0, 36.0) }
    return rgba(48.0, 53.0, 62.0)
}

private func roMl(_ mode: Int) -> DashColor {
    if mode == -2 { return rgba(168.0, 184.0, 206.0) }
    if mode == 0 || mode == 5 { return rgba(178.0, 202.0, 232.0) }
    if mode == 2 { return rgba(194.0, 222.0, 230.0) }
    if mode == 3 { return rgba(226.0, 212.0, 188.0) }
    if mode == 4 { return rgba(178.0, 184.0, 198.0) }
    if mode == -1 { return rgba(226.0, 196.0, 164.0) }
    return rgba(186.0, 192.0, 204.0)
}

private func roFmtMMSS(_ totalSec: Double) -> String {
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



private func roPill(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: rgba(0.0, 0.0, 0.0, 0.0), radius: r)
}

private func roPill2(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ fill: DashColor, _ stroke: DashColor) {
    if w <= 0.1 || h <= 0.1 { return }
    canvas.drawPill(rect: DashRect(x: x, y: y, width: w, height: h), fill: fill, stroke: stroke, radius: r)
}

private func roSeg(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.butt)
}

private func roSegR(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ color: DashColor, _ w: Double) {
    canvas.drawLine(x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: w, cap: DashLineCap.round)
}

private func roDot(canvas: DashCanvas, _ x: Double, _ y: Double, _ r: Double, _ color: DashColor) {
    canvas.fillCircle(cx: x, cy: y, radius: r, color: color)
}

private func roRing(canvas: DashCanvas, _ cx: Double, _ cy: Double, _ r: Double, _ color: DashColor, _ w: Double) {
    canvas.drawArc(cx: cx, cy: cy, radius: r, startDeg: 0.0, endDeg: 360.0, color: color, lineWidth: w, cap: DashLineCap.butt)
}

private func roTri(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func roQuad(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
}

private func roQuadS(canvas: DashCanvas, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ x3: Double, _ y3: Double, _ x4: Double, _ y4: Double, _ fill: DashColor, _ stroke: DashColor, _ sw: Double) {
    let path = DashPath()
    path.moveTo(x1, y1)
    path.lineTo(x2, y2)
    path.lineTo(x3, y3)
    path.lineTo(x4, y4)
    path.close()
    canvas.fillPath(path: path, color: fill)
    canvas.strokePath(path: path, color: stroke, lineWidth: sw, cap: DashLineCap.butt, join: DashLineJoin.miter)
}

private func roHair(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ color: DashColor) {
    canvas.fillRect(rect: DashRect(x: x, y: y, width: w, height: h), color: color)
}



// 齐平分段条（frac 0..1；halo=1 时带柔光底）
private func roSegBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ gap: Double, _ radius: Double, _ halo: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1)) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        roPill(canvas, bx, y, sw, h, radius, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = dMax(sw * 0.18, sw * f)
            if halo > 0.01 {
                roPill(canvas, bx - 1.0, y - 1.5, fw + 2.0, h + 3.0, radius + 1.0, withAlpha(col, 0.20 * alpha * halo))
            }
            roPill2(canvas, bx, y, fw, h, radius, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.25), 0.45 * alpha))
        }
        i = i + 1
    }
}

// 斜切分段条（平行四边形）
private func roSegBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ frac: Double, _ col: DashColor, _ alpha: Double, _ sk: Double, _ gap: Double) {
    if n <= 0 || w <= 1.0 { return }
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        roQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(28.0, 35.0, 48.0, 0.95 * alpha))
        let f = dClamp(frac * toDouble(n) - toDouble(i), 0.0, 1.0)
        if f > 0.02 {
            let fw = sw * f
            roQuadS(canvas, bx + sk, y, bx + sk + fw, y, bx + fw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha), withAlpha(lightenColor(col, 0.3), 0.4 * alpha), 1.0)
        }
        i = i + 1
    }
}

// 中心零位双极条（kw：负=动能回收，正=输出）
private func roBiBarH(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor, _ gap: Double, _ halo: Double) {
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
private func roBiBarSkew(canvas: DashCanvas, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ n: Int, _ zeroIdx: Int, _ kw: Double, _ alpha: Double, _ posCol: DashColor, _ negCol: DashColor) {
    if n <= 0 || w <= 1.0 { return }
    let gap = 2.0
    let sk = 4.0
    let sw = (w - gap * toDouble(n - 1) - sk) / toDouble(n)
    var i = 0
    while i < n {
        let bx = x + toDouble(i) * (sw + gap)
        roQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, rgba(26.0, 33.0, 46.0, 0.95 * alpha))
        i = i + 1
    }
    let negN = zeroIdx
    let posN = n - zeroIdx
    if kw < -0.03 {
        let cnt = roundInt(dClamp(-kw / 1.5, 0.0, 1.0) * toDouble(negN))
        var j = 0
        while j < cnt {
            let bx = x + toDouble(zeroIdx - 1 - j) * (sw + gap)
            roQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(negCol, 0.95 * alpha))
            j = j + 1
        }
    } else {
        let cnt = roundInt(dClamp(kw / 7.2, 0.0, 1.0) * toDouble(posN))
        var j = 0
        while j < cnt {
            let t = toDouble(j) / toDouble(iMax(1, posN - 1))
            let col = mixColor(posCol, rgba(255.0, 255.0, 255.0), 0.10 + 0.40 * t)
            let bx = x + toDouble(zeroIdx + j) * (sw + gap)
            roQuad(canvas, bx + sk, y, bx + sk + sw, y, bx + sw, y + h, bx, y + h, withAlpha(col, 0.95 * alpha))
            j = j + 1
        }
    }
    let zx = x + w * (toDouble(zeroIdx) / toDouble(n))
    canvas.fillRect(rect: DashRect(x: zx - 0.7, y: y - 4.0, width: 1.4, height: h + 8.0), color: rgba(230.0, 240.0, 252.0, 0.55 * alpha))
}


// MARK: - 音乐舞台（三区之左：封面 + 歌名 + 大字蓝牙歌词）

private func roMedia(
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
        roPill(canvas, x0 + (352.0 + toDouble(ei) * 7.0) * sx, y0 + (60.0 - eh) * sy, 3.0 * sx, eh * sy, 1.5 * sx, withAlpha(accent, 0.85 * alpha))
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
    canvas.drawLine(x1: ax - 4.5 * sx, y1: ay - 4.5 * sy, x2: ax + asz + 4.5 * sx, y2: ay - 4.5 * sy, color: withAlpha(accent, 0.9 * alpha), width: 1.4 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax - 4.5 * sx, y1: ay + asz + 4.5 * sy, x2: ax + asz + 4.5 * sx, y2: ay + asz + 4.5 * sy, color: withAlpha(accent, 0.9 * alpha), width: 1.4 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax - 4.5 * sx, y1: ay - 4.5 * sy, x2: ax - 4.5 * sx, y2: ay + asz + 4.5 * sy, color: withAlpha(accent, 0.9 * alpha), width: 1.4 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: ax + asz + 4.5 * sx, y1: ay - 4.5 * sy, x2: ax + asz + 4.5 * sx, y2: ay + asz + 4.5 * sy, color: withAlpha(accent, 0.9 * alpha), width: 1.4 * u, cap: DashLineCap.butt)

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
    canvas.drawText(text: roFmtMMSS(s.mediaDurationSec * prog), x: px0, y: y0 + 165.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 155.0, 176.0, 0.90 * alpha), align: DashTextAlign.left, monoDigits: true, kern: 0.6 * u)
    canvas.drawText(text: roFmtMMSS(s.mediaDurationSec), x: px0 + pw, y: y0 + 165.0 * sy, size: 9.5 * u, weight: DashFontWeight.semibold, color: rgba(140.0, 155.0, 176.0, 0.90 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u)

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
    roQuad(canvas, x0 + 6.0 * sx, y0 + 244.0 * sy, x0 + (6.0 + 4.0) * sx, y0 + 244.0 * sy, x0 + 4.0 * sx, y0 + 330.0 * sy, x0, y0 + 330.0 * sy, withAlpha(accent, 0.95 * alpha))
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

private func roStrip(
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
        roSegBarSkew(canvas, xL, y0 + 125.0 * sy, wd, 8.0 * sy, 10, batFrac, barCol, alpha, 5.0 * sx, 3.0 * sx)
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
    roBiBarSkew(canvas, xL, y0 + 240.0 * sy, wd, 10.0 * sy, 24, 5, kw, alpha, accent, green)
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
    roSegBarSkew(canvas, xL, y0 + 361.0 * sy, wd, 6.0 * sy, 8, nitroPct / 100.0, rgba(120.0, 226.0, 255.0), alpha, 3.0 * sx, 3.0 * sx)
    canvas.fillRect(rect: DashRect(x: xL, y: y0 + 382.0 * sy, width: wd, height: 1.0 * u), color: rgba(140.0, 160.0, 190.0, 0.14 * alpha))

    // 6. TRIP
    canvas.drawText(text: "TRIP", x: xL, y: y0 + 402.0 * sy, size: 9.5 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * alpha), align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xR, y: y0 + 402.0 * sy, size: 13.0 * u, weight: DashFontWeight.heavy, color: rgba(233.0, 240.0, 250.0, alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.3 * u)
}

// ============================================================================
// RONIN — 刀刃式竞速表盘（240° 开口 · 12px 宽刃速度带 · 底部刀喉 · 斜切氮气）
// ============================================================================

private func roSlash(canvas: DashCanvas, x: Double, y: Double, s: Double, color: DashColor, alpha: Double) {
    // 斜杠分隔符（x,y 为左上基准点，s 为缩放）
    roQuad(canvas, x + 7.0 * s, y, x + 12.0 * s, y, x + 4.0 * s, y + 8.0 * s, x - 1.0 * s, y + 8.0 * s, withAlpha(color, alpha))
}

// MARK: - 左翼

private func roLeft(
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
    let xL = work.minX + 38.0 * sx
    let xR = work.minX + 250.0 * sx
    let wd = xR - xL
    let yi = work.minY + dy
    let mutCol = rgba(126.0, 140.0, 160.0, 0.95 * alpha)
    let white = rgba(255.0, 255.0, 255.0)
    let divCol = rgba(140.0, 160.0, 190.0, 0.14 * alpha)

    // // MODE
    roQuad(canvas, xL + 3.0 * sx, yi + 50.0 * sy, xL + 8.0 * sx, yi + 50.0 * sy, xL + 3.0 * sx, yi + 62.0 * sy, xL - 2.0 * sx, yi + 62.0 * sy, withAlpha(accent, 0.95 * alpha))
    roQuad(canvas, xL + 12.0 * sx, yi + 50.0 * sy, xL + 17.0 * sx, yi + 50.0 * sy, xL + 12.0 * sx, yi + 62.0 * sy, xL + 7.0 * sx, yi + 62.0 * sy, withAlpha(accent, 0.95 * alpha))
    canvas.drawText(text: "MODE", x: xL + 26.0 * sx, y: yi + 56.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.6 * u)
    if gearRaw >= 1 {
        canvas.drawText(text: "GEAR \(gearRaw) / 4", x: xR, y: yi + 56.0 * sy, size: 9.0 * u, weight: DashFontWeight.bold, color: rgba(150.0, 164.0, 186.0, 0.85 * alpha), align: DashTextAlign.right, kern: 1.6 * u)
    }

    // 斜体重字档位名
    let gl = strLen(gearName)
    let gs = gl <= 6 ? 31.0 : (gl <= 8 ? 26.0 : 22.0)
    canvas.drawText(text: gearName, x: xL, y: yi + 94.0 * sy, size: gs * u, weight: DashFontWeight.heavy, color: withAlpha(mixColor(accent, white, 0.05), alpha), align: DashTextAlign.left, skew: 0.12, kern: 0.6 * u)

    // 4 格斜切档位条
    var i = 0
    while i < 4 {
        let on = gearRaw >= 1 && i < gearRaw
        let px = xL + toDouble(i) * 45.0 * sx
        let py = yi + 114.0 * sy
        let pw = 34.0 * sx
        let ph = 5.5 * sy
        let sk = 8.0 * sx
        if on {
            roQuadS(canvas, px + sk, py, px + sk + pw, py, px + pw, py + ph, px, py + ph, withAlpha(accent, 0.96 * alpha), rgba(255.0, 255.0, 255.0, 0.35 * alpha), 1.0)
        } else {
            roQuad(canvas, px + sk, py, px + sk + pw, py, px + pw, py + ph, px, py + ph, rgba(228.0, 238.0, 250.0, 0.14 * alpha))
        }
        i = i + 1
    }

    canvas.fillRect(rect: DashRect(x: xL + 10.0 * sx, y: yi + 134.0 * sy, width: wd - 10.0 * sx, height: 1.0 * u), color: divCol)
    roSlash(canvas, xL, yi + 130.0 * sy, sy, accent, 0.95 * alpha)

    // 时钟
    canvas.drawText(text: snapshotClockText(s), x: xL, y: yi + 174.0 * sy, size: 46.0 * u, weight: DashFontWeight.heavy, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, skew: 0.12, kern: 0.8 * u)
    let src = sourceIndicator(s: s, darkStyle: true)
    canvas.drawText(text: src.label, x: xR, y: yi + 166.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: withAlpha(src.color, 0.92 * alpha), align: DashTextAlign.right, kern: 1.4 * u)
    canvas.fillRect(rect: DashRect(x: xL + 10.0 * sx, y: yi + 203.0 * sy, width: wd - 10.0 * sx, height: 1.0 * u), color: divCol)
    roSlash(canvas, xL, yi + 199.0 * sy, sy, accent, 0.95 * alpha)

    // 电量
    canvas.drawText(text: "BATTERY", x: xL, y: yi + 224.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.2 * u)
    if let vt = ctx.battery.voltageText {
        canvas.drawText(text: vt, x: xR, y: yi + 224.0 * sy, size: 13.0 * u, weight: DashFontWeight.semibold, color: rgba(206.0, 220.0, 238.0, 0.88 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.6 * u)
    }
    if ctx.battery.hasData {
        let pct = ctx.battery.percent ?? 0
        let low = pct <= 20
        let c0 = low ? rgba(255.0, 120.0, 132.0) : rgba(255.0, 255.0, 255.0, 0.97)
        let c1 = low ? rgba(255.0, 72.0, 88.0) : rgba(196.0, 208.0, 226.0)
        canvas.drawGradientText(text: ctx.battery.percentText, x: xL, y: yi + 261.0 * sy, size: 40.0 * u, colors: [withAlpha(c0, alpha), withAlpha(c1, alpha)], glowColor: low ? withAlpha(rgba(255.0, 72.0, 88.0), 0.26 * alpha) : withAlpha(accent, 0.26 * alpha), skew: 0.08, align: DashTextAlign.left, kern: 0.6 * u, horizontal: false)
        roSegBarSkew(canvas, xL, yi + 281.0 * sy, 212.0 * sx, 8.0 * sy, 10, dClamp(toDouble(pct) / 100.0, 0.0, 1.0), low ? rgba(255.0, 56.0, 76.0) : accent, alpha, 6.0 * sx, 3.0 * sx)
    } else {
        canvas.drawText(text: "--", x: xL, y: yi + 261.0 * sy, size: 40.0 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.9 * alpha), align: DashTextAlign.left)
    }

    // 续航
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "续航 RANGE", x: xL, y: yi + 303.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.2 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: "EST.", x: xR, y: yi + 303.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(140.0, 154.0, 176.0, 0.82 * alpha), align: DashTextAlign.right, kern: 1.8 * u)
    if let rk = s.vehicleRangeKm {
        canvas.drawText(text: "\(fmt0(rk)) km", x: xL, y: yi + 327.0 * sy, size: 22.0 * u, weight: DashFontWeight.heavy, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, skew: 0.06, kern: 0.4 * u)
    } else {
        canvas.drawText(text: "-- km", x: xL, y: yi + 327.0 * sy, size: 22.0 * u, weight: DashFontWeight.heavy, color: rgba(160.0, 176.0, 198.0, 0.85 * alpha), align: DashTextAlign.left)
    }

    canvas.fillRect(rect: DashRect(x: xL + 10.0 * sx, y: yi + 349.0 * sy, width: wd - 10.0 * sx, height: 1.0 * u), color: divCol)
    roSlash(canvas, xL, yi + 345.0 * sy, sy, accent, 0.95 * alpha)

    // 行程
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "行程 TRIP", x: xL, y: yi + 369.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.2 * u)
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.drawText(text: roFmtMMSS(s.displayedTripDurationSec), x: xR, y: yi + 369.0 * sy, size: 11.0 * u, weight: DashFontWeight.semibold, color: rgba(150.0, 164.0, 186.0, 0.90 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 1.0 * u)
    canvas.drawText(text: "\(fmt1(s.displayedTripDistanceKm)) km", x: xL, y: yi + 395.0 * sy, size: 21.0 * u, weight: DashFontWeight.heavy, color: rgba(244.0, 248.0, 255.0, 0.96 * alpha), align: DashTextAlign.left, monoDigits: true, skew: 0.06, kern: 0.4 * u)
    canvas.setFontDesign(design: DashFontDesign.standard)
    canvas.drawText(text: "均速 \(roundInt(s.avgSpeedKmh)) km/h", x: xR, y: yi + 396.0 * sy, size: 11.0 * u, weight: DashFontWeight.medium, color: rgba(136.0, 150.0, 170.0, 0.92 * alpha), align: DashTextAlign.right)
    canvas.setFontDesign(design: DashFontDesign.mecha)
}

// MARK: - 右翼

private func roRight(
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
    let xR = work.minX + 988.0 * sx
    let xL = work.minX + 772.0 * sx
    let wd = xR - xL
    let yi = work.minY + dy
    let green = rgba(46.0, 232.0, 158.0)
    let mutCol = rgba(126.0, 140.0, 160.0, 0.95 * alpha)
    let divCol = rgba(140.0, 160.0, 190.0, 0.14 * alpha)

    canvas.drawText(text: "POWER", x: xR, y: yi + 60.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.right, kern: 2.2 * u)
    if hasPower {
        if isRegen {
            canvas.drawText(text: "kW", x: xR, y: yi + 114.0 * sy, size: 14.0 * u, weight: DashFontWeight.bold, color: withAlpha(lightenColor(green, 0.25), alpha), align: DashTextAlign.right, kern: 0.4 * u)
            canvas.drawGradientText(text: "-\(fmt1(dAbs(kw)))", x: xR - 36.0 * sx, y: yi + 114.0 * sy, size: 48.0 * u, colors: [rgba(232.0, 255.0, 246.0, alpha), rgba(143.0, 245.0, 204.0, alpha), rgba(70.0, 220.0, 170.0, alpha)], glowColor: withAlpha(green, 0.30 * alpha), skew: 0.08, align: DashTextAlign.right, kern: 0.0, horizontal: false)
        } else {
            canvas.drawText(text: "kW", x: xR, y: yi + 114.0 * sy, size: 14.0 * u, weight: DashFontWeight.bold, color: withAlpha(accent, alpha), align: DashTextAlign.right, kern: 0.4 * u)
            canvas.drawGradientText(text: fmt1(dAbs(kw)), x: xR - 36.0 * sx, y: yi + 114.0 * sy, size: 48.0 * u, colors: [rgba(255.0, 255.0, 255.0, alpha), rgba(240.0, 245.0, 252.0, alpha), rgba(188.0, 202.0, 224.0, alpha)], glowColor: withAlpha(accent, 0.30 * alpha), skew: 0.08, align: DashTextAlign.right, kern: 0.0, horizontal: false)
        }
    } else {
        canvas.drawText(text: "kW", x: xR, y: yi + 114.0 * sy, size: 14.0 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
        canvas.drawText(text: "--", x: xR - 36.0 * sx, y: yi + 114.0 * sy, size: 48.0 * u, weight: DashFontWeight.heavy, color: rgba(126.0, 140.0, 160.0, 0.85 * alpha), align: DashTextAlign.right)
    }

    roBiBarSkew(canvas, xL, yi + 136.0 * sy, wd, 10.0 * sy, 44, 8, kw, alpha, accent, green)
    canvas.drawText(text: "-1.5", x: xL, y: yi + 158.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(120.0, 134.0, 156.0, 0.85 * alpha), align: DashTextAlign.left, kern: 0.6 * u)
    canvas.drawText(text: "+7.2 kW", x: xR, y: yi + 158.0 * sy, size: 8.5 * u, weight: DashFontWeight.bold, color: rgba(120.0, 134.0, 156.0, 0.85 * alpha), align: DashTextAlign.right, kern: 0.6 * u)

    canvas.fillRect(rect: DashRect(x: xL + 10.0 * sx, y: yi + 174.0 * sy, width: wd - 10.0 * sx, height: 1.0 * u), color: divCol)
    roSlash(canvas, xL, yi + 170.0 * sy, sy, accent, 0.95 * alpha)

    canvas.drawText(text: "MAX SPEED", x: xL, y: yi + 198.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(s.maxSpeedKmh)) km/h", x: xR, y: yi + 198.0 * sy, size: 15.0 * u, weight: DashFontWeight.heavy, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    canvas.drawText(text: "AVG SPEED", x: xL, y: yi + 224.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(s.avgSpeedKmh)) km/h", x: xR, y: yi + 224.0 * sy, size: 15.0 * u, weight: DashFontWeight.heavy, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    canvas.drawText(text: "LEAN ANGLE", x: xL, y: yi + 250.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
    canvas.drawText(text: "\(roundInt(dAbs(s.leanAngleDeg)))°", x: xR, y: yi + 250.0 * sy, size: 15.0 * u, weight: DashFontWeight.heavy, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)

    canvas.fillRect(rect: DashRect(x: xL + 10.0 * sx, y: yi + 268.0 * sy, width: wd - 10.0 * sx, height: 1.0 * u), color: divCol)
    roSlash(canvas, xL, yi + 264.0 * sy, sy, accent, 0.95 * alpha)

    if tireMix > 0.02 {
        canvas.drawText(text: "TIRE PRESSURE", x: xL, y: yi + 290.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.95 * tireMix), align: DashTextAlign.left, kern: 2.0 * u)
        let tp = ctx.effectiveTires
        canvas.setFontDesign(design: DashFontDesign.standard)
        if let fp = tp.frontPressureBar {
            canvas.drawText(text: "前 \(fmt1(fp))", x: xL, y: yi + 316.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(236.0, 242.0, 252.0, tireMix), align: DashTextAlign.left)
        } else {
            canvas.drawText(text: "前 --", x: xL, y: yi + 316.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(150.0, 164.0, 186.0, tireMix), align: DashTextAlign.left)
        }
        if let rp = tp.rearPressureBar {
            canvas.drawText(text: "后 \(fmt1(rp))", x: xL + 94.0 * sx, y: yi + 316.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(236.0, 242.0, 252.0, tireMix), align: DashTextAlign.left)
        } else {
            canvas.drawText(text: "后 --", x: xL + 94.0 * sx, y: yi + 316.0 * sy, size: 15.0 * u, weight: DashFontWeight.medium, color: rgba(150.0, 164.0, 186.0, tireMix), align: DashTextAlign.left)
        }
        canvas.setFontDesign(design: DashFontDesign.mecha)
        canvas.drawText(text: "bar", x: xR, y: yi + 316.0 * sy, size: 10.0 * u, weight: DashFontWeight.semibold, color: rgba(160.0, 176.0, 198.0, 0.85 * tireMix), align: DashTextAlign.right, kern: 0.8 * u)
    } else {
        canvas.drawText(text: "G-FORCE", x: xL, y: yi + 292.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
        canvas.drawText(text: "\(fmt2(s.longitudinalG)) G", x: xR, y: yi + 292.0 * sy, size: 14.5 * u, weight: DashFontWeight.heavy, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
        let zx = xL + wd * 0.5
        canvas.fillRect(rect: DashRect(x: xL, y: yi + 306.0 * sy, width: wd, height: 1.6 * sy), color: rgba(228.0, 238.0, 250.0, 0.16 * alpha))
        let gval = s.longitudinalG
        let gcol = gval >= 0.0 ? accent : green
        let gf = dClamp(dAbs(gval) / 1.2, 0.0, 1.0) * wd * 0.5
        if gval >= 0.0 {
            canvas.fillRect(rect: DashRect(x: zx, y: yi + 305.0 * sy, width: dMax(2.0, gf), height: 2.6 * sy), color: withAlpha(gcol, 0.96 * alpha))
            roDot(canvas, zx + gf, yi + 306.3 * sy, 2.4 * u, rgba(255.0, 255.0, 255.0, 0.94 * alpha))
        } else {
            canvas.fillRect(rect: DashRect(x: zx - dMax(2.0, gf), y: yi + 305.0 * sy, width: dMax(2.0, gf), height: 2.6 * sy), color: withAlpha(gcol, 0.96 * alpha))
            roDot(canvas, zx - gf, yi + 306.3 * sy, 2.4 * u, rgba(255.0, 255.0, 255.0, 0.94 * alpha))
        }
        canvas.fillRect(rect: DashRect(x: zx - 0.6, y: yi + 302.0 * sy, width: 1.2, height: 8.0 * sy), color: rgba(230.0, 240.0, 252.0, 0.50 * alpha))
        canvas.drawText(text: "PEAK POWER", x: xL, y: yi + 330.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 1.8 * u)
        canvas.drawText(text: "\(fmt1(s.peakPowerWatts / 1000.0)) kW", x: xR, y: yi + 330.0 * sy, size: 14.5 * u, weight: DashFontWeight.heavy, color: rgba(236.0, 242.0, 252.0, 0.96 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    }

    canvas.fillRect(rect: DashRect(x: xL + 10.0 * sx, y: yi + 350.0 * sy, width: wd - 10.0 * sx, height: 1.0 * u), color: divCol)
    roSlash(canvas, xL, yi + 346.0 * sy, sy, accent, 0.95 * alpha)

    let nitroPct = dClamp(s.nitro.levelPercent, 0.0, 100.0)
    canvas.drawText(text: "NITRO", x: xL, y: yi + 372.0 * sy, size: 10.0 * u, weight: DashFontWeight.bold, color: mutCol, align: DashTextAlign.left, kern: 2.0 * u)
    canvas.drawText(text: "\(roundInt(nitroPct))%", x: xR, y: yi + 372.0 * sy, size: 11.5 * u, weight: DashFontWeight.bold, color: rgba(120.0, 228.0, 255.0, 0.95 * alpha), align: DashTextAlign.right, monoDigits: true, kern: 0.4 * u)
    roSegBarSkew(canvas, xL, yi + 383.0 * sy, wd, 7.0 * sy, 10, nitroPct / 100.0, rgba(120.0, 226.0, 255.0), alpha, 5.0 * sx, 3.0 * sx)
}

// MARK: - 中央表盘（240° 开口 · 宽刃速度带）

private func roDial(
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
    let sweep = frac * 240.0
    let speedDeg = 150.0 + sweep
    let lean = dClamp(s.leanAngleDeg, -42.0, 42.0)
    let nitroMix = dClamp(ctx.fx.nitroMix, 0.0, 1.0)
    let nitroOn = nitroMix > 0.35
    let delta = dClamp(ctx.fx.deltaSpeedFrac, 0.0, 1.0)

    canvas.save()
    canvas.translate(dx: cx, dy: cy)
    canvas.scale(sx: k, sy: k)

    // 外缘细线（仅扫角内）
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 214.5, startDeg: 150.0, endDeg: 390.0, color: rgba(228.0, 238.0, 250.0, 0.26), lineWidth: 1.3, cap: DashLineCap.butt)

    // 12px 宽刃速度带（暗轨）
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 206.0, startDeg: 150.0, endDeg: 390.0, color: rgba(12.0, 14.0, 20.0, 1.0), lineWidth: 12.0, cap: DashLineCap.butt)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 210.6, startDeg: 150.0, endDeg: 390.0, color: rgba(255.0, 255.0, 255.0, 0.05), lineWidth: 2.2, cap: DashLineCap.butt)
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 201.2, startDeg: 150.0, endDeg: 390.0, color: rgba(0.0, 0.0, 0.0, 0.55), lineWidth: 2.0, cap: DashLineCap.butt)
    // 5 个暗槽
    var si = 1
    while si <= 5 {
        let a = (150.0 + toDouble(si) * 40.0) * roRad
        roSeg(canvas, dCos(a) * 200.0, dSin(a) * 200.0, dCos(a) * 212.0, dSin(a) * 212.0, rgba(5.0, 6.0, 8.0, 1.0), 2.4)
        si = si + 1
    }

    if sweep > 0.3 {
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 206.0, startDeg: 150.0, endDeg: speedDeg, color: withAlpha(mixColor(mixColor(accent, rgba(4.0, 5.0, 8.0), 0.45), accent, 0.6), 0.96), lineWidth: 10.8, cap: DashLineCap.butt)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 206.0, startDeg: 150.0, endDeg: speedDeg, color: withAlpha(accent, 0.34), lineWidth: 12.0, cap: DashLineCap.butt)
        // 刃口高光
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 210.9, startDeg: 150.0, endDeg: speedDeg, color: withAlpha(lightenColor(accent, 0.55), 0.92), lineWidth: 1.3, cap: DashLineCap.butt)
        // 内侧阴影
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 200.8, startDeg: 150.0, endDeg: speedDeg, color: rgba(0.0, 0.0, 0.0, 0.42), lineWidth: 1.8, cap: DashLineCap.butt)
        // 加速拖尾
        let tail = 5.0 + 26.0 * delta
        var ts = 0
        while ts < 5 {
            let f1 = dClamp(speedDeg - toDouble(ts) * tail / 5.0, 150.0, speedDeg)
            let f0 = dClamp(speedDeg - toDouble(ts + 1) * tail / 5.0, 150.0, speedDeg)
            if f1 > f0 {
                let fr = 1.0 - toDouble(ts) / 5.0
                canvas.drawArc(cx: 0.0, cy: 0.0, radius: 210.9, startDeg: f0, endDeg: f1, color: withAlpha(lightenColor(accent, 0.70), 0.50 * fr * fr), lineWidth: 1.4 + 2.4 * fr, cap: DashLineCap.round)
            }
            ts = ts + 1
        }
        // 刃尖（白色三角 + 档位色描边）
        let sa = speedDeg * roRad
        let nx = dCos(sa)
        let ny = dSin(sa)
        let tx = -ny
        let ty = nx
        let ax = nx * 206.0 + tx * 12.0
        let ay = ny * 206.0 + ty * 12.0
        let bx = nx * 212.2 - tx * 3.0
        let by = ny * 212.2 - ty * 3.0
        let dx2 = nx * 199.8 - tx * 3.0
        let dy2 = ny * 199.8 - ty * 3.0
        roTri(canvas, ax, ay, bx, by, dx2, dy2, rgba(255.0, 255.0, 255.0, 0.97))
        roSeg(canvas, ax, ay, bx, by, withAlpha(accent, 0.9), 1.0)
        roSeg(canvas, bx, by, dx2, dy2, withAlpha(accent, 0.9), 1.0)
        roSeg(canvas, dx2, dy2, ax, ay, withAlpha(accent, 0.9), 1.0)
    }

    // 刻度带 r 185..198
    var v = 0
    while v <= 80 {
        let tFrac = toDouble(v) / 80.0
        let a = (150.0 + tFrac * 240.0) * roRad
        let passed = tFrac <= frac + 0.001
        let major = v % 10 == 0
        let mid = v % 5 == 0 && !major
        let rIn = major ? 185.0 : (mid ? 190.0 : 194.0)
        let rOut = 198.0
        var col = rgba(150.0, 168.0, 194.0, 0.32)
        var lw = 0.9
        if major {
            col = passed ? withAlpha(accent, 0.97) : rgba(228.0, 238.0, 250.0, 0.84)
            lw = 2.0
        } else if mid {
            col = passed ? withAlpha(accent, 0.72) : rgba(176.0, 192.0, 214.0, 0.50)
            lw = 1.3
        } else {
            if passed { col = withAlpha(accent, 0.50) }
        }
        roSeg(canvas, dCos(a) * rIn, dSin(a) * rIn, dCos(a) * rOut, dSin(a) * rOut, col, lw)
        v = v + 1
    }

    // 数字（斜体，动态适配 App 速度表满刻度）
    let maxInt = roundInt(scaleMax)
    let nStep = maxInt <= 30 ? 5 : (maxInt <= 105 ? 10 : 20)
    let bigMod = maxInt <= 30 ? 5 : 20
    v = 0
    while v <= maxInt {
        let a = (150.0 + (toDouble(v) / scaleMax) * 240.0) * roRad
        let passed = toDouble(v) <= speed + 0.6
        if v % bigMod == 0 {
            let col = passed ? withAlpha(mixColor(accent, white, 0.25), 0.98) : rgba(200.0, 212.0, 230.0, 0.84)
            canvas.drawText(text: "\(v)", x: dCos(a) * 170.0, y: dSin(a) * 170.0, size: 16.0, weight: DashFontWeight.heavy, color: col, align: DashTextAlign.center, monoDigits: true, skew: 0.10, kern: 0.6)
        } else {
            let col = passed ? withAlpha(accent, 0.82) : rgba(150.0, 166.0, 190.0, 0.50)
            canvas.drawText(text: "\(v)", x: dCos(a) * 174.5, y: dSin(a) * 174.5, size: 9.5, weight: DashFontWeight.heavy, color: col, align: DashTextAlign.center, monoDigits: true, skew: 0.10, kern: 0.4)
        }
        v = v + nStep
    }

    // 精密细弧 r=152
    canvas.drawArc(cx: 0.0, cy: 0.0, radius: 152.0, startDeg: 150.0, endDeg: 390.0, color: rgba(228.0, 238.0, 250.0, 0.12), lineWidth: 1.6, cap: DashLineCap.round)
    if sweep > 0.4 {
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 152.0, startDeg: 150.0, endDeg: speedDeg, color: withAlpha(accent, 0.16), lineWidth: 8.0, cap: DashLineCap.round)
        canvas.drawArc(cx: 0.0, cy: 0.0, radius: 152.0, startDeg: 150.0, endDeg: speedDeg, color: withAlpha(accent, 0.95), lineWidth: 2.4, cap: DashLineCap.round)
        let sa = speedDeg * roRad
        roDot(canvas, dCos(sa) * 152.0, dSin(sa) * 152.0, 5.6, withAlpha(accent, 0.28))
        roDot(canvas, dCos(sa) * 152.0, dSin(sa) * 152.0, 2.4, rgba(255.0, 255.0, 255.0, 0.97))
    }

    // 刀喉（底部缺口）
    if gearRaw >= 1 {
        canvas.drawText(text: "G E A R", x: 0.0, y: 147.0, size: 7.5, weight: DashFontWeight.bold, color: rgba(126.0, 140.0, 160.0, 0.90), align: DashTextAlign.center, kern: 3.2)
        var qi = 0
        while qi < 4 {
            let on = qi < gearRaw
            let px = -70.0 + toDouble(qi) * 36.0
            let py = 157.5
            let pw = 26.0
            let ph = 6.5
            let sk = 6.0
            if on {
                roQuadS(canvas, px + sk, py, px + sk + pw, py, px + pw, py + ph, px, py + ph, withAlpha(accent, 0.96), rgba(255.0, 255.0, 255.0, 0.32), 1.0)
            } else {
                roQuad(canvas, px + sk, py, px + sk + pw, py, px + pw, py + ph, px, py + ph, rgba(228.0, 238.0, 250.0, 0.13))
            }
            qi = qi + 1
        }
    } else {
        let ch = roLetter(mode)
        if strLen(ch) > 0 {
            canvas.drawText(text: ch, x: 0.0, y: 160.0, size: 28.0, weight: DashFontWeight.heavy, color: withAlpha(accent, 0.98), align: DashTextAlign.center, glowColor: withAlpha(accent, 0.35))
        }
    }
    canvas.drawText(text: "NITRO \(roundInt(s.nitro.levelPercent))%", x: 0.0, y: 181.0, size: 7.5, weight: DashFontWeight.semibold, color: nitroOn ? rgba(214.0, 246.0, 255.0, 0.95) : rgba(132.0, 146.0, 168.0, 0.88), align: DashTextAlign.center, kern: 2.2)
    // 刃带两端护手三角
    let ga = 150.0 * roRad
    roTri(canvas, dCos(ga) * 206.0 + (-dSin(ga)) * -16.0, dSin(ga) * 206.0 + dCos(ga) * -16.0, dCos(ga) * 213.5 + (-dSin(ga)) * -2.0, dSin(ga) * 213.5 + dCos(ga) * -2.0, dCos(ga) * 198.5 + (-dSin(ga)) * -2.0, dSin(ga) * 198.5 + dCos(ga) * -2.0, withAlpha(accent, 0.95))
    let gb = 390.0 * roRad
    roTri(canvas, dCos(gb) * 206.0 + (-dSin(gb)) * 16.0, dSin(gb) * 206.0 + dCos(gb) * 16.0, dCos(gb) * 213.5 + (-dSin(gb)) * 2.0, dSin(gb) * 213.5 + dCos(gb) * 2.0, dCos(gb) * 198.5 + (-dSin(gb)) * 2.0, dSin(gb) * 198.5 + dCos(gb) * 2.0, withAlpha(accent, 0.95))

    // 内盘 r=142
    roDot(canvas, 0.0, 0.0, 142.0, rgba(10.0, 12.0, 17.0, 1.0))
    canvas.drawRadialGradient(cx: -26.0, cy: -32.0, radius: 140.0, colors: [rgba(36.0, 42.0, 58.0, 0.90), rgba(16.0, 19.0, 28.0, 0.50), rgba(8.0, 9.0, 14.0, 0.0)], locations: [0.03, 0.58, 1.0])
    roRing(canvas, 0.0, 0.0, 142.0, rgba(228.0, 238.0, 250.0, 0.24), 1.5)
    roRing(canvas, 0.0, 0.0, 131.0, rgba(255.0, 255.0, 255.0, 0.05), 1.0)
    // 斜切装饰线 + 倾角细线
    if true {
        let ca = -28.0 * roRad
        roSeg(canvas, -dCos(ca) * 139.0, -dSin(ca) * 139.0, dCos(ca) * 139.0, dSin(ca) * 139.0, rgba(255.0, 255.0, 255.0, 0.045), 1.2)
        let la = lean * roRad
        roSeg(canvas, -dCos(la) * 128.0, -dSin(la) * 128.0, dCos(la) * 128.0, dSin(la) * 128.0, rgba(255.0, 255.0, 255.0, 0.07), 1.1)
        roDot(canvas, -dCos(la) * 122.0, -dSin(la) * 122.0, 1.8, withAlpha(accent, 0.62))
        roDot(canvas, dCos(la) * 122.0, dSin(la) * 122.0, 1.8, withAlpha(accent, 0.62))
    }
    // 文字
    canvas.drawText(text: gearName, x: 0.0, y: -89.0, size: 12.0, weight: DashFontWeight.bold, color: withAlpha(accent, 0.96), align: DashTextAlign.center, kern: 3.0)
    if true {
        let half = toDouble(strLen(gearName)) * (12.0 * 0.62 + 3.0) * 0.5 + 12.0
        roQuad(canvas, -half - 2.0, -95.0, -half + 3.0, -95.0, -half - 1.0, -83.0, -half - 6.0, -83.0, withAlpha(accent, 0.80))
        roQuad(canvas, half + 2.0, -95.0, half - 3.0, -95.0, half + 1.0, -83.0, half + 6.0, -83.0, withAlpha(accent, 0.80))
    }
    let isLock = (mode == -2 || mode == 0) && speed < 0.8
    let glyph = isLock ? roLockGlyph(mode) : "\(roundInt(speed))"
    if isLock {
        canvas.drawGradientText(text: glyph, x: 0.0, y: 4.0, size: 132.0, colors: [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.45), 1.0), withAlpha(accent, 1.0)], glowColor: withAlpha(accent, 0.36), skew: 0.08, align: DashTextAlign.center, kern: 0.0, horizontal: false)
    } else {
        canvas.drawGradientText(text: glyph, x: 0.0, y: 4.0, size: 132.0, colors: [rgba(240.0, 248.0, 255.0, 1.0), withAlpha(mixColor(accent, white, 0.45), 1.0), withAlpha(accent, 1.0)], glowColor: withAlpha(accent, 0.36), skew: 0.14, align: DashTextAlign.center, kern: 0.0, horizontal: false)
    }
    if isLock {
        canvas.drawText(text: roLockSub(mode), x: 0.0, y: 66.0, size: 12.0, weight: DashFontWeight.bold, color: withAlpha(accent, 0.96), align: DashTextAlign.center, kern: 5.0)
    } else {
        canvas.drawText(text: "KM/H", x: 0.0, y: 66.0, size: 12.0, weight: DashFontWeight.bold, color: withAlpha(accent, 0.85), align: DashTextAlign.center, kern: 5.0)
    }
    canvas.drawText(text: "RONIN", x: 0.0, y: 88.0, size: 8.0, weight: DashFontWeight.bold, color: rgba(170.0, 186.0, 210.0, 0.34), align: DashTextAlign.center, kern: 5.0)

    canvas.restore()
}

// MARK: - ZEEHO SPORT 过场：单刃斜斩（1.05s）

private func roCinema(canvas: DashCanvas, work: DashRect, sx: Double, sy: Double, u: Double, elapsed: Double) {
    let acc = rgba(255.0, 32.0, 62.0)
    let cx = work.minX + 512.0 * sx
    let cy = work.minY + 240.0 * sy
    let ang = -24.0 * roRad
    let dx = dCos(ang)
    let dy = dSin(ang)
    let nx = -dy
    let ny = dx
    var veil = 0.0
    var wmA = 0.0
    var sc = 1.0
    var slash = 0.0
    var slide = 0.0
    var second = 0.0

    if elapsed < 0.24 {
        let p = elapsed / 0.24
        let e = smoothstep(p)
        veil = 0.96 * e
        slash = e
    } else if elapsed < 0.68 {
        let p = (elapsed - 0.24) / 0.44
        veil = 0.96
        slash = 1.0
        wmA = dMin(1.0, p * 3.2)
        let q = 1.0 - (1.0 - p) * (1.0 - p) * (1.0 - p)
        sc = 1.42 - 0.42 * q
        second = dMin(1.0, p * 1.6)
    } else {
        let p = (elapsed - 0.68) / 0.37
        let e = smoothstep(p)
        veil = 0.96 * (1.0 - e)
        slash = 1.0
        wmA = 1.0 - e
        sc = 1.0 - 0.08 * e
        slide = e * 46.0
        second = 1.0 - e
    }
    if veil > 0.004 {
        canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: rgba(4.0, 5.0, 8.0, veil))
    }

    // 斜斩光线
    if slash > 0.01 {
        let len = 1500.0 * slash * sx
        let hx = cx - dx * len * 0.5
        let hy = cy - dy * len * 0.5
        let tx = cx + dx * len * 0.5
        let ty = cy + dy * len * 0.5
        canvas.drawLine(x1: hx, y1: hy, x2: tx, y2: ty, color: withAlpha(acc, 0.30 * slash), width: 18.0 * u, cap: DashLineCap.round)
        canvas.drawLine(x1: hx, y1: hy, x2: tx, y2: ty, color: withAlpha(acc, 0.85 * slash), width: 8.2 * u, cap: DashLineCap.round)
        canvas.drawLine(x1: hx, y1: hy, x2: tx, y2: ty, color: rgba(255.0, 255.0, 255.0, 0.95 * slash), width: 3.4 * u, cap: DashLineCap.round)
        // 平行细斩线
        let l2 = len * 0.72
        var oi = 0
        while oi < 2 {
            let oo = (oi == 0 ? 11.0 : 12.0) * u
            let sgn = oi == 0 ? -1.0 : 1.0
            let ox = nx * oo * sgn
            let oy = ny * oo * sgn
            canvas.drawLine(x1: cx - dx * l2 * 0.5 + ox, y1: cy - dy * l2 * 0.5 + oy, x2: cx + dx * l2 * 0.5 + ox, y2: cy + dy * l2 * 0.5 + oy, color: withAlpha(acc, 0.55 * slash), width: 1.4 * u, cap: DashLineCap.round)
            oi = oi + 1
        }
    }
    if second > 0.01 {
        let a2 = 22.0 * roRad
        let ex = dCos(a2)
        let ey = dSin(a2)
        let l2 = 900.0 * second * sx
        canvas.drawLine(x1: cx - ex * l2 * 0.5, y1: cy - ey * l2 * 0.5, x2: cx + ex * l2 * 0.5, y2: cy + ey * l2 * 0.5, color: withAlpha(acc, 0.50 * second), width: 1.6 * u, cap: DashLineCap.round)
    }

    // 字标（斜体重字 + 色散重影）
    if wmA > 0.01 {
        canvas.save()
        canvas.translate(dx: cx - slide * sx, dy: cy)
        canvas.scale(sx: sc, sy: sc)
        canvas.translate(dx: -cx, dy: -cy)
        canvas.drawGradientText(text: "ZEEHO", x: cx + 9.0 * sx, y: cy - 14.0 * sy, size: 66.0 * u, colors: [withAlpha(acc, 0.38 * wmA)], glowColor: rgba(0.0, 0.0, 0.0, 0.0), skew: 0.16, align: DashTextAlign.center, kern: 2.0 * u, horizontal: false)
        canvas.drawGradientText(text: "ZEEHO", x: cx - 9.0 * sx, y: cy - 14.0 * sy, size: 66.0 * u, colors: [rgba(110.0, 228.0, 255.0, 0.22 * wmA)], glowColor: rgba(0.0, 0.0, 0.0, 0.0), skew: 0.16, align: DashTextAlign.center, kern: 2.0 * u, horizontal: false)
        canvas.drawGradientText(text: "ZEEHO", x: cx, y: cy - 16.0 * sy, size: 66.0 * u, colors: [rgba(250.0, 252.0, 255.0, wmA), rgba(226.0, 234.0, 246.0, wmA), rgba(150.0, 162.0, 182.0, wmA)], glowColor: withAlpha(acc, 0.45 * wmA), skew: 0.16, align: DashTextAlign.center, kern: 2.0 * u, horizontal: false)
        canvas.drawText(text: "S P O R T", x: cx + 16.0 * sx, y: cy + 38.0 * sy, size: 20.0 * u, weight: DashFontWeight.bold, color: withAlpha(acc, wmA), align: DashTextAlign.center, skew: 0.10, kern: 10.0 * u)
        roSegR(canvas, cx - 250.0 * sx, cy + 54.0 * sy, cx - 120.0 * sx, cy + 54.0 * sy, withAlpha(acc, 0.70 * wmA), 1.8 * u)
        roSegR(canvas, cx + 120.0 * sx, cy + 54.0 * sy, cx + 250.0 * sx, cy + 54.0 * sy, withAlpha(acc, 0.70 * wmA), 1.8 * u)
        canvas.restore()
    }
}

// MARK: - 专属氮气：斜向斩线（自动避开表盘圆，无灯柱）

public func drawRoninNitro(canvas: DashCanvas, ctx: NitroEffectContext) {
    let mix = dClamp(ctx.fx.activeMix, 0.0, 1.0)
    if mix <= 0.01 { return }
    let sp = ctx.screen
    let mode = roModeFromGear(ctx.s.vehicleGear)
    let accent = roAccent(mode)
    let base = mixColor(rgba(110.0, 232.0, 255.0), accent, 0.10)
    let hi = mixColor(rgba(255.0, 255.0, 255.0), base, 0.10)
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
    let ang = -22.0 * roRad
    let dx = dCos(ang)
    let dy = dSin(ang)
    let ex = -dx
    let ey = -dy
    let nx = -dy
    let ny = dx
    let x0 = sp.leftInset
    let y0 = sp.topInset
    let x1 = sp.leftInset + wW
    let y1 = sp.topInset + wH
    let holeR = dialR * 1.04

    canvas.save()
    canvas.clipOutKeepouts()

    // 9 道斜向斩线：按 14 段切分，穿过表盘圆的段直接跳过
    var i = 0
    while i < 9 {
        let seed = dRem(toDouble(i) * 0.6180339, 1.0)
        let ph = dRem(t * 0.8 + seed * 1.9 + toDouble(i) * 0.11, 1.0)
        let env = dSin(ph * roPi)
        if env > 0.03 {
            let headX = x0 + wW + 420.0 * sx - ph * 2000.0 * sx
            let headY = y0 + (20.0 + seed * 440.0) * sy
            let len = (280.0 + seed * 300.0) * (0.6 + 0.4 * env) * sx
            let aa = env * mix
            var k = 0
            while k < 14 {
                let t0 = len * toDouble(k) / 14.0
                let t1 = len * toDouble(k + 1) / 14.0
                let tm = (t0 + t1) * 0.5
                let mx = headX + ex * tm
                let my = headY + ey * tm
                let cdx = mx - dialCx
                let cdy = my - dialCy
                if cdx * cdx + cdy * cdy > holeR * holeR {
                    let px0 = headX + ex * t0
                    let py0 = headY + ey * t0
                    let px1 = headX + ex * t1
                    let py1 = headY + ey * t1
                    roSegR(canvas, px0, py0, px1, py1, withAlpha(base, 0.20 * aa), 10.0 * u)
                    roSegR(canvas, px0, py0, px1, py1, withAlpha(base, 0.85 * aa), 2.6 * u)
                    if tm < len * 0.55 {
                        roSegR(canvas, px0, py0, px1, py1, rgba(255.0, 255.0, 255.0, 0.90 * aa), 1.2 * u)
                    }
                    if tm < len * 0.8 {
                        roSegR(canvas, px0 + nx * 8.0 * u, py0 + ny * 8.0 * u, px1 + nx * 8.0 * u, py1 + ny * 8.0 * u, withAlpha(hi, 0.45 * aa), 1.0 * u)
                        roSegR(canvas, px0 - nx * 8.0 * u, py0 - ny * 8.0 * u, px1 - nx * 8.0 * u, py1 - ny * 8.0 * u, withAlpha(hi, 0.45 * aa), 1.0 * u)
                        roSegR(canvas, px0 + nx * 15.0 * u, py0 + ny * 15.0 * u, px1 + nx * 15.0 * u, py1 + ny * 15.0 * u, withAlpha(hi, 0.30 * aa), 1.0 * u)
                    }
                }
                k = k + 1
            }
        }
        i = i + 1
    }

    // 表圈双层反向刃弧
    let rO = dialR * (212.0 / 215.0)
    let rI = dialR * (200.0 / 215.0)
    let a1d = dRem(t * 150.0, 360.0)
    let a2d = 0.0 - dRem(t * 110.0, 360.0)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: rO, startDeg: a1d, endDeg: a1d + 50.0, color: withAlpha(base, 0.20 * mix), lineWidth: 12.0 * u, cap: DashLineCap.round)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: rO, startDeg: a1d, endDeg: a1d + 50.0, color: withAlpha(hi, 0.86 * mix), lineWidth: 2.4 * u, cap: DashLineCap.round)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: rI, startDeg: a2d, endDeg: a2d + 64.0, color: withAlpha(base, 0.18 * mix), lineWidth: 10.0 * u, cap: DashLineCap.round)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: rI, startDeg: a2d, endDeg: a2d + 64.0, color: withAlpha(hi, 0.62 * mix), lineWidth: 1.8 * u, cap: DashLineCap.round)
    // 刃口充能
    let scaleMaxN = dMax(25.0, ctx.s.maxScaleKmh)
    let speed = dClamp(ctx.s.speedKmh, 0.0, scaleMaxN)
    canvas.drawArc(cx: dialCx, cy: dialCy, radius: rO, startDeg: 150.0, endDeg: 150.0 + speed / scaleMaxN * 240.0, color: withAlpha(hi, 0.50 * mix * (0.5 + 0.5 * pulse)), lineWidth: 2.0 * u, cap: DashLineCap.round)

    // 四角斜切角标
    let cc = withAlpha(base, 0.85 * mix * pulse)
    let m = 16.0
    let arm = 28.0
    let sl = 12.0
    canvas.drawLine(x1: x0 + m * sx, y1: y0 + (m + arm) * sy, x2: x0 + m * sx, y2: y0 + (m + sl) * sy, color: cc, width: 2.2 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + m * sx, y1: y0 + (m + sl) * sy, x2: x0 + (m + arm) * sx, y2: y0 + m * sy, color: cc, width: 2.2 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - m * sx, y1: y0 + (m + arm) * sy, x2: x1 - m * sx, y2: y0 + (m + sl) * sy, color: cc, width: 2.2 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - m * sx, y1: y0 + (m + sl) * sy, x2: x1 - (m + arm) * sx, y2: y0 + m * sy, color: cc, width: 2.2 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + m * sx, y1: y1 - (m + arm) * sy, x2: x0 + m * sx, y2: y1 - (m + sl) * sy, color: cc, width: 2.2 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x0 + m * sx, y1: y1 - (m + sl) * sy, x2: x0 + (m + arm) * sx, y2: y1 - m * sy, color: cc, width: 2.2 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - m * sx, y1: y1 - (m + arm) * sy, x2: x1 - m * sx, y2: y1 - (m + sl) * sy, color: cc, width: 2.2 * u, cap: DashLineCap.butt)
    canvas.drawLine(x1: x1 - m * sx, y1: y1 - (m + sl) * sy, x2: x1 - (m + arm) * sx, y2: y1 - m * sy, color: cc, width: 2.2 * u, cap: DashLineCap.butt)

    // 上下细线
    canvas.fillLinearGradient(rect: DashRect(x: x0, y: y0 + 6.0 * sy, width: wW, height: 1.4 * sy), x1: x0, y1: y0, x2: x1, y2: y0, colors: [withAlpha(base, 0.0), withAlpha(base, 0.80 * mix * pulse), withAlpha(base, 0.0)], locations: [0.0, 0.5, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: x0, y: y1 - 7.4 * sy, width: wW, height: 1.4 * sy), x1: x0, y1: y0, x2: x1, y2: y0, colors: [withAlpha(base, 0.0), withAlpha(base, 0.80 * mix * pulse), withAlpha(base, 0.0)], locations: [0.0, 0.5, 1.0])

    canvas.restore()
}

// MARK: - 主入口

public func drawRoninTheme(
    canvas: DashCanvas,
    powerFX: PowerFXState,
    reactiveFX: ReactiveThemeState,
    s: TelemetrySnapshot
) {
    let ctx = beginReactiveThemeFrame(themeKey: "ronin", canvas: canvas, state: reactiveFX, powerFX: powerFX, s: s)
    let stage = resolveResponsiveStage(ctx: ctx, policy: UpperLayoutPolicy.expandHeroWhenNoNav)
    let work = stage.workRect
    let mode = roMode(ctx)
    let isSport = mode == 4
    let accent = roAccent(mode)
    let gearName = roName(mode)
    let gearRaw = roRaw(mode)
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

    canvas.fillRect(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: work.height), color: roPalette.bgPrimary)
    canvas.drawRadialGlow(cx: dialCx, cy: dialCy, radius: 460.0 * u, innerColor: withAlpha(accent, 0.05), outerColor: withAlpha(accent, 0.0))
    canvas.fillLinearGradient(rect: DashRect(x: work.minX, y: work.minY, width: work.width, height: 54.0 * sy), x1: work.minX, y1: work.minY, x2: work.minX, y2: work.minY + 54.0 * sy, colors: [rgba(0.0, 0.0, 0.0, 0.26), rgba(0.0, 0.0, 0.0, 0.0)], locations: [0.0, 1.0])
    canvas.fillLinearGradient(rect: DashRect(x: work.minX, y: work.maxY - 54.0 * sy, width: work.width, height: 54.0 * sy), x1: work.minX, y1: work.maxY - 54.0 * sy, x2: work.minX, y2: work.maxY, colors: [rgba(0.0, 0.0, 0.0, 0.0), rgba(0.0, 0.0, 0.0, 0.30)], locations: [0.0, 1.0])

    canvas.save()
    canvas.setFontDesign(design: DashFontDesign.mecha)
    canvas.clipOutKeepouts()

    let leftAlpha = 1.0 - musicMix
    if leftAlpha > 0.02 {
        roLeft(canvas, work, sx, sy, u, ctx, s, accent, gearName, gearRaw, leftAlpha, -10.0 * sy * musicMix)
        roRight(canvas, work, sx, sy, u, ctx, s, accent, hasPower, kw, isRegen, tireMix, leftAlpha, -10.0 * sy * musicMix)
    }
    if musicMix > 0.02 {
        roMedia(canvas, work, sx, sy, u, ctx, s, accent, musicMix, t)
        roStrip(canvas, work, sx, sy, u, ctx, s, accent, gearName, hasPower, kw, isRegen, musicMix, t)
    }

    roDial(canvas, ctx, s, accent, dialCx, dialCy, dialR, mode, gearName, gearRaw, hasPower, kw, isRegen, musicMix, t)

    if isSport && ctx.effectiveGear.hasData && ctx.fx.gearShiftElapsedSec >= 0.0 && ctx.fx.gearShiftElapsedSec < 1.05 {
        roCinema(canvas, work, sx, sy, u, ctx.fx.gearShiftElapsedSec)
    }
    canvas.restore()
}
