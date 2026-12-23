# Jujutsu Stickman Battles — Godot 4

This folder is the start of the new 2D side-view game project. The old Android/Canvas prototype remains separate and is not being presented as the finished game.

## Current milestone: combat graybox
- Side-view arena and health bars
- Player movement, jump, dash and four-hit combo counter
- Basic enemy approach and attack behavior
- Touchscreen controls
- Fighter state machine (idle, run, jump, attack, hit, dash, KO)

## Important
The current fighters and Shibuya-like background are temporary debug drawings. They are **not** the final anime art. The next production steps are:
1. Replace fighter debug drawings with original, properly animated sprite sheets.
2. Add animation blending, frame timing, attack hitboxes and hurtboxes.
3. Build character select, lobby, progression and rank UI.
4. Add authored arena backgrounds, VFX, sound and music.
5. Configure and test signed Android exports on real devices.

## Run
Open this folder in Godot 4.x and run `scenes/main.tscn`.


Android APK builds are handled by `.github/workflows/build-godot-android.yml` on GitHub Actions.


## Visual and arena update
- Twelve full-body fighter portraits are shared by character-selection cards and battle rendering, so the selected art is the same in both places.
- Four illustrated arena backgrounds: Tokyo school courtyard, Shibuya neon crossing, underground metro platform, and cursed shrine.
- Arena selection now uses visual thumbnails and descriptions; the active arena is drawn behind combatants with location-tinted ambient particles.
- Fighter-specific accessories and silhouettes have been added to the full-body art.

## Combat update
- Character-specific cursed techniques with individual damage, range, cooldown and visual color.
- Domain expansion ultimates with arena-wide impact, unique domain titles, screen flash and shake.
- Floating damage numbers and impact sparks.
- Keyboard: L/C for technique, U/V for domain expansion. Mobile: use the two new battle HUD buttons.
