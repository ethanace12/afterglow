# App Store campaign — Quiet Editions

Four final portrait screenshots for the English (U.S.) iPhone 6.9-inch slot. Each export is an opaque RGB PNG at 1320 × 2868 pixels. Other supported display sizes inherit this set through App Store Connect.

Upload in this order:

1. `iphone-6.9/01-Cover-Worthy.png` — finished cover
2. `iphone-6.9/02-Entirely-You.png` — editor
3. `iphone-6.9/03-Signature-Styles.png` — style collection, with Plus disclosure
4. `iphone-6.9/04-Daily-Inspiration.png` — Today screen

`Campaign-Overview.png` is a contact sheet for review, not an upload asset. Original simulator captures remain in `../screenshots/`; StoreKit review screenshots are unchanged.

## Reproduction

Run `node scripts/render_app_store_campaign.mjs` from the repository root with Node.js, `@napi-rs/canvas` 0.1.100, and `sharp` 0.35.4 available. The script also supports the original workstation's bundled dependency location. It composes the original app captures, licensed fonts, and background plate, then exports RGB PNGs without an alpha channel.

Instrument Serif and Instrument Sans are bundled under their accompanying SIL Open Font Licenses in `assets/`. The paper-and-light plate was created with the built-in image-generation tool; its art direction is documented in `DESIGN.md`. App interfaces and cover photos were not generated or retouched for this campaign.

Validation: all four dimensions, RGB color mode, opaque output, ordering, headline widths, supporting-copy widths, and visual composition checked. Native app code is unchanged by this asset update.
