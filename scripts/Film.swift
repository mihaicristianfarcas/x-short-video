import AppKit
import AVFoundation
import ScreenCaptureKit

/// Records what a filter shows into a movie, at twice its size and 60 frames a second. For stage.swift and record.swift.
final class Film: NSObject, SCStreamOutput, @unchecked Sendable { // `first` has its lock, the rest is only touched on the stream's queue, and after it stopped
    private let writer: AVAssetWriter, input: AVAssetWriterInput
    private var stream: SCStream?
    private let lock = NSLock()
    private var firstTime: Double?
    private(set) var count = 0
    /// When the movie begins, on the clock of CACurrentMediaTime(), so that a click can be found in it.
    var first: Double? { lock.withLock { firstTime } }

    /// `part` is the piece of the display to record, in its points. Without it, all that the filter has.
    static func settings(_ size: CGSize, part: CGRect? = nil, pointer: Bool) -> SCStreamConfiguration {
        let settings = SCStreamConfiguration()
        settings.width = Int(size.width) * 2
        settings.height = Int(size.height) * 2
        if let part { settings.sourceRect = part }
        settings.minimumFrameInterval = CMTime(value: 1, timescale: 60)
        settings.queueDepth = 8
        settings.showsCursor = pointer
        settings.ignoreShadowsDisplay = true
        settings.colorSpaceName = CGColorSpace.sRGB
        settings.pixelFormat = kCVPixelFormatType_32BGRA
        return settings
    }

    init(_ filter: SCContentFilter, _ settings: SCStreamConfiguration, to url: URL) throws {
        writer = try AVAssetWriter(outputURL: url, fileType: .mov)
        input = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.proRes422HQ, AVVideoWidthKey: settings.width, AVVideoHeightKey: settings.height,
            AVVideoColorPropertiesKey: [
                AVVideoColorPrimariesKey: AVVideoColorPrimaries_ITU_R_709_2, AVVideoTransferFunctionKey: AVVideoTransferFunction_ITU_R_709_2,
                AVVideoYCbCrMatrixKey: AVVideoYCbCrMatrix_ITU_R_709_2
            ]
        ])
        input.expectsMediaDataInRealTime = true
        super.init()
        writer.add(input)
        writer.startWriting()
        let stream = SCStream(filter: filter, configuration: settings, delegate: nil)
        try stream.addStreamOutput(self, type: .screen, sampleHandlerQueue: DispatchQueue(label: "film"))
        self.stream = stream
    }

    func start() async throws { try await stream?.startCapture() }

    /// Says how it went.
    func stop() async throws -> String {
        try await stream?.stopCapture()
        input.markAsFinished()
        guard first != nil else { writer.cancelWriting(); return "nothing was recorded" }
        await writer.finishWriting()
        return "\(count) frames, \(writer.status == .completed ? "saved" : "\(writer.error!)")"
    }

    func stream(_ stream: SCStream, didOutputSampleBuffer frame: CMSampleBuffer, of type: SCStreamOutputType) {
        guard let info = (CMSampleBufferGetSampleAttachmentsArray(frame, createIfNecessary: false) as? [[SCStreamFrameInfo: Any]])?.first,
              info[.status] as? Int == SCFrameStatus.complete.rawValue else { return }
        if first == nil {
            writer.startSession(atSourceTime: frame.presentationTimeStamp)
            lock.withLock { firstTime = frame.presentationTimeStamp.seconds }
            print(String(format: "first %.4f", frame.presentationTimeStamp.seconds)); fflush(stdout)
        }
        if input.isReadyForMoreMediaData { input.append(frame); count += 1 } else { print("dropped one") }
    }
}
