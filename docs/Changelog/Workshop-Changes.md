# Changelog

## [0.1.0.253] - 2026-12-20

- Added public broadcast stations with server-owned music, queues, live announcements, Eden/Zeus setup and vehicle/speaker tuning.
- Stations reuse the working music sender. Stuttering is confirmed resolved in the local test; regular music and acoustics remain unchanged.
- Station discovery uses a personal Scan button. Reduced repeated object searches and untouched receiver processing.
- Added default-off RPT timing and audio-buffer diagnostics.
- Improved SR assignment retry recovery and tablet login failure reporting.
- Added placed-radio Zeus configuration and incompatible-mod startup detection. Crows Zeus Additions is allowed; overlapping cTab, TFAR, ACRE and Crows EW systems are blocked.
- Excluded model.cfg from packaged PBOs. Native source remains in GitHub.

Validation: native broadcast, regular-music/acoustics and regression tests plus 90 SQF checks passed. Dedicated-server/JIP testing remains pending. Update clients and servers together.



## [0.1.0.206] - 2026-12-15

### Added
- Named tablet setups and independent Windows-account-encrypted save files, with legacy preference import and previous-file backups.
- Paired PRI/ADD channel plans, expandable personal channels, primary-frequency scanning, independent listening volumes and priority listening.
- Updated radio models and UV layouts.

### Fixed
- Radio transmission through tablet and ACE medical/repair UI actions, while retaining Arsenal blocking.
- Numbered radio recognition in saved loadouts and inventory assignment during Arsenal editing.

### Validation
- Automated native, SQF, browser and packaging checks passed.
- In-game migration/restart, cross-server profile permissions, ACE UI transmission and loadout acceptance tests remain pending.
- Clients and dedicated servers must update together. Saves are encrypted for the current Windows account; cross-account export is not included.
