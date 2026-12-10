# Fieldlink 0.1.0.139: KAT and ACM medical support

- Optional medical adapters activate only when the corresponding mod is loaded. No new mandatory dependencies.
- KAT/ACM breathing readings and mod-specific airway/chest details appear in Squad Medical; SpO2 is shown in torso detail.
- ACM adds internal bleeding, clotted/wrapped wounds and splint status.
- Color indicators account for supported mod states. Missing readings stay N/A, recoverable arrests remain Red, and Black still means dead.
- Details remain read-only, with existing squad filtering, BFT locator and MASCAL flow.

Build and all 14 packaged files verified. 61 adapter checks, extended Medical browser tests and 8343 existing tablet checks passed. Dedicated-server and live medical-mod comparisons are added to the multiplayer checklist and remain pending. PIR remains deferred.

Full history: docs/Changelog/Full-Change-History.md (local source, not published).
