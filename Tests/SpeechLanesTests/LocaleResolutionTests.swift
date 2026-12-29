import Foundation
import Testing

@testable import SpeechLanes

@Suite struct LocaleResolutionTests {
    @Test func exactTagMatchIgnoresCaseAndSeparatorWithoutConsultingEquivalence() async {
        // given
        let supported = [Locale(identifier: "en-GB"), Locale(identifier: "en-US")]

        // when
        let resolved = await LaneResolver.resolve(Locale(identifier: "en_us"), in: supported) { _ in
            Issue.record("An exact BCP-47 match must not consult equivalence")
            return nil
        }

        // then
        #expect(resolved == Locale(identifier: "en-US"))
    }

    @Test func missingOrUnsupportedEquivalentsProduceNoLanes() async {
        // given — xx has no equivalent, ar widens to a model the engine doesn't support
        let unknown = Locale(identifier: "xx")
        let arabic = Locale(identifier: "ar")

        // when
        let lanes = await LaneResolver.lanes(
            for: [unknown, arabic],
            speechLocales: [Locale(identifier: "en-US")],
            dictationLocales: [Locale(identifier: "ru-RU")],
            speechEquivalent: { _ in nil },
            dictationEquivalent: { $0 == arabic ? Locale(identifier: "ar-SA") : nil }
        )

        // then
        #expect(lanes.isEmpty)
    }
}
