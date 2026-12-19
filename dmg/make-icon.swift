#!/usr/bin/swift
//
//  Draws the disk image icon (icon.png) entirely in code.
//  The only outside asset is the DSEG7 font bundled with the app (SIL Open Font License).
//
//  Usage, from the dmg folder: swift make-icon.swift
//

import AppKit
import CoreText

let size = 1024
let fontURL = URL(fileURLWithPath: "../RonClock/Fonts/DSEG7 Classic/DSEG7Classic-BoldItalic.ttf")

guard
    let space = CGColorSpace(name: CGColorSpace.sRGB),
    let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                        space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
    let descriptors = CTFontManagerCreateFontDescriptorsFromURL(fontURL as CFURL) as? [CTFontDescriptor],
    let descriptor = descriptors.first
else { fatalError("Could not set up drawing. Run this from the dmg folder.") }

func color(_ hex: Int, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [
        CGFloat((hex >> 16) & 255) / 255, CGFloat((hex >> 8) & 255) / 255, CGFloat(hex & 255) / 255, alpha])!
}

func rounded(_ rect: CGRect, _ radius: CGFloat) -> CGPath {
    CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

/// Fills a path with a top-to-bottom gradient.
func fill(_ path: CGPath, _ top: CGColor, _ bottom: CGColor) {
    let box = path.boundingBox
    let gradient = CGGradient(colorsSpace: space, colors: [top, bottom] as CFArray, locations: [0, 1])!
    ctx.saveGState()
    ctx.addPath(path)
    ctx.clip()
    ctx.drawLinearGradient(gradient, start: CGPoint(x: 0, y: box.maxY), end: CGPoint(x: 0, y: box.minY), options: [])
    ctx.restoreGState()
}

func stroke(_ path: CGPath, _ color: CGColor, _ width: CGFloat) {
    ctx.addPath(path)
    ctx.setStrokeColor(color)
    ctx.setLineWidth(width)
    ctx.strokePath()
}

let teal = 0x4FD1D9

// Drive body, with a soft shadow underneath
let body = rounded(CGRect(x: 72, y: 172, width: 880, height: 700), 120)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -18), blur: 40, color: color(0x000000, 0.45))
ctx.addPath(body)
ctx.setFillColor(color(0x1C2230))
ctx.fillPath()
ctx.restoreGState()
fill(body, color(0x56627A), color(0x1C2230))
stroke(rounded(CGRect(x: 76, y: 176, width: 872, height: 692), 116), color(0xFFFFFF, 0.18), 6)

// Clock display
let display = CGRect(x: 124, y: 372, width: 776, height: 448)
fill(rounded(display, 72), color(0x05080D), color(0x101823))
stroke(rounded(display, 72), color(0x000000, 0.6), 8)

// Time, over faint unlit segments like the app's own display
func line(_ text: String, _ fontSize: CGFloat, _ color: CGColor) -> CTLine {
    let font = CTFontCreateWithFontDescriptor(descriptor, fontSize, nil)
    return CTLineCreateWithAttributedString(NSAttributedString(string: text, attributes: [
        NSAttributedString.Key(kCTFontAttributeName as String): font,
        NSAttributedString.Key(kCTForegroundColorAttributeName as String): color]))
}
func bounds(_ line: CTLine) -> CGRect { CTLineGetBoundsWithOptions(line, .useGlyphPathBounds) }

let fontSize = 100 * 672 / bounds(line("8:888", 100, color(teal))).width
let unlit = line("8:888", fontSize, color(teal, 0.10))
let box = bounds(unlit)
let origin = CGPoint(x: display.midX - box.midX, y: display.midY - box.midY)
ctx.textPosition = origin
CTLineDraw(unlit, ctx)
ctx.saveGState()
ctx.setShadow(offset: .zero, blur: 28, color: color(teal, 0.7))
ctx.textPosition = origin
CTLineDraw(line("4:20P", fontSize, color(0x8DEBF0)), ctx)
ctx.restoreGState()

// Vents and activity light along the front edge
for i in 0..<7 {
    let slot = rounded(CGRect(x: 168 + CGFloat(i) * 58, y: 240, width: 26, height: 72), 13)
    fill(slot, color(0x080B11), color(0x141A25))
}
ctx.saveGState()
ctx.setShadow(offset: .zero, blur: 30, color: color(teal, 0.9))
ctx.setFillColor(color(0x8DEBF0))
ctx.fillEllipse(in: CGRect(x: 800, y: 250, width: 52, height: 52))
ctx.restoreGState()

let png = NSBitmapImageRep(cgImage: ctx.makeImage()!).representation(using: .png, properties: [:])!
try! png.write(to: URL(fileURLWithPath: "icon.png"))
print("Wrote icon.png")
