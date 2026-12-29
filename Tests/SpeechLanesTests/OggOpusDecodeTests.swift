import AVFAudio
import Foundation
import Testing

@testable import SpeechLanes

/// The library hands audio straight to `AVAudioFile` with no transcoder — and Telegram's Ogg/Opus
/// decode rests on an UNDOCUMENTED CoreAudio component ('Oggf', no public constant), so this fixture
/// decode is the tripwire for an OS update silently removing it. The fixture is synthetic (say ->
/// ffmpeg libopus -> Ogg, 48 kHz mono — the exact codec/container/params of a real voice note).
@Suite struct OggOpusDecodeTests {
    @Test func avAudioFileDecodesTelegramShapedOggOpusToPCM() throws {
        // given
        let fixtureURL = try fixture(named: "voice-note")

        // when
        let audioFile = try AVAudioFile(forReading: fixtureURL)
        let format = audioFile.processingFormat
        let buffer = try #require(
            AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(audioFile.length))
        )
        try audioFile.read(into: buffer)

        // then — real PCM came out (audible samples, mono, Opus's native 48 kHz), not silence
        #expect(buffer.frameLength > 0)
        #expect(format.channelCount == 1)
        #expect(format.sampleRate == 48_000)
        let channel = try #require(buffer.floatChannelData)
        let hasSignal = (0..<Int(buffer.frameLength)).contains { abs(channel[0][$0]) > 0 }
        #expect(hasSignal)
    }
}

@Suite struct DurationGuardTests {
    @Test func enforcesWholeAndFractionalCapsOnDecodedAudio() throws {
        // given — the fixture is ~7.78 s. Both fractional caps must fall in the same whole second.
        let audioFile = try AVAudioFile(forReading: fixture(named: "voice-note"))
        let tooLong = TranscriptionError.audioTooLong(.seconds(7))

        // when / then
        try DurationGuard.enforce(decodedDurationOf: audioFile, cap: nil)
        try DurationGuard.enforce(decodedDurationOf: audioFile, cap: .seconds(600))
        try DurationGuard.enforce(decodedDurationOf: audioFile, cap: .milliseconds(7_900))
        #expect(throws: tooLong) {
            try DurationGuard.enforce(decodedDurationOf: audioFile, cap: .seconds(5))
        }
        #expect(throws: tooLong) {
            try DurationGuard.enforce(decodedDurationOf: audioFile, cap: .milliseconds(7_500))
        }
    }
}
