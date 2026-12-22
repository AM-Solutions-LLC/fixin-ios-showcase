// Excerpt from fixin for iOS's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

//  The app's sound palette, synthesized rather than shipped as audio files.
//
//  Every cue is described declaratively as a set of `Partial`s (a pitch, a
//  waveform and an amplitude envelope) and rendered to PCM on demand by
//  `ToneRenderer`. Synthesizing means there are no binary blobs in the repo
//  to license or version, the whole palette is reviewable as a diff, and the
//  boot chime can be tuned note-by-note to match the splash animation.
//
//  Levels are deliberately conservative. UI ticks sit around -16 dBFS so they
//  read as texture underneath the haptics rather than as alerts; only the
//  launch cues are allowed to be prominent.
//

import AVFoundation
import Foundation

// MARK: - Synthesis primitives

enum Waveform {
    case sine
    /// Slightly reedier than a sine — used where a cue needs a little edge
    /// without becoming buzzy.
    case triangle
    /// White noise, normally paired with a lowpass/highpass to shape it into
    /// a click or a shutter snap.
    case noise
}

/// Attack / hold / release envelope. There is no sustain stage because every
/// cue here is one-shot: nothing is held down by the user.
struct Envelope {
    var attack: Double
    var hold: Double
    var release: Double
    /// Exponent applied to the release ramp. Values above 1 decay quickly at
    /// first and then trail off, which is how struck/plucked sounds behave.
    var releaseCurve: Double = 2.4

    var total: Double { attack + hold + release }

    func amplitude(at time: Double) -> Double {
        guard time >= 0 else { return 0 }

        if time < attack {
            guard attack > 0 else { return 1 }
            // Smoothstep rather than a linear ramp: a linear attack on a short
            // cue produces an audible corner that reads as a click.
            let x = time / attack
            return x * x * (3 - 2 * x)
        }

        let sinceAttack = time - attack
        if sinceAttack < hold { return 1 }

        guard release > 0 else { return 0 }
        let sinceHold = sinceAttack - hold
        guard sinceHold < release else { return 0 }
        return pow(1 - (sinceHold / release), releaseCurve)
    }
}

/// One synthesized voice inside a cue.
struct Partial {
    var waveform: Waveform = .sine
    var frequency: Double
    /// When set, the partial glides linearly from `frequency` to this value
    /// across its lifetime — used for lifts, whooshes and blips.
    var endFrequency: Double?
    var amplitude: Double
    /// Offset from the start of the cue, which is what staggers an arpeggio.
    var start: Double = 0
    var envelope: Envelope
    /// One-pole filters, primarily for shaping `.noise` into a click.
    var lowpass: Double?
    var highpass: Double?
}

/// A complete cue.
struct SoundSpec {
    var partials: [Partial]
    /// Applied before the soft clipper, so pushing this above 1 thickens a cue
    /// rather than simply making it louder.
    var gain: Double = 1.0

    /// Total length, derived from the longest partial.
    var duration: Double {
        partials.map { $0.start + $0.envelope.total }.max() ?? 0
    }
}
