# Initial voice architecture investigation

Inspected December 2, 2026. Authoritative project root: `E:\Arma\Ironburrow Mods\Fieldlink`. Research only; no voice implementation or third-party code imported into addon source.

## Verified baseline

The moved foundation rebuilds with HEMTT 1.23.1 without warnings as Fieldlink 0.1.0. PBO checksum and inventory still match the foundation record. README and FOUNDATION absolute paths now use the new root. Reference was only read; no reference files were edited. Upstream inspection snapshots are isolated under ignored `work/`, outside build includes.

Supplied TFAR `tfar_core/z/tfar/addons/core/script_version.hpp` defines MAJOR=1, MINOR=-1, PATCHLVL=0, BUILD=341. The supplied `task_force_radio.ts3_plugin` ZIP's package.ini independently declares `1.-1.0.341` and includes TFAR_win32.dll and TFAR_win64.dll. This is the observed Beta build identity, not a stable 1.0 release. The upstream version header matches, but binary/source correspondence is not established by matching version strings.

Pinned source inspections:

- TFAR: https://github.com/michail-nikolaev/task-force-arma-3-radio/tree/c01ceaef0ccb145a5e9829779bb3c81ea0afeed6
- YARD: https://github.com/BrettMayson/yard/tree/5d19b1379244795b2cf0a8165b122cb183e20c37

## Responsibility map

| Current TFAR boundary | Evidence | Fieldlink replacement responsibility |
| --- | --- | --- |
| SQF to extension | `functions/plugin/*`, `fnc_preparePositionCoordinates.sqf`, `fnc_processPlayerPositions.sqf` | Preserve radio/player semantics through a versioned Fieldlink game-state adapter. |
| Arma extension to plugin | `extensions/task_force_radio_pipe/task_force_radio_pipe.cpp`: RVExtension forwards to transfer.transactMessage; active SharedMemoryTransfer, named pipe alternative commented | Native Arma entry point with bounded queues and quick responses; audio/network work off game thread. Merely replacing this DLL is insufficient. |
| Command decoding and state | `ts/src/CommandProcessor.cpp` | Parse or adapt state into Fieldlink types; distinguish acknowledged state submission from actual connection readiness. |
| Identity and peer control | `ts/src/Teamspeak.cpp`: server/client IDs, nickname matching, channels, muting, plugin messages | Server-issued session identity bound to Arma player identity, membership and reconnect handling. Do not rely on display names. |
| Microphone and activation | TeamSpeak capture callback in `ts/src/plugin.cpp`; VAD/input activation calls in Teamspeak.cpp | Native capture, device selection, sample conversion, PTT gating and device-loss handling. |
| Voice networking | Plugin relies on TeamSpeak connection and peer APIs | Voice client/server, authenticated membership, encrypted transport, codec, sequencing, bounded jitter buffering and disconnect cleanup. |
| Playback and effects | `ts3plugin_onEditPostProcessVoiceDataEvent`, `processVoiceData`, `PlaybackHandler::onEditMixedPlaybackVoiceDataEvent` | Decode and mix voice to native output; later implement radio effects, positional direct speech, volume and stereo semantics. |
| Health and lifecycle | `TS_INFO`, `KILLED`, `MISSIONEND`, `RELEASE_ALL_TANGENTS` | Fieldlink status/capability API and explicit stop/reset behavior. Replace TeamSpeak-specific checks rather than returning a fake plugin-present result. |

### Observed game-state commands

- `POS`: player position, view direction, speaking/radio eligibility, vehicle and obstruction information. Supplied SQF sends tab-delimited fields with trailing `~` for asynchronous requests.
- `FREQ`: SW/LR radio arrays, alive status, direct-speech range, nickname, environmental and gain/range values. Radio entries carry frequency/code and radio settings.
- `TANGENT`, `TANGENT_LR`, `TANGENT_DD`: pressed/released state, frequency plus radio code, range, subtype and class. `RELEASE_ALL_TANGENTS` prevents stuck transmission.
- `SPEAKERS`, radio tower commands, `DFRAME`, `SETCFG`: speaker/tower data, frame tracking and settings.
- `IS_SPEAKING`, bulk speaking queries, `RECV_FREQS`, `TS_INFO`: synchronous status/query paths. Preserve required query behavior deliberately when adapting callers.

This is an initial interface inventory, not a complete wire protocol specification. Exact field types, error responses and frame timing still require fixture coverage before a compatibility layer is claimed.

## YARD architecture reference

The inspected Rust workspace separates voice protocol, network, codec, server, client and testkit from ACRE DSP/signal and the Arma extension. `voice/client/src/audio/device.rs` owns native CPAL input/output streams on a dedicated thread. `acre/ext/src/lib.rs` exposes grouped arma-rs commands and asynchronous ExtensionCallback responses, with player and host responsibilities. Workspace dependencies include Quinn/Rustls transport components. These are useful architectural boundaries; no YARD implementation is adopted or pasted into Fieldlink.

## Proposed first end-to-end slice

Goal: two Arma clients, with TeamSpeak closed, exchange microphone speech over one Fieldlink test radio channel through a local voice server.

1. Create an original Fieldlink native client extension and a small local voice server. Use the available Windows C++ toolchain or explicitly establish a Rust toolchain first. Select and pin audio, Opus and secure transport dependencies after checking their build requirements and licenses.
2. Add an original minimal SQF test harness with one channel selector, PTT, connection status and player lifecycle events. Keep this harness separate from importing TFAR gameplay. Define a versioned bridge for connect, radio state, PTT, status and disconnect; use a stable session/player ID.
3. Feed native microphone capture into 20 ms mono Opus frames. Send frames only during PTT. Route through an authenticated local session, enforcing room/channel membership. Decode through a bounded jitter buffer and play through the recipient's chosen output device.
4. Connect radio state to a narrow TFAR adapter after the selected TFAR files and dependencies are audited. Keep TFAR-style gameplay as the destination, but prove the new voice path independently first.

Acceptance: two distinct clients hear each other on the same channel; different channels and released PTT are silent; death, disconnect and mission end stop transmission; reconnect does not reuse stale identity or PTT; missing audio devices produce visible status rather than an Arma hang. Verify bounded queue behavior under packet loss and no blocking network/audio work in extension calls. Record actual latency; do not claim a latency target was achieved before measurement.

Out of this slice: full TFAR UI/assets, terrain propagation, LR/DD parity, speakers, intercom, spectator/Zeus behavior, DSP parity, public hosting and deployment. These remain subsequent work.

## Concrete dependencies and unresolved points

- Native toolchain: Visual Studio 18 Community with the VC x86/x64 tools component is installed according to vswhere. cargo/rustc/cmake/cl were not on this PowerShell PATH; cargo was also absent at the usual user .cargo path. This does not prove Rust is absent everywhere. C++ build environment activation and an actual native compile remain untested.
- No existing Fieldlink audio, codec, transport, server or identity implementation exists. HEMTT success does not validate these components.
- Exact TFAR binary-to-commit provenance remains unresolved. Pin the chosen upstream revision and compare the intended imported files rather than assuming the supplied package equals HEAD.
- File-level TFAR reuse and third-party dependency audit is still required before import. YARD is GPL-3.0-only in the inspected Rust workspace; its code stays research-only. No GPL/APL-SA source combination has been made.
- Native packaging currently excludes all DLL/SO files intentionally. When a Fieldlink extension exists, add a narrowly controlled Fieldlink binary staging path, retaining reference exclusions.
- End-to-end microphone and multiplayer acceptance requires two usable clients/audio endpoints and an Arma runtime test. No device access, server launch, installation, commit, push or publication occurred during this investigation.
