# CLAUDE.md

Profile: tool

## Outputs

A native macOS app that plays a media file and sends each audio track to one or two output devices, with a
per-output delay to line them up. A side project, public and open source.

## Layout

- Repo root: `Outputs.xcodeproj` and `Outputs/`, the native macOS app in Swift and SwiftUI. This is the target.
- `legacy/electron/`: the original Electron app. It is the executable reference for behavior until the Swift app reaches parity. Do not extend it.
- `docs/design.md`: platform-neutral behavior spec. Update it in the same change when behavior changes.

## Commands

Run `scripts/check.sh` before reporting work done, and show its output. CI runs the same script.

```
scripts/check.sh
xcodebuild -project Outputs.xcodeproj -scheme Outputs -destination 'platform=macOS' build
xcodebuild -project Outputs.xcodeproj -scheme Outputs -destination 'platform=macOS' test
xcodebuild -project Outputs.xcodeproj -scheme Outputs -destination 'platform=macOS' test -only-testing:OutputsTests/TimeFormattingTests/zero
```

Legacy app: `cd legacy/electron && npm install && npm start`.

The Xcode project uses a file-system-synchronized group, so a new `.swift` file under `Outputs/` joins the target without editing the project file.

## Architecture

Planned engine design, mirroring `legacy/electron/renderer/audio-engine.js`:

- One `AVAudioEngine` per output device. Each engine's output audio unit is pinned to a device with CoreAudio's `kAudioOutputUnitProperty_CurrentDevice`.
- Every audio track is decoded fully into a PCM buffer with `AVAssetReader`. The routing map `{ trackIndex: { a, b } }` decides which engines get a player node for that track. Player nodes on one engine feed a shared delay node.
- Playback is rebuilt from scratch on every state change (play, seek, routing, device). Position comes from the engine clock plus the saved offset. Nothing else keeps time.
- Video is a muted `AVPlayer` snapped to the audio clock when drift exceeds 50 ms.

No third-party dependencies. No user accounts, cloud, or telemetry.

## Rules of this repository

- A tool-profile repository (the `lifecycle` skill): `main` is the only long-lived branch. Every
  change is a short branch and a pull request into `main`; no issue, design, plan or risk label is
  required.
- Branches are `<type>/<short-description>` with types `feat`, `fix`, `chore`, `refactor`. Commits and
  pull request titles are `type(scope): imperative summary`; `docs` and `ci` are also commit types.
- Claude opens pull requests as `ultron-claude[bot]`, with `jvil-dev` as reviewer:
  `GH_TOKEN="$(~/.claude/scripts/claude-gh-token.sh jvil-dev/Outputs)" gh ...`
