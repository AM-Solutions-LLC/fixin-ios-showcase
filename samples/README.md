# Selected code

Short excerpts from fixin for iOS's private source, chosen because they are self-contained and say something about how fixin is built. They are trimmed in places and won't build on their own. All rights reserved: see [LICENSE](../LICENSE).

| File | What it shows |
| --- | --- |
| [`SpotlightLedger.swift`](SpotlightLedger.swift) | Re-indexing only what changed in Spotlight, with fingerprints instead of text |
| [`ActiveRepairLiveActivity.swift`](ActiveRepairLiveActivity.swift) · [`ActiveRepairTextLimits.swift`](ActiveRepairTextLimits.swift) | The Active Repair Live Activity, and cutting step text by UTF-8 bytes to fit ActivityKit's limit |
| [`SoundSynthesis.swift`](SoundSynthesis.swift) | Sound cues synthesized from code, with no audio files |
| [`SplashOutro.swift`](SplashOutro.swift) | The launch animation timed to the chime, with a Reduce Motion fallback |
| [`TabCrossfade.swift`](TabCrossfade.swift) | A tab crossfade run by the render server, so it never stalls |
