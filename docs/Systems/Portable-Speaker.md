# JBL Charge 6 prop

## Implemented scope

`addons/speaker` owns the Charge 6 model and seven finishes. Find **JBL Charge 6** in Eden/Zeus under **Fieldlink > Communications Equipment**. Black retains `fieldlink_speaker_charge6`; the gray, pink, blue, purple, red and orange classes append `_<color>` to that name. It is a stationary decorative object, with native scripted vehicle attachment support. This does not implement music playback, phone pairing, an inventory item or player mounting actions.

The original model includes woven grille maps, raised orange-edged lettering, recessed ribbed end radiators, sculpted rubber bumpers, open strap sockets, playback/rear controls, battery diffuser, USB-C recess and bottom feet. No carrying strap is fitted. It is a reference-based approximation, not manufacturer CAD. Build 120 uses the user's chosen **1.5x artistic scale**, approximately **343.2 x 148.4 x 143.7 mm**, rather than the original 228.8 mm width. All game LODs and contacts share this scale; Geometry mass remains 0.96 kg. Existing vehicle offsets may need adjustment for the larger prop.

Four resolution LODs, a closed simplified shadow, convex Geometry/Fire Geometry/View Geometry, LandContact and Memory LODs are included. Origin is at the standing surface, with `autocenter=0`. Memory selections: `mount_bottom`, `interaction`, `sound_source`. The latter is a future integration point, not implemented audio.

Build 119 replaced the three-lobed end bumpers and separate suspension rings with continuous circular bumper/surround meshes. The radiator seats overlap the recessed disks, closing the former crescent gaps. The highest game LOD passes 15,552 near-end coverage rays across both faces.

Build 121 replaces destructive whole-mesh LOD reduction with protected silhouette geometry. All four visual LODs retain the same 5,422 grille/end-bumper/radiator faces; only smaller fittings are reduced. Triangle counts are now 13,998 / 10,566 / 7,990 / 6,257. This deliberately favors shape retention over the previous 595-triangle far mesh. Resolution names 1/2/3/4 order detail levels, not distances. Arma selects LODs dynamically; exact transition ranges cannot be promised. See [Bohemia's LOD reference](https://community.bistudio.com/wiki/LOD). Inspect all four levels and walk/zoom past multiple instances in-game.

Build 120 corrects the near-black exported color data: the old grille file contained sRGB bytes 2-6; the revised black grille contains 50-79. Source body normals were outward and radial shadow-occlusion checks were clear. Both texture sets now use Super materials and file-backed base-color maps instead of the old procedural hardware colors. Actual in-game lighting still requires review.

## Painting and custom finishes

Native Painter 2024 project: `E:/Arma/Ironburrow Mods/Models/JBL Charge 6/Painter/JBL_Charge6.spp`. The sibling FBX, Blender file, PBR PNG maps and README.txt are included. Created in installed Painter 2024 (10.1.2), not saved by a newer Painter release.

Body and Details are separate texture sets with unique 0-1 UVs matching the game model. Body has a continuous grille rectangle for stickers; small hardware projection overlaps were isolated. Each texture set contains seven selectable finish layers and a **Your stickers and paint** layer. Select one matching finish in each set, then paint above it. User-added layers were preserved during final refresh.

Normals are OpenGL in the Painter project. Base color is sRGB; roughness, metallic and normal maps are linear data. Custom exports need conversion to Arma PAA/RVMAT inputs. Named selections `body` and `details` allow matching base-color texture overrides. Avoid auto-unwrapping the supplied mesh if exporting back to this game prop.

## Vehicle attachment

Name the speaker `speaker1` and the vehicle `truck1` in Eden. Run once in `initServer.sqf`:

```sqf
speaker1 attachTo [truck1, [0, -1, 1]];
speaker1 setVectorDirAndUp [[0, 1, 0], [0, 0, 1]];
```

The offset is an example in the vehicle's model space. Adjust it for that vehicle and mounting location. The speaker's long axis is X; the logo faces -Y. Orientation vectors are relative to the vehicle while attached. `attachTo`'s optional memory point is on the target vehicle, not the speaker's `mount_bottom` selection.

To detach and place at a known level ground location, run on the server:

```sqf
detach speaker1;
speaker1 setVectorDirAndUp [[0, 1, 0], [0, 0, 1]];
speaker1 setPosATL [1234, 5678, 0];
```

Replace the example coordinates. For indoor or elevated surfaces use the actual surface position in ASL, not terrain height. House simulation intentionally avoids a tiny bouncing physics prop; detach does not make it fall under gravity. No per-frame attachment loop or external gameplay dependency is needed. Dedicated multiplayer and JIP behavior remain acceptance tests.

## Art source and provenance

Original geometry source: `E:/Arma/Ironburrow Mods/Models/JBL Charge 6/JBL_Charge6_Master.blend`, generated by `build_charge6.py`. Current enlarged authoring mesh: `Painter/JBL_Charge6_Painter.blend`. `prepare_painter.py` generates the shared UVs, colors, PBR maps, FBX and GLB; `export_arma.py` consumes that Painter blend and generates `JBL_Charge6_Arma.blend` and P3D LODs. Run Blender with `--factory-startup`; export requires locally installed Arma3ObjectBuilder and Arma 3 Tools ImageToPAA. Native .spp user painting is independent of procedural regeneration and must be preserved.

Geometry and fabric maps were authored for this task. Product photographs are visual reference only and are not shipped in the addon. JBL branding identifies the requested product; no manufacturer endorsement is claimed. Existing beacon tools were inspected read-only as a local export reference; no reference model or third-party geometry was imported.

- [Official product views](https://www.jbl.com/JBLCHARGE6BLKAM.html)
- [JBL dimensions and specifications](https://www.jbl.com/on/demandware.static/-/Sites-masterCatalog_Harman/default/dw68a6f401/pdfs/JBL_Charge_6_Specsheet_EN.pdf)
- [Bohemia attachTo reference](https://community.bistudio.com/wiki/attachTo)

## Runtime acceptance checklist

- Place in Eden and Zeus on terrain, pavement and an indoor table; inspect scale and feet.
- Inspect fabric, logo, end caps and USB panel in sun and shade; check RPT for missing resources.
- Walk past the object and test bullet collision; inspect shadows and distance LOD transitions.
- Attach to a land vehicle, boat and helicopter with vehicle-specific offsets; drive/fly, pitch and roll.
- Test dedicated server with two clients, a late joiner and driver locality transfer.
- Detach/reposition explicitly; verify no clipping or unexpected position change.

Packaging and Blender validation do not establish these in-game results.
