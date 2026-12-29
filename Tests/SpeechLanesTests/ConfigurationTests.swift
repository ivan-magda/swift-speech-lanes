import Foundation
import Testing

import SpeechLanes

@Suite struct ConfigurationTests {
    @Test func defaultsMatchTheMeasuredThresholdsWithNoDurationCap() {
        // given / when
        let config = Configuration(locales: [Locale(identifier: "en-US")])

        // then — measured mismatches score at most 0.21, matches at least 0.84
        #expect(config.acceptConfidence == 0.6)
        #expect(config.floorConfidence == 0.3)
        #expect(config.maximumAudioDuration == nil)
        #expect(Configuration(localeIdentifiers: ["en-US"]) == config)
    }

    @Test func localeIdentifiersPreservePriorityAndCustomLimits() {
        // given / when
        let config = Configuration(
            localeIdentifiers: ["ru-RU", "en-US"],
            acceptConfidence: 0.75,
            floorConfidence: 0.4,
            maximumAudioDuration: .seconds(600)
        )

        // then
        #expect(config.locales == [Locale(identifier: "ru-RU"), Locale(identifier: "en-US")])
        #expect(config.acceptConfidence == 0.75)
        #expect(config.floorConfidence == 0.4)
        #expect(config.maximumAudioDuration == .seconds(600))
    }
}
