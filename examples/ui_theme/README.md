# Standalone UI theme example

Pack this directory as `ib_example_ui_theme.pbo` using Arma Addon Builder (do not pack the entire Fieldlink repository). Retain the supplied `$PBOPREFIX$`, producing the virtual prefix `ib\example_ui_theme`. Place the PBO in your separate mod's `addons` directory, launch alongside Fieldlink, then choose **Tablet > Settings > UI appearance > Ironburrow Night (example)**.

This addon supplies an original blue palette and references stock Fieldlink artwork. It contains no third-party assets. To use custom artwork, place your PAA files beside this config and change the corresponding path to `\ib\example_ui_theme\your_file.paa`. Artwork must preserve stock screen/key positions and transparency. Copying only this directory is sufficient; no Fieldlink source changes are required.

The example is excluded from Fieldlink builds and is not automatically installed or selected. See [the API guide](../../docs/Systems/External-UI-Themes.md) in the source repository for fields, fallbacks and testing.
