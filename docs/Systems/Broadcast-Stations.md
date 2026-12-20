# Broadcast radio stations

Implemented locally in **0.1.0.242**. Packaging and automated checks are separate from pending Arma multiplayer acceptance. Nothing in this update deploys or publishes the mod.

## Equipment and operation

The first station uses Bohemia's `RuggedTerminal_01_communications_hub_F`. Place **Fieldlink > Broadcast Radio Station** (`fieldlink_broadcast_terminal`) for Eden attributes, or use the original communications hub and configure it at runtime. The server registers existing hubs once at mission startup and newly created hubs on the next frame through EntityCreated. It no longer searches the mission every five seconds. Custom CONEX stations, indoor console models and separate antenna objects are deferred.

Broadcasts are public to every faction. Anyone may operate a station, with one active operator at a time. Use **Operate broadcast station** through ACE interaction directly on the hub, or its scroll-menu fallback (also available with ACE). Clients attach interactions idempotently from the server-published station registry, without recurring nearby-object searches. Stay within five metres. Zeus can place **Configure Broadcast Station** onto an editable hub to operate it remotely. Live microphone use still requires the presenter's character near the hub.

First use sets the station name, frequency, coverage range, reception mode and microphone permission. Duplicate station frequencies are rejected. Unnamed stations do not transmit. Eden can preconfigure these settings and a playlist of server-library track titles, with optional automatic playback.

Defaults: 100 MHz, 5,000 metre coverage, Arcade reception, announcements allowed, automatic playback off. Supported frequencies are 88.0-108.0 MHz in 0.1 MHz steps; coverage is configurable from 100 to 100,000 metres.

## Server library

On the server, set **Configure Addons > Fieldlink Client and Server > Broadcast Stations > Server broadcast music folder** to an absolute local Windows folder containing MP3 files. For example, `D:\FieldlinkMusic`. The same existing MP3 catalog supports the root folder and playlist subfolders. Use music you have permission to broadcast.

Clients do not need those files. The server decodes and streams audio through Fieldlink's existing music relay. This requires the matching native extension on the server and clients, the existing voice/music network configuration, and Windows Media Foundation MP3 support on the server. This does not add Linux support or internet streaming.

Select library tracks and **Add to Queue**, then **Play**. Controls include Pause, Previous/Next Track, Repeat, Shuffle, Remove Track, library paging and Refresh Library. Shuffle visits each queued entry before repeating. Previous Track selects the preceding queue entry. Refresh imports new files without stopping the current song; the open panel updates automatically as scanning finishes. A missing server reply produces a connection timeout notice instead of leaving Connecting indefinitely, and retries continue. Empty libraries and decoder errors appear in the interface. Changing the server library folder clears runtime queues, preventing old catalog indices from selecting unrelated files.

Eden's **Server playlist titles** attribute accepts an SQF array such as `["Track One","Track Two"]`, using the titles shown in the station library. Missing titles are skipped. Runtime queues are limited to 128 entries. The station library exposes at most 4,096 tracks through 64-entry pages.

Playback belongs to the server. Leaving the panel, moving away, dying or disconnecting releases the operator lease without stopping the music. A new operator can take control. Joining listeners receive the current live stream rather than restarting the song. Queues and runtime setup last for the mission; cross-restart station persistence is not included.

## Live announcements

Hold **Broadcast station microphone**, default **Ctrl+B**, while operating a nearby station. Rebind it in **Configure > Controls > Configure Addons > Fieldlink**. Keyboard and mouse bindings work in the station panel. The panel indicates ON AIR while held.

Announcements also work while music is paused. Music is reduced during speech. Releasing the key, closing the panel, losing game focus, losing the operator lease, moving away, death, unconsciousness or EMP stops microphone access. The stream uses microphone audio, not captured game audio. Ordinary proximity, carried radios, intercom and phone processing remain unchanged.

## Listening

Open a vehicle's music radio or a portable speaker's music panel, claim its normal music controls, and choose **Radio Stations**. Press **Scan** to populate your personal station list, then select a result or enter a known frequency manually. The list starts empty each mission and remains unchanged until you press Scan again, including after closing/reopening the panel. Scans replace your results with named stations within range of the receiver being controlled. New stations require another scan. Other players have their own results; tuning a shared vehicle/speaker still affects that receiver under the existing controller permissions. Scanning does not interrupt playback. **Local Music** leaves broadcast tuning. **Back to Music** returns to existing volume, pause, EQ and personal mute controls.

Stations are public, but receiver controls retain the existing driver/aux/controller permissions. Other players can still lower or mute a nearby receiver for themselves. A station has no player-owned music file, so receiver-specific mute is the appropriate control rather than muting a departed presenter.

The existing output path retains cabin handling, obstruction, street routing, personal volume/mute, AI hearing and nearby-player/seat policies. Pausing a receiver or having no nearby listeners does not pause the server's station timeline. The existing eight-active-emitter budget is shared with ordinary music. Up to eight stations can be registered in a mission.

