# Mission radio presets

Implemented in 0.1.0.90, awaiting in-game validation.

## Eden setup

1. Place Fieldlink > Radio Net Plan. No synchronization is required.
2. Open its attributes and choose Edit Radio Channels.
3. Fill the ten starting rows as needed. Add Channel creates more rows. Blank rows are ignored.
4. Enter a name, frequency and optional four-digit code. Leave code blank to disable code protection for that slot. Leading zeros are preserved.
5. Choose Use Channels, then confirm the module attributes. Set Audience if the plan should be limited to one side; Everyone is the default.

Frequencies 100.0 through 512.0 belong to the 152. Frequencies 30.0 through 99.9 belong to the LR-20. Whole frequencies and tenths are accepted. There is no manual radio type selector. Names are limited to 24 characters and the combined mission plan to 128 presets.

## Radio use

Open the appropriate radio. A programmer appears to its right when compatible presets exist. SET under PRI or ADD loads that frequency and optional code into that slot on the selected radio. The other slot, volume, speaker and ear settings are preserved. The programmer shows no codes. The normal radio CODE editor is unchanged.

Use paging for more than six entries. Show/hide preference is retained for each radio family during the current Arma session. The programmer follows the movable 152; the LR layout makes room for it. No separate Signal Tool item is required and this panel grants no Signal Tool apps.

## Zeus

Place Configure Radio Presets to open the mission plan editor. New, Save and Delete update the shared plan during play. Each entry has name, frequency, optional code and audience. Concurrent edits use revision checks; a stale editor reloads the current plan instead of overwriting it. Deleting a preset does not retune radios that already used it.

## Validation checklist

- Create and reopen an Eden table, including more than ten rows, then save/reload the mission.
- Test both frequency bands, blank codes and a leading-zero code such as 0042.
- Verify PRI and ADD on multiple radio instances without modifying the other slot.
- Check paging, hide/show, handset movement and screen clipping at different UI scales.
- Edit through Zeus while another player's programmer is open; test concurrent curator edits.
- Verify audience filtering, late joiners and dedicated-server assignment.

Offline validation covers input normalization and slot mutation. HEMTT compilation does not establish editor UI or multiplayer runtime behavior.
