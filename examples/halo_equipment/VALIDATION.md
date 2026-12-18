# Local validation and runtime checklist

Target: Fieldlink 0.1.0.215. Example version: 0.1.0.1.

Validated locally on 2026-12-16: 4,617 production radio-family/identity/device-capability checks; all 21 radio actions per style checked for bounds and overlap; tablet protocol preservation and native map/feed transparency checked at 960x540, 1280x800 and 1920x1080. Standalone HEMTT build succeeds with four SQF files and one PBO. Original PAA textures, browser document and PBO prefix were inspected. Browser screenshots are design previews and do not prove native Arma rendering or multiplayer behavior.

## In-game acceptance still required

- Equip each of the six unnumbered radios; confirm allocation, correct SR/LR band, live frequency display and automatic matching UI.
- Carry two differently styled radios and switch with RADIO. Check that the prior layout and periodic rendering callback are removed.
- Test digits, ENT/CLR, PRI/ADD, protection, volume with both mouse buttons, ears and loudspeaker routing.
- Open Frequencies, Channels and Audio in the programmer. Test paging, setting frequencies, monitoring, swapping, scan toggles and independent audio settings.
- Equip only the custom programmer with a stock radio; verify that its panel overrides the radio's programmer appearance.
- Open the TACPAD, visit BFT, cameras/UAV, Op Board, OrBat and Settings. Check F-key hit regions, map input and native recovery.
- Open the signal tool; test detector, rescue beacon and hacking views, SIZE, PIN and CLOSE.
- Repeat at small/normal/large Arma UI scales and a narrower aspect ratio.
- Save and reload custom radios through ACE/standard loadouts; verify custom families remain intact.
- Test the example on server and clients together, including JIP, tablet slot login and signal-tool permissions. This package does not replace multiplayer acceptance.
