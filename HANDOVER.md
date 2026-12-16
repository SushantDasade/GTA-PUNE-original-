# Handover – GTA Pune FC Road v1.8

## Current checkpoint
- Base: v1.7-visual-upgrade.
- Branch: v1.8-realistic-campus.
- Target engine: Godot 4.7.2, mobile renderer.
- Map and road layout are frozen; this pass does not expand roads or move landmarks.

## v1.8 changes
- Corrected the Main Building orientation: the ornate entrance facade now faces the south/courtyard approach (+Z), where the player approaches from FC Road.
- Preserved the U-shaped building footprint and primary collision bodies.
- Added three prominent arched entrance bays, three upper Gothic arched windows, circular stone windows, side-wing arched windows, balcony slabs/rails, stone courses, and richer stone materials.
- Kept the red-brown pitched roof treatment and added side-pavilion roof details.
- Added FC Road shop fascia/name boards, awnings, sale placards, stock crates, dustbins and streetlights along the existing frontage.
- Added subtle procedural normal detail and footpath slab joints for better surface response.
- No new roads or map expansion.

## Remaining placement decision
- The requested wada-pav cart is not yet placed because the current source does not define a second college gate. Confirm the second gate's location (a screenshot with the spot marked or approximate in-game coordinates) before placing the cart.

## Test in Godot 4.7.2
1. Download the ZIP for branch v1.8-realistic-campus.
2. Extract it and open the root-level project.godot.
3. Wait for imports and NoiseTexture2D resources to finish loading, then run the project.
4. Approach the Main Building from the south/courtyard side. Confirm the Gothic front facade, not the plain rear wall, faces the player.
5. Inspect the facade from close range and from both diagonal angles; check that arches, windows, balconies and roof do not float or clip.
6. Walk along the existing FC Road shop frontage; check name boards, awnings, sale signs, crates, bins and streetlights.
7. Verify building/prop collisions and check Android frame rate.

## Verification status
- GitHub source changes are committed.
- Godot editor parse/import, runtime, collision and Android device tests have not been run in this environment. Treat this as a test build until verified on your phone.
