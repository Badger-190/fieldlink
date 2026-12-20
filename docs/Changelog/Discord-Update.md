# Fieldlink 0.1.0.253

- Added public broadcast stations with server-owned music, queues, live announcements, Eden/Zeus setup and vehicle/speaker tuning.
- Stations reuse the working music sender. Stuttering is confirmed resolved in the local test; regular music and acoustics remain unchanged.
- Station discovery uses a personal Scan button. Reduced repeated object searches and untouched receiver processing.
- Added default-off RPT timing and audio-buffer diagnostics.
- Improved SR assignment retry recovery and tablet login failure reporting.
- Added placed-radio Zeus configuration and incompatible-mod startup detection. Crows Zeus Additions is allowed; overlapping cTab, TFAR, ACRE and Crows EW systems are blocked.
- Excluded model.cfg from packaged PBOs. Native source remains in GitHub.

Validation: native broadcast, regular-music/acoustics and regression tests plus 90 SQF checks passed. Dedicated-server/JIP testing remains pending. Update clients and servers together.

Published to Steam Workshop on 2026-12-20. Source checkpoint: aa0f037 on Dev.

Full history: https://github.com/Badger-190/fieldlink/blob/Dev/docs/Changelog/Full-Change-History.md
