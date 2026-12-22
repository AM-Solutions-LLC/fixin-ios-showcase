// Excerpt from fixin for iOS's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

// SpotlightLedger.swift
// What `SpotlightIndexer` last put in the index, so that a save only re-indexes
// what changed and can remove what's gone. Spotlight can't be asked what it
// holds, and semantic indexing is too costly to redo after every checkbox.
//
// Foundation-only so Tools/spotlight-index-verification can test it against the
// shipping source without a simulator.

import Foundation

struct SpotlightLedger: Codable, Equatable {
    enum Kind: String, Codable, CaseIterable {
        case diagnosis, project, worksheet
    }

    struct Changes: Equatable {
        var toIndex: [UUID]
        var toDelete: [UUID]

        var isEmpty: Bool { toIndex.isEmpty && toDelete.isEmpty }
    }

    let owner: String?
    let language: String
    private var fingerprints: [String: [UUID: UInt64]] = [:]

    init(owner: String?, language: String) {
        self.owner = owner
        self.language = language
    }

    /// False when the index holds another person's work, or text formatted for
    /// another language. Either way the index has to start again.
    func describes(owner: String?, language: String) -> Bool {
        self.owner == owner && self.language == language
    }

    /// `current` is every item that should be in the index, with its fingerprint.
    /// Sorted so a pass is repeatable, which also keeps batches stable.
    func changes(_ kind: Kind, current: [UUID: UInt64]) -> Changes {
        let known = fingerprints[kind.rawValue] ?? [:]
        let toIndex = current.filter { known[$0.key] != $0.value }.keys
        let toDelete = known.keys.filter { current[$0] == nil }
        return Changes(
            toIndex: toIndex.sorted { $0.uuidString < $1.uuidString },
            toDelete: toDelete.sorted { $0.uuidString < $1.uuidString }
        )
    }

    mutating func record(_ kind: Kind, current: [UUID: UInt64]) {
        fingerprints[kind.rawValue] = current
    }

    /// FNV-1a over the fields. It has to give the same answer on every launch,
    /// which rules out `Hasher`, and storing a hash keeps people's descriptions
    /// out of this file.
    nonisolated static func fingerprint(_ fields: [String]) -> UInt64 {
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        func mix(_ byte: UInt8) {
            hash ^= UInt64(byte)
            hash &*= 0x0000_0100_0000_01b3
        }
        for field in fields {
            field.utf8.forEach(mix)
            mix(0x1f) // So ["ab", "c"] and ["a", "bc"] differ.
        }
        return hash
    }
}
