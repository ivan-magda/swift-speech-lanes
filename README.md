<h1 align="center">SpeechLanes</h1>

<p align="center">
  <strong>On-device speech recognition for Swift apps.</strong><br>
  Pass an audio file and a list of languages. SpeechLanes tries them in order and returns one transcript.
</p>

<p align="center">
  <a href="https://github.com/ivan-magda/swift-speech-lanes/actions/workflows/swift.yml"><img src="https://github.com/ivan-magda/swift-speech-lanes/actions/workflows/swift.yml/badge.svg" alt="CI"></a>
  <a href="https://swiftpackageindex.com/ivan-magda/swift-speech-lanes"><img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fivan-magda%2Fswift-speech-lanes%2Fbadge%3Ftype%3Dswift-versions" alt="Swift versions"></a>
  <a href="https://swiftpackageindex.com/ivan-magda/swift-speech-lanes"><img src="https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fivan-magda%2Fswift-speech-lanes%2Fbadge%3Ftype%3Dplatforms" alt="Platforms"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-yellow.svg" alt="License: MIT"></a>
</p>

<p align="center">
  <picture>
    <source media="(prefers-reduced-motion: reduce) and (prefers-color-scheme: dark)" srcset=".github/demos/hero-dark.png">
    <source media="(prefers-reduced-motion: reduce)" srcset=".github/demos/hero-light.png">
    <source media="(prefers-color-scheme: dark)" type="image/avif" srcset=".github/demos/hero-dark.avif">
    <source type="image/avif" srcset=".github/demos/hero-light.avif">
    <img src=".github/demos/hero-light.png" width="720" alt="Two voice messages in a chat. SpeechLanes transcribes the first in English and the reply in Russian.">
  </picture>
</p>

## Installation

**Requirements** · Swift 6.2+, Xcode 26+, iOS 26+ / macOS 26+ / visionOS 26+

SpeechLanes has no third-party runtime dependencies.

In Xcode, choose **File → Add Package Dependencies…**, enter `https://github.com/ivan-magda/swift-speech-lanes.git` and add **SpeechLanes** to your target.

For Swift Package Manager, add this entry to `dependencies` in `Package.swift`.

```swift
.package(url: "https://github.com/ivan-magda/swift-speech-lanes.git", from: "1.0.0")
```

Then add the product to your target’s dependencies.

```swift
.product(name: "SpeechLanes", package: "swift-speech-lanes")
```

## Usage

If you receive voice notes in Russian and English, you can use the same transcriber for both. Put the more common language first.

```swift
import SpeechLanes

let transcriber = SpeechLaneTranscriber(
    configuration: Configuration(localeIdentifiers: ["ru-RU", "en-US"])
)

let result = try await transcriber.transcribe(audioFileAt: audioURL)
print(result.text)
print(result.locale.identifier, result.engine)
```

Pass a local file URL that `AVAudioFile` can open, such as an M4A, WAV or Ogg/Opus voice note. SpeechLanes downloads missing speech models on first use. Once the models are installed, you can transcribe offline.

You can also pass `[Locale]` to `Configuration(locales:)`. To reject long recordings before transcription, set `maximumAudioDuration` to a value such as `.seconds(600)`. The limit applies to decoded audio.

## How SpeechLanes chooses a transcript

A *lane* is one attempt to transcribe a file in a particular locale. SpeechLanes uses Apple’s `SpeechTranscriber` where available and falls back to `DictationTranscriber` for other supported locales. The result tells you which engine ran (`.speech` or `.dictation`).

With the default settings, SpeechLanes tries each lane in order and averages the confidence scores Apple reports for individual words.

- At **0.6** or higher (`acceptConfidence`), it returns that transcript and skips the remaining lanes.
- Otherwise, it returns the highest-scoring transcript that reaches **0.3** (`floorConfidence`).
- If no transcript has a score, it returns the first transcript with `confidence == nil`.

The score measures transcription confidence. A high score can still come from the wrong language.

### What if the speaker switches languages?

One lane transcribes the whole recording. In the [mixed voice note](Tests/SpeechLanesTests/Fixtures/voice-note-mixed.oga), the speaker starts in Russian and finishes in English. How much English comes through depends on the winning engine. SpeechLanes doesn’t combine parts of different transcripts.

### Errors and cancellation

`transcribe(audioFileAt:)` throws `TranscriptionError`. A failed lane doesn’t stop the next one. If no transcript qualifies, you get the first lane error or `.lowConfidence` if all lanes ran successfully.

If the file can’t be decoded or exceeds the duration limit, you get `.undecodableAudio` or `.audioTooLong`. To enforce a deadline, cancel the task from your app. The transcriber throws `.cancelled`.

<details>
<summary>Set a timeout</summary>

```swift
import Foundation
import SpeechLanes

extension SpeechLaneTranscriber {
    func transcribe(
        audioFileAt url: URL,
        timeout: Duration
    ) async throws -> TranscriptionResult {
        try await withThrowingTaskGroup(of: TranscriptionResult.self) { group in
            group.addTask { try await self.transcribe(audioFileAt: url) }
            group.addTask {
                try await Task.sleep(for: timeout)
                throw TranscriptionError.cancelled
            }
            defer { group.cancelAll() }
            guard let winner = try await group.next() else {
                throw TranscriptionError.cancelled
            }
            return winner
        }
    }
}
```

</details>

### Testing without audio

If your app takes a `SpeechTranscribing` instance, you can supply a stub in unit tests.

```swift
import Foundation
import SpeechLanes

struct StubTranscriber: SpeechTranscribing {
    let result: TranscriptionResult

    func transcribe(audioFileAt url: URL) async throws(TranscriptionError) -> TranscriptionResult {
        result
    }
}
```

## Documentation

Browse the [API reference](https://ivan-magda.github.io/swift-speech-lanes/documentation/speechlanes/) or see how the [live tests](Tests/SpeechLanesTests/LiveTranscriptionTests.swift) transcribe English, Russian and mixed recordings.

## Documentation

Browse the [API reference](https://ivan-magda.github.io/swift-speech-lanes/documentation/speechlanes/) or see how the [live tests](Tests/SpeechLanesTests/LiveTranscriptionTests.swift) transcribe English, Russian and mixed recordings.

## Contributing

Run `swift build`, `swift test` and `swiftlint --strict` before opening a pull request. The default tests run without speech models or network access.

To transcribe the [sample recordings](Tests/SpeechLanesTests/Fixtures) on a supported device, run the live tests. They may download models.

```sh
SPEECHLANES_LIVE_TESTS=1 swift test
```

## License

[MIT](LICENSE)
