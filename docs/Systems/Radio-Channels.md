# Radio channels and scanning

Current programmer behavior: build 236. Automated checks and packaging are separate from in-game acceptance.

## Personal programmer

Carried SR and LR programmers show personal channels only. Each family starts with ten editable slots and supports up to 128. Edit or Add Channel opens a native editor for the name, PRI/ADD frequencies and optional four-digit codes. Both frequencies must belong to that radio family. Blank codes disable protection. The separate frequency-list tab remains removed; manual frequency entry on the radio is still available.

Swap selects the row's PRI/ADD pair without changing master volume, ears or speaker mode. Editing the row alone does not retune. Manually retuning the radio displays MANUAL and does not overwrite a saved channel. Next/previous and direct-channel keybinds use the personal list.

The programmer displays the active channel number and name, or SWITCHING while waiting for the server. A brief gameplay notice appears after channel selection, and the transmit overlay includes the channel and actual frequencies. An unacknowledged request times out instead of indefinitely blocking manual tuning. Monitor button text changes immediately and the display uses an immutable cache signature, avoiding stale buttons from modified arrays. The editor retains typed values across periodic UI updates.

## Monitoring and listening

The Monitoring counter counts selected channel rows across every page in the displayed SR/LR family. Channels sharing a primary frequency/code count separately in the UI; the receiver still deduplicates those frequencies.

Click Monitor to add a channel's primary frequency to automatic scanning. Click it again to remove that channel. Removing the last monitored channel across both families stops scanning. There is no separate Scan button or scan-toggle keybind. New players have no monitored channels. Saved selections resume automatically, including when restoring radio settings.

SR PRI, SR ADD, LR PRI and LR ADD remain audible together. The existing receive-only scanner checks only monitored primaries, holds one audible frequency until 700 ms of quiet, and yields to traffic on any active receiver. PTT always uses the selected radio's PRI or ADD, never the channel the scanner happens to hear. Existing protection codes, radio ownership, propagation, towers and jammers still apply. Native audio and arbitration are unchanged by build 235.

The Audio tab retains independent PRI/ADD volume trims, ear routing and optional priority listening. Priority lowers other active streams to 35 percent and starts off each mission. Swapping channels preserves those controls.

## Saving

Personal plans, Monitor choices and volume trims use Fieldlink's existing encrypted saves folder beside the DLL. Save radio settings now also captures both personal channel plans, Monitor selections and selected channel identities. Restore radio settings restores these alongside the carried radios. Older saved radio snapshots without channel data still restore radios and leave the current personal plans intact. Autosaved channel edits do not mutate the explicit saved snapshot.

## Mission authoring

Radio Net Plan remains for fixed and placed radios, including their default channel and monitored choices. Existing Eden/Zeus module registrations, authoring functions and placed-radio behavior are retained. These mission records are no longer prepended to carried-radio programmers. No module deletion or mission migration is required.

## Controls and validation

Options > Controls > Configure Addons > Fieldlink > Radios provides rebindable shortcuts. Alt+Left/Right cycles SR channels; Ctrl+Alt+Left/Right cycles LR. Alt+1 through Alt+0 selects SR slots 1 through 10; Ctrl+Alt+1 through Ctrl+Alt+0 selects LR slots 1 through 10. Later slots are available through cycling and the programmer. Volume, ear cycling and priority controls remain initially unbound. The obsolete scan-toggle registration is removed.

Ownership: programmer/channel functions belong to addons/radios. The existing ACE save/restore entry point delegates channel snapshots to that interface. Debug messages respect default-off Enable RPT Debug.

Pending runtime checks:

1. SR/LR layouts at supported UI scales, Edit/Add/Cancel, long names, paging, hide/show and radio dragging.
2. Rapid Monitor clicks without refreshing. Edit a monitored row and verify its new primary is scanned.
3. Save radio settings, alter channels and monitors, restore, reconnect and restart Arma. Verify another player's list is independent.
4. Swap and keybind selection with delayed dedicated-server replies. Confirm current-channel feedback and PTT frequencies.
5. Receive all four active slots while one scanned primary yields to active traffic. Confirm removing the final Monitor stops scanning.
6. Existing Radio Net Plan fixed/placed radios still load their authored defaults and monitor lists, including handsets.

## UI transmission (build 204)

The four PTT bindings work through ordinary UI screens, including the tablet and ACE treatment/repair progress dialogs. ACE Arsenal and vanilla Arsenal explicitly block PTT. Existing communication policy still applies. Display forwarding reads current CBA bindings and handles physical key release across screens/modifier changes; closing the originating display or losing focus releases transmission. This does not enable game-background capture in menus. In-game testing remains pending; offline input tests and packaging have passed.

## Arsenal loadouts (build 205)

Numbered SR/LR radios resolve to their generic base for Arsenal availability checks. Existing CBA loadout hooks store generic items and separate radio settings. Restricted arsenals must include the generic item. While ACE or vanilla Arsenal is open, Fieldlink leaves inventory editing to Arsenal and defers numbered identity assignment until it closes. Late assignment replies cannot replace items during editing. In-game acceptance remains pending.

## Independent storage (build 206)

Personal channel plans, scan monitor choices, PRI/ADD gain and explicit radio-settings snapshots now use Fieldlink's encrypted saves folder beside the DLL. Legacy profile entries are imported read-only when no settings file exists and are persisted on the next successful save. CBA keybindings and addon settings remain under CBA management. Native file and SQF tests pass; in-game persistence acceptance is pending.
