# Radio jamming

## First pass, build 232

Configure Addons > Fieldlink Jamming > Reception contains server-authoritative **Jamming mode** (Realism by default) and **Jamming strength** (default 1, range 0 to 2). Zero strength disables radio interference. These are independent of the existing radio propagation mode.

- **Realism:** measures interference at the receiving antenna. Terrain, buildings, foliage and antenna surroundings use the existing frequency-aware RF loss calculation. Strong incoming signals retain more usable quality than weak signals under the same interference. Multiple jammers add interference, with a bounded total.
- **Arcade:** uses receiver distance and the jammer's directional coverage, with a strong inner half and a smooth outer falloff. Terrain probes are disabled. The strongest overlapping jammer wins.
- Both preserve frequency bands, directional bearing, 30-second warm-up, hacking, transport shutdown and operator controls. Receiver interference changes blend over approximately 350 milliseconds. Shutdown and leaving the selected frequency band clear interference immediately.
- A transmission crossing a jammer area is not blocked solely because of that crossing. Its receiving antenna must be affected. Tower hops and physical radio speakers use the same receiver rule.

This is a calibrated gameplay model, not a measured RF power budget. Realism uses three-dimensional antenna distance; Arcade uses horizontal distance. Coverage graphics remain nominal footprints, not terrain-aware guarantees. Friendly radios are affected in matching bands too. Side immunity, idle jamming hiss and detailed power controls are deferred.

## Performance and boundaries

The server requests at most four geometry probes per scheduled worker, started no more often than every 0.25 seconds, with a yield between probes and no overlapping worker. Cached results refresh after two seconds or three metres of endpoint movement, expire for reception after six seconds, and are bounded in native storage. Until a fresh shielding result arrives, geometric interference applies. Dense missions still require frame-time testing.

No proximity, music, intercom, phone or radio playback DSP was changed. No voice echo or reverb was introduced. Existing radio reception can be reduced by the jammer; music and ordinary proximity are not jamming targets. Tablet communications remain unaffected.

The native jammer bridge now includes altitude. Deploy the matching scripts and native DLL together.

## Validation and Friday test

Automated checks exercise receiver coverage, frequency bands, directional bearing, strength, shielding cache, mode switching, smoothing, authenticated radio/tower routing and scheduled-worker boundaries. Existing audio and physical-radio regressions remain required. Automated checks do not prove Arma geometry or dedicated-server performance.

1. Establish clear SR and LR reception with the jammer off, including a placed speaker.
2. In Arcade, move the receiver through the soft edge and directional cone. Keep the receiver outside while the transmitter path crosses the footprint; it should remain usable.
3. In Realism, compare exposed and terrain-shielded receiving antennas at similar distances. Compare strong and weak transmitters, then two overlapping jammers.
4. Check matching/nonmatching bands, warm-up, shutdown, rotation, transport and destruction. Repeat with a tower relay and placed radio.
5. Confirm music, proximity, intercom and handset playback retain their working behavior. Check frame time with several jammers and receivers; enable RPT debug only while collecting measurements.

## Reference

Read-only study: local Reference/TRE/tre_sys_jamming, extracted version 1.1.0.1. Relevant functions: getJammingAt, applyJamming, jammedSignal, handleJammingReturn and jammerAntennaPosition. No upstream revision was present and no TRE implementation was copied. Fieldlink owns its receiver model, scheduling and bridge.
