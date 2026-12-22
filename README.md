<p align="center">
  <img src=".github/assets/banner.svg" width="100%" alt="fixin for iPhone and iPad. Point the camera at the problem. The diagnosis runs on the phone. Swift, SwiftUI, Core ML, App Clip. On the App Store.">
</p>

<p align="center">
  <a href="https://apps.apple.com/us/app/fixin/id6755448308"><img alt="On the App Store for iPhone and iPad" src="https://img.shields.io/badge/App%20Store-iPhone%20%C2%B7%20iPad-3E48DA?style=flat-square&logo=apple&logoColor=white"></a>
  <img alt="Swift and SwiftUI" src="https://img.shields.io/badge/Swift-SwiftUI-3E48DA?style=flat-square&logo=swift&logoColor=white">
  <img alt="Core ML on the device" src="https://img.shields.io/badge/ML-Core%20ML%20on%20device-3E48DA?style=flat-square">
  <img alt="iOS and iPadOS 26 or later" src="https://img.shields.io/badge/iOS%20%26%20iPadOS-26%2B-3E48DA?style=flat-square">
  <img alt="No third-party dependencies" src="https://img.shields.io/badge/dependencies-Apple%20frameworks%20only-24292F?style=flat-square">
</p>

<img src=".github/assets/app-icon.png" width="112" align="right" alt="The fixin app icon: the letters fxn between blue square brackets, on black.">

