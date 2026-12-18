# Fieldlink radio model sources

Build 218 adds [placed stations, persistent dropped speakers and shared handsets](World-Radios.md) using these existing assets. The original model-only scope below describes the earlier model integration.

## Scope

Build 202 replaces the inherited inventory models for Fieldlink 152 and Fieldlink LR-20 with original 3D assets. This pass adds models and textures only. Placement, pickup, deployed-radio controls, live model display text and world radio reception are separate work. Existing radio UI artwork and audio behaviour are unchanged.

The models follow Fieldlink's existing UI design: olive handheld 152 with antenna, PTT, keypad, battery and belt clip; wider LR-20 enclosure with carry handle, rotary controls, keypad, display, battery latches and connector cap. No third-party model or texture was imported. Size is an original design choice rather than manufacturer-certified dimensions.

## Ownership and files

- `addons/short_range/data` owns `fieldlink_152.p3d`, its RVMAT and three PAA maps.
- `addons/long_range/data` owns `fieldlink_lr20.p3d`, its RVMAT and three PAA maps.
- Editable sources are in `E:\Arma\Ironburrow Mods\Models\Fieldlink Radios`. No new addon or dependency was introduced.
- Existing base class names and unique instance inheritance remain intact. The shared placeholder model macro remains because the phone and tablet still use it.

Each model has one material / texture set with uniquely packed UVs. Build 203 replaces the fragmented automatic projection with component-aware panels: casing on the left 70 percent, controls at the upper right, hardware at the lower right. Bevels stay projected with their parent panel, and cylindrical sides use continuous wraps. Lettering, knurls and shallow grip details are baked from the detailed source onto the painting mesh rather than assigned tiny independent islands.

Source files are explicitly named `_source.blend` (separate detailed parts), `_paint.blend` and `_paint.fbx` (triangulated painting mesh), `_arma.blend` (export LODs), `_UV.svg` (wireframe guide), and `_AtlasGuide.svg` (named panel guide). `layout_uvs.py` owns the component projections and grouped layout. `Before-UV-Rework-202.zip` preserves the previous painting mesh and PNGs; old textures do not match the new UVs. Use the updated FBX and all matching maps together.

## Texture editing

The authoritative files are 4096-square PNGs: `_BaseColor.png` in sRGB and `_Roughness.png`, `_Metallic.png`, `_Normal.png` as linear data. Normals use OpenGL +Y convention and contain baked fine geometry detail. The model display lettering is static standby text.

Import the FBX into Substance Painter 2024 using Metallic/Roughness and OpenGL normals. Load the matching PNGs into a fill layer and add stickers above it. The deliverable is an FBX painting mesh, not a native SPP project.

`Export-Textures.ps1` rebuilds only `_co.paa`, `_nohq.paa` and `_smdi.paa`. It flips the normal green channel for Arma and derives specular/gloss from the roughness/metallic sources. Temporary conversion maps are removed. Do not paint directly into PAA or overwrite model maps with the separate UI images.

`build_radios.py` regenerates geometry and its initial textures, overwriting generated assets. Preserve any custom paint under another filename before running it. `export_models.py` exports game geometry from the existing painting meshes without rebaking texture sources.

## LOD policy and remaining checks

Four visual LODs preserve the housing, antenna, handle, controls and display. Lettering and fine grip detail are in the shared textures. Only small remaining fittings are reduced. Protected faces are checked by coordinate signature. This deliberately favours close-up appearance; dense scenes still require performance review.

Geometry, View, Fire, Shadow and Memory LODs complete the nine-LOD inventory model export. Collision/shadow envelopes are deliberately simple in this pass. Detailed placed-prop contact/collision belongs to the subsequent deployment work. Memory points reserve `mount_bottom`, `interaction` and `sound_source`, but do not implement audio.

Validation output lives beside the sources in `_validation.json` and `texture_and_mesh_checks.json`. Blender previews do not establish Arma lighting, inventory orientation or multiplayer behaviour. Check both radios in inventory/ground holders and at several view distances in Arma before runtime acceptance.
