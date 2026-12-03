import AVFoundation
import AppKit
import CoreImage
import Foundation

let arguments = CommandLine.arguments

guard arguments.count >= 3 else {
  FileHandle.standardError.write(Data("usage: swift tool/video_frames.swift <video> <outDir> [holdSeconds=0.05] [frameWidth=360]\n".utf8))
  exit(64)
}

let videoURL = URL(fileURLWithPath: arguments[1])
let outDir = URL(fileURLWithPath: arguments[2])
let holdSeconds = arguments.count > 3 ? Double(arguments[3]) ?? 0.05 : 0.05
let frameWidth = arguments.count > 4 ? Int(arguments[4]) ?? 360 : 360
let signatureWidth = 200
let pixelDelta = 16
let changedRatio = 0.0006
let sheetColumns = 6
let sheetCellWidth = 200
let framesPerSheet = 24

struct Frame {
  let image: CGImage
  let seconds: Double
  let pixels: [UInt8]
}

func signature(_ image: CGImage) -> [UInt8] {
  let height = max(1, signatureWidth * image.height / max(1, image.width))
  var pixels = [UInt8](repeating: 0, count: signatureWidth * height)

  pixels.withUnsafeMutableBytes { buffer in
    let context = CGContext(
      data: buffer.baseAddress,
      width: signatureWidth,
      height: height,
      bitsPerComponent: 8,
      bytesPerRow: signatureWidth,
      space: CGColorSpaceCreateDeviceGray(),
      bitmapInfo: CGImageAlphaInfo.none.rawValue
    )
    context?.interpolationQuality = .low
    context?.draw(image, in: CGRect(x: 0, y: 0, width: signatureWidth, height: height))
  }

  return pixels
}

func changeRatio(_ a: [UInt8], _ b: [UInt8]) -> Double {
  if a.count != b.count { return 1 }

  var changed = 0

  for index in 0..<a.count where abs(Int(a[index]) - Int(b[index])) > pixelDelta { changed += 1 }

  return Double(changed) / Double(a.count)
}

func scaled(_ image: CGImage) -> CGImage {
  let height = frameWidth * image.height / max(1, image.width)

  guard let context = CGContext(
    data: nil,
    width: frameWidth,
    height: height,
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
  ) else { return image }

  context.interpolationQuality = .high
  context.draw(image, in: CGRect(x: 0, y: 0, width: frameWidth, height: height))

  return context.makeImage() ?? image
}

func writePNG(_ image: CGImage, to url: URL) {
  let rep = NSBitmapImageRep(cgImage: image)

  if let data = rep.representation(using: .png, properties: [:]) { try? data.write(to: url) }
}

func makeSheet(_ frames: [(image: CGImage, seconds: Double, name: String)], to url: URL) {
  guard let first = frames.first else { return }

  let cellHeight = sheetCellWidth * first.image.height / max(1, first.image.width)
  let labelHeight = 22
  let rows = (frames.count + sheetColumns - 1) / sheetColumns
  let width = sheetColumns * sheetCellWidth
  let height = rows * (cellHeight + labelHeight)

  guard let context = CGContext(
    data: nil,
    width: width,
    height: height,
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: CGColorSpaceCreateDeviceRGB(),
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
  ) else { return }

  context.setFillColor(NSColor.white.cgColor)
  context.fill(CGRect(x: 0, y: 0, width: width, height: height))
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)

  let attributes: [NSAttributedString.Key: Any] = [.font: NSFont.systemFont(ofSize: 13), .foregroundColor: NSColor.black]

  for (index, frame) in frames.enumerated() {
    let column = index % sheetColumns
    let row = index / sheetColumns
    let x = column * sheetCellWidth
    let top = height - row * (cellHeight + labelHeight)

    context.draw(frame.image, in: CGRect(x: x, y: top - labelHeight - cellHeight, width: sheetCellWidth, height: cellHeight))
    NSString(string: String(format: "%@  %.1fs", frame.name, frame.seconds)).draw(at: NSPoint(x: x + 4, y: top - labelHeight + 4), withAttributes: attributes)
  }

  NSGraphicsContext.restoreGraphicsState()

  if let image = context.makeImage() { writePNG(image, to: url) }
}

try? FileManager.default.removeItem(at: outDir)
try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

let asset = AVURLAsset(url: videoURL)

guard let track = asset.tracks(withMediaType: .video).first else {
  FileHandle.standardError.write(Data("no video track: \(videoURL.path)\n".utf8))
  exit(1)
}

let reader = try AVAssetReader(asset: asset)
let output = AVAssetReaderTrackOutput(track: track, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA])
reader.add(output)
reader.startReading()

let ciContext = CIContext()
let transform = track.preferredTransform
var saved: [(image: CGImage, seconds: Double, name: String)] = []
var lastSaved: [UInt8]?
var pending: Frame?
var index = "file\tseconds\n"

func save(_ frame: Frame) {
  if let last = lastSaved, changeRatio(last, frame.pixels) <= changedRatio { return }

  let name = String(format: "%03d", saved.count + 1)
  let image = scaled(frame.image)

  writePNG(image, to: outDir.appendingPathComponent("\(name).png"))
  saved.append((image, frame.seconds, name))
  index += String(format: "%@.png\t%.2f\n", name, frame.seconds)
  lastSaved = frame.pixels
}

while let sample = output.copyNextSampleBuffer() {
  guard let buffer = CMSampleBufferGetImageBuffer(sample) else { continue }

  let seconds = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sample))
  let ciImage = CIImage(cvPixelBuffer: buffer).transformed(by: transform)

  guard let image = ciContext.createCGImage(ciImage, from: ciImage.extent) else { continue }

  if let held = pending, seconds - held.seconds >= holdSeconds { save(held) }

  pending = Frame(image: image, seconds: seconds, pixels: signature(image))
}

if let last = pending { save(last) }

try index.write(to: outDir.appendingPathComponent("index.tsv"), atomically: true, encoding: .utf8)

var sheetIndex = 0

while sheetIndex * framesPerSheet < saved.count {
  let chunk = Array(saved[(sheetIndex * framesPerSheet)..<min(saved.count, (sheetIndex + 1) * framesPerSheet)])

  makeSheet(chunk, to: outDir.appendingPathComponent(String(format: "sheet_%02d.png", sheetIndex + 1)))
  sheetIndex += 1
}

print(String(format: "%@: %d frames, %d sheets -> %@", videoURL.lastPathComponent, saved.count, sheetIndex, outDir.path))
