// Excerpt from fixin for iOS's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

    @MainActor
    private func runOutro() async {
        // With Reduce Motion on there's no hop, stretch or bloom: the finished
        // lockup fades in, holds and fades out, with the one chime. It used to
        // play the full sequence regardless.
        if reduceMotion {
            wordmarkScaleX = 1
            wordmarkScaleY = 1
            SoundManager.shared.play(.bootBloom)
            withAnimation(.easeInOut(duration: 0.3)) {
                iconOpacity = 0
                wordmarkOpacity = 1
                companyOpacity = 1
            }
            try? await Task.sleep(nanoseconds: 700_000_000)
            await fadeOut()
            return
        }

        // Phase 1 — a quick hop up, lifted by a low swell that glides up a
        // fifth over roughly the same 340 ms the spring takes to settle.
        SoundManager.shared.play(.bootLift)
        withAnimation(.spring(response: 0.34, dampingFraction: 0.55)) {
            jumpOffset = -26
            iconScale = 1.06
        }
        try? await Task.sleep(nanoseconds: 230_000_000)
        guard !didStartExit else { return }

        // Phase 2 — settle the hop while the icon dissolves and the wordmark
        // expands out to full width. The signature chime blooms with it; its
        // long tails deliberately ring on underneath phase 3.
        SoundManager.shared.play(.bootBloom)
        withAnimation(.spring(response: 0.60, dampingFraction: 0.80)) {
            jumpOffset = 0
            iconScale = 1.0
            iconOpacity = 0
            wordmarkOpacity = 1
            wordmarkScaleX = 1
            wordmarkScaleY = 1
        }
        try? await Task.sleep(nanoseconds: 580_000_000)
        guard !didStartExit else { return }

        // Phase 3 — the company line fades in beneath the settled wordmark,
        // then the lockup holds for a beat. The hold is longer than the fade
        // so the full lockup is visible before the splash exits. The fade
        // matches the shimmer's 0.55 s attack, so the line is heard arriving
        // at the same rate it is seen arriving.
        SoundManager.shared.play(.bootShimmer)
        withAnimation(.easeInOut(duration: 0.55)) {
            companyOpacity = 1
        }
        try? await Task.sleep(nanoseconds: 750_000_000)

        // Phase 4 — fade the whole splash out, revealing the app behind it.
        await fadeOut()
    }