## Reception, damage and EMP

- **Arcade, default:** reliable reception inside the configured radius.
- **Realism:** distance, station height, antenna surroundings, terrain/building losses and active in-band jammers attenuate the received signal. This is an approximation using existing propagation helpers, not a full broadcast RF simulation. Expensive terrain probes run in the scheduled environment, one outstanding probe at a time, with cached results. No proximity or ordinary-music acoustic settings are changed.
- A destroyed hub stops transmitting. EMP disables the hub or receiver through the existing equipment outage/recovery rules. Recovering equipment resumes the retained playback state. A destroyed object that is deleted loses its station.

## Implementation and diagnostics

`addons/broadcast/` owns station configuration, control, tuning, reception and native station mixing. `StationService` uses the existing Media Foundation decoder and music relay. A server-owned source remains independent of player sessions. Operator requests validate the sending player, distance or editable Zeus access, current lease, values and queue limits. Clients select catalog indices; they never send filesystem paths.

Native message type 14 adds authorized presenter microphone frames. Existing voice and music messages remain intact. Use matching build 242 or later on server and clients for this feature. All authored RPT diagnostics use **Enable RPT Debug**, off by default. The hub is a base-game asset; no third-party audio or model was copied. Base-game hub dependency: `A3_Props_F_Decade_Objectives`.

## Validation and remaining acceptance

- `tools/Test-Broadcast.py`: production profile, authority, lease, queue/shuffle and receiver checks with explicit SQF-VM engine shims.
- `tools/Build-Native.ps1 -BroadcastTestFolder <local MP3 test folder>`: server library, bounds, server-owned stream, operator disconnect, pause/resume, disabled transmitter, tuning/reception, authorized announcements, release, refresh and deletion. Synthetic MP3 input; no microphone/playback device opened.
- Existing full native audio/radio/intercom regression suite and compatibility guard audit are retained.
- HEMTT packages the new broadcast PBO and rebuilt native extension; native source/test headers are excluded from PBO contents.

Pending live tests: Eden attributes/autoplay, ACE and non-ACE interaction, Zeus attachment and remote configuration, public cross-side listening, dedicated/JIP continuity, operator handoff, announcements and ducking, receiver volume/mute/cabin behavior, terrain performance, EMP recovery and destruction. See the [multiplayer test sheet](../Technical/Multiplayer-Test-2026-12-18.md).

## Timing diagnostics

Enable **Configure Addons > Fieldlink Debug > Enable RPT Debug** on the machine being investigated (server for registration and station processing, client for panel/nearby actions). Off by default. RPT lines beginning `Fieldlink timing` identify each section: `SLOW` for samples of at least 10 ms, rate-limited to once per section per two seconds, and `SUMMARY` with sample count, average and peak milliseconds every ten seconds for recurring sections. `tick_total` measures the complete broadcast update, while `request_claim` includes catalog retrieval. These sections overlap; their durations must not be summed. Disable debugging after collecting the reproduction log. Native playback and acoustic processing are unchanged.

Build 249 shares timing aggregation through the main addon and also measures voice/radio/speaker update sections. `Fieldlink frame gap` identifies gaps of at least 50 ms and includes game focus; compare its frame number with `SLOW` section records. A gap without a matching slow section does not identify the cause and may involve engine, other mods, native worker load or unmeasured work. Scheduled RF measurements can include scheduler delays. No playback behavior is changed by these diagnostics.

## Shared music sender and buffer diagnostics (253)

Each station now uses a server-source instance of the existing MusicClient sender. Its server mode supplies a server-library file, optional announcement mix, and tuned-receiver delivery, without opening an output device or a player connection. The independent StationService worker and duplicate clock were removed. Both source origins use the same sendSource path and fixed 20 ms clock. Regular music retains its existing connection, packet delivery and sending order; playback buffers, decoding, acoustic filters and routing are unchanged. Hosted servers can run their player's regular music alongside multiple independent server sources. Station deletion joins its sender outside the registry lock; generation tokens prevent callbacks from a removed station targeting its replacement.

With Enable RPT Debug enabled, audio diagnostics are sampled every five seconds. `Fieldlink broadcast sender` reports cumulative source ticks (summed across stations), long-delay resets, peak deadline lateness, emitted frames, empty source reads while music is requested, and caught worker errors. Empty reads can also occur during loading or track completion; they do not prove decoder starvation. `Fieldlink music buffers` reports existing receiver sent/received/mixed counters, stream starvation and device underruns with increases since the previous sample. These receiver counters cover regular music and broadcasts together. The first sample establishes a baseline; reconnect counter resets produce zero rather than negative deltas. Device underruns may be unavailable through the separate audio-host backend, so zero does not rule them out.

No extension diagnostics are polled or written to RPT while the debug option is off. Playback buffering is unchanged; this update addresses sender pacing, with runtime acceptance still required.
