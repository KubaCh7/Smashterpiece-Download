// Prints the text visible in screenshots, to see from the job log whether the game drew its HUD.
import AppKit
import Vision
for path in CommandLine.arguments.dropFirst() {
	guard let image = NSImage(contentsOfFile: path), let cg = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else { print(path, "unreadable"); continue }
	let request = VNRecognizeTextRequest()
	request.usesCPUOnly = true
	do { try VNImageRequestHandler(cgImage: cg).perform([request]) } catch { print(path, "ocr failed:", error); continue }
	let words = (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
	print(path, cg.width, cg.height, words.joined(separator: " | "))
}
