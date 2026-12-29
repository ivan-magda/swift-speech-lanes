import Testing

@testable import SpeechLanes

@Suite struct EarlyAcceptTests {
    @Test(arguments: [
        (nil, 0.6, false),
        (0.59, 0.6, false),
        (0.6, 0.6, true),
        (0.9, 0.6, true),
        (0.6, 0.75, false)
    ])
    func acceptsEarlyAtOrAboveTheThreshold(_ confidence: Double?, threshold: Double, expected: Bool) {
        // given
        let lane = scored("voice note", confidence: confidence)

        // when
        let accepted = SpeechLaneTranscriber.clearsEarlyAccept(lane, threshold: threshold)

        // then
        #expect(accepted == expected)
    }
}
