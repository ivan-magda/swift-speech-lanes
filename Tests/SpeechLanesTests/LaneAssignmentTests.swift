import Foundation
import Testing

@testable import SpeechLanes

private func noEquivalent(_ locale: Locale) async -> Locale? { nil }

@Suite struct LaneAssignmentTests {
    @Test func assignsSupportedLanesInPriorityOrder() async {
        // given — only Dictation supports Russian, both engines support English
        let russian = Locale(identifier: "ru-RU")
        let english = Locale(identifier: "en-US")
        let unsupported = Locale(identifier: "xx")

        // when
        let lanes = await LaneResolver.lanes(
            for: [russian, unsupported, english],
            speechLocales: [english],
            dictationLocales: [english, russian],
            speechEquivalent: noEquivalent,
            dictationEquivalent: noEquivalent
        )

        // then
        #expect(lanes == [.dictation(russian), .speech(english)])
    }

    @Test func speechWorksWithoutAnyDictationModels() async {
        // given
        let english = Locale(identifier: "en-US")

        // when
        let lanes = await LaneResolver.lanes(
            for: [english],
            speechLocales: [english],
            dictationLocales: [],
            speechEquivalent: noEquivalent,
            dictationEquivalent: noEquivalent
        )

        // then
        #expect(lanes == [.speech(english)])
    }

    @Test func partialTagWidensIntoADictationLane() async {
        // given
        let requested = Locale(identifier: "ru")
        let supported = Locale(identifier: "ru-RU")

        // when
        let lanes = await LaneResolver.lanes(
            for: [requested],
            speechLocales: [Locale(identifier: "en-US")],
            dictationLocales: [supported],
            speechEquivalent: noEquivalent
        ) { $0 == requested ? supported : nil }

        // then
        #expect(lanes == [.dictation(supported)])
    }
}