fixin for iPhone and iPad looks at a photo of something broken, on a car, in a home or on a boat, and says what it probably is, how sure it is, and whether it's safe to keep using. **The diagnosis runs on the phone.** From there the app walks through the repair: a guide at your skill level, a step-by-step worksheet and a project plan, with diagnoses, projects and worksheets synced through iCloud. It's on the [App Store](https://apps.apple.com/us/app/fixin/id6755448308), with an App Clip that diagnoses a single photo before anyone installs the app.

> [!NOTE]
> This is a presentation repo. fixin for iOS is a native Swift app and its source code is private. This page describes what it does and how it's built.

## What it does

- **Diagnoses from a photo.** Point the camera at the problem. The engine names the domain (car, home or boat) and the category, and on paid plans adds a specific guess at the fault.
- **Or from a description.** Describe the Problem takes typed or dictated sentences, splits them into symptom chips and lists likely causes. Dictation uses Apple's on-device speech recognition. Descriptions work in English.
- **Says how sure it is.** Results read *Strong*, *Possible* or *Low match* instead of a percentage, and list close alternatives when the answer is uncertain.
- **Leads with safety.** High and Critical results open with a warning worded for the domain, and the emergency number follows the phone's Region setting. Car results add roadside help in the US and Canada and a tow search.
- **Walks through the repair.** Guides come at three skill levels (Beginner, Intermediate and Pro/Tech) and export to PDF. The Repair Worksheet turns a repair into a checklist, with "Before you start" and "Stop and call a professional if" sections.
- **Keeps a repair together.** Projects group diagnoses and plan sub-steps and supplies, with Undo. History, projects and worksheets sync through iCloud, and for signed-in accounts projects also sync with fixin for Android and fixin Web. A service log sends a reminder when a car or boat service is due.
- **Reads the car.** With a Bluetooth LE OBD-II reader or an OBDLink MX+, fixin shows trouble codes and live engine data, records it with charts and CSV export, and can back recordings up to the account. It only reads: it never clears codes.
- **Switches engines.** The app carries the Ruby, Sapphire and Emerald engines. You choose among the engines your plan includes in Settings or on the Diagnosis screen, and new engines arrive from a signed catalog without an App Store update.
- **Starts without an account.** The app opens as a guest, and a guest's work moves to the account at sign-in. An account adds backups and the Repair Assistant.

## How it fits together

<p align="center">
  <img src=".github/assets/architecture.svg" width="100%" alt="Architecture diagram. Ways in: the camera (a photo of the problem), Describe the Problem (typed or dictated, in English), the Lock Screen and Siri (Live Activity, Siri, Visual Intelligence), and an OBD-II reader (Bluetooth LE or OBDLink MX+, read-only). On the phone: the camera feeds the diagnosis engine (Core ML on the device, offline after first use), which leads to the result (match strength, severity, safety warning). Describe the Problem leads to the same result. The result leads to guides and worksheets (three skill levels, checklists, PDF export), which the Lock Screen and Siri also reach. Guides lead to history and projects (SwiftData, with service log and OBD-II recordings), which the OBD-II reader also feeds. Cloud: an engine catalog sends new engines to the diagnosis engine between app releases; a fixin account adds sign-in, backups, the Repair Assistant and server-written guides; iCloud syncs history, projects and worksheets. A diagnosis runs on the phone and needs no account.">
</p>

The app is offline-first: history, projects and worksheets are saved on the phone and sync through iCloud when there's a connection. A diagnosis never needs the fixin account. Each engine needs a connection the first time it's used, and so does dictation.

## Built into iOS

fixin reaches past its own screens into the parts of iOS people already use.

| Where | What fixin does there |
| --- | --- |
| **App Clip** | One photo gives the domain and category, with match strength and severity. No account, and nothing is uploaded. |
| **Live Activity** | The current repair step on the Lock Screen and in the Dynamic Island, with a Done button. |
| **Siri** | "Next step in fixin" reads out the next step of the repair in progress. |
| **Visual Intelligence** | On an iPhone with Visual Intelligence, point the camera at a problem, choose fixin and tap *Diagnose with fixin*. The photo opens in fixin as a normal diagnosis. |
| **Spotlight** (iOS 27) | Saved diagnoses, projects and repair worksheets appear in Spotlight. Tap one to open it in fixin. |
| **iPhone Duo** (iOS 27.1) | On the open device, Home, Describe and new results split into two panes. Closed, or open in landscape, the tabs move to the side. |

## Engineering highlights

- **No third-party dependencies.** Everything is built on Apple's frameworks. The project has no Swift packages, and no source file imports a module from outside the SDK.
- **Tested against the shipping source, without a simulator.** 19 standalone harnesses compile the app's own Swift files with `swiftc` and check them on a Mac: the Spotlight ledger, iCloud merges, OBD-II decoding, voice and worksheet logic, statement splitting and more. Files with pure logic are kept Foundation-only so a harness can build them.
- **An App Clip under Apple's 15 MB limit.** It runs the Sapphire 4.3 engine, about 11.4 MB on its own, in 14.09 MB thinned for one device. The engine is shared with the app's target rather than copied, and unused framework links were removed rather than papered over with permission strings the clip didn't need.
- **Launch never fails on bad data.** History and projects live in SwiftData with CloudKit sync. If the store can't open, it's set aside and the app tries again, and if that fails too the app falls back to an in-memory store instead of crashing.
- **A Live Activity built for real limits.** The card watches the worksheet store rather than one screen, so it shows the step the worksheet shows. Step text is cut by UTF-8 bytes, not characters, to stay under ActivityKit's 4 KB limit whatever language or emoji a step holds.
- **System features that forget.** The Spotlight index keeps a ledger of FNV-1a fingerprints rather than text, so people's descriptions stay out of the file, and each pass re-indexes only what changed. What iOS holds for fixin (the Spotlight index, Siri donations, the Visual Intelligence photo) is tied to the signed-in owner and cleared at sign-out.
- **Motion that respects settings.** Switching tabs from the bottom tab bar dissolves with a Core Animation transition that the render server runs, so it doesn't stall while the next tab is built. Reduce Motion swaps the launch animation for a simple fade, glass panels turn solid under Reduce Transparency and get a stronger outline under Increase Contrast, and each worksheet row is a single control for VoiceOver, Switch Control and Full Keyboard Access.
- **Sound is code, not assets.** Every cue, including the launch chime, is synthesized from declarative partials and envelopes, so no audio files ship and the whole palette reads as a diff. The splash animation is timed to the chime. Sounds are off by default.

## Tech stack

| | |
| --- | --- |
| **Language** | Swift, with main-actor isolation by default and approachable concurrency |
| **UI** | SwiftUI, with UIKit where it's needed; Swift Charts; WidgetKit and ActivityKit for the Live Activity |
| **On the device** | Core ML and Vision for photos; Natural Language and Speech for descriptions and dictation |
| **Data** | SwiftData, CloudKit (iCloud), PDFKit for guide export |
| **System** | App Intents, Core Spotlight, Visual Intelligence, App Clip, local notifications |
| **Car link** | Core Bluetooth for Bluetooth LE readers, External Accessory for the OBDLink MX+ |
| **Languages** | String Catalogs; the interface is in English, German, Spanish (Mexico), Dutch, Chinese (Traditional), French, Japanese, Portuguese (Brazil) and Korean. Diagnosis names and guides stay in English. |
| **Runs on** | iPhone and iPad with iOS or iPadOS 26 or later; Spotlight needs iOS 27 |
| **Build** | Xcode, Xcode Cloud, standalone `swiftc` test harnesses |
| **Account** | The fixin API shared with Android and the web, described in [fixin-web-showcase](https://github.com/AM-Solutions-LLC/fixin-web-showcase) |

## Selected code

A few short excerpts from the private source, trimmed in places. More in [samples/](samples/).

- Re-indexing only what changed in Spotlight, with fingerprints instead of text ([`SpotlightLedger.swift`](samples/SpotlightLedger.swift))
- The Active Repair Live Activity, and cutting step text by UTF-8 bytes to fit ActivityKit's limit ([`ActiveRepairLiveActivity.swift`](samples/ActiveRepairLiveActivity.swift), [`ActiveRepairTextLimits.swift`](samples/ActiveRepairTextLimits.swift))
- Sound cues synthesized from code, with no audio files ([`SoundSynthesis.swift`](samples/SoundSynthesis.swift))
- The launch animation timed to the chime, with a Reduce Motion fallback ([`SplashOutro.swift`](samples/SplashOutro.swift))
- A tab crossfade run by the render server, so it never stalls ([`TabCrossfade.swift`](samples/TabCrossfade.swift))

## More from fixin

| | |
| --- | --- |
| [fixin-showcase](https://github.com/AM-Solutions-LLC/fixin-showcase) | What fixin is and how it all fits together |
| [fixin-android-showcase](https://github.com/AM-Solutions-LLC/fixin-android-showcase) | fixin for Android |
| [fixin-core-showcase](https://github.com/AM-Solutions-LLC/fixin-core-showcase) | fixin Core for Windows |
| [fixin-web-showcase](https://github.com/AM-Solutions-LLC/fixin-web-showcase) | fixin Web and the API the apps share |
| [fixin-engines-showcase](https://github.com/AM-Solutions-LLC/fixin-engines-showcase) | The on-device diagnosis engines |
| [fixin-admin-showcase](https://github.com/AM-Solutions-LLC/fixin-admin-showcase) | The internal tools behind fixin |
| [fixin-simulators-showcase](https://github.com/AM-Solutions-LLC/fixin-simulators-showcase) | A software car for testing fixin without leaving the desk |

---

<sub>© 2026 AM Solutions, LLC, Seattle, WA. All rights reserved. The app's source code is not public, and the text and images in this repository may not be reused without permission; see <a href="LICENSE">LICENSE</a>. Apple, iPhone, iPad, Siri, App Clip and the other Apple product names here are trademarks of Apple Inc., and OBDLink is a trademark of its owner. They are named only to describe what the app runs on and works with.</sub>
