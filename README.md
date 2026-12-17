# GTA Pune – FC Road v1.8

A Godot 4.7.2 mobile prototype based around Fergusson College and the surrounding FC Road blockout.

## v1.8 realistic campus pass
- Corrected the Fergusson College Main Building so its ornate Gothic front facade faces the south/courtyard approach.
- Added arched entrance bays and windows, circular stone details, balcony rails, stone courses and richer stone materials.
- Added FC Road shop fascia boards, awnings, sale placards, stock crates, dustbins and streetlights.
- Added subtle procedural normal detail and footpath slab joints for better surface response.
- Preserved the existing map, road layout, landmarks, player spawn and controls.
- Balanced visual detail for the Godot mobile renderer.

## Open and test
1. Download the ZIP for branch **v1.8-realistic-campus** and extract it.
2. Open the extracted folder's **project.godot** file in Godot 4.7.2.
3. Wait for imports and NoiseTexture2D resources to finish loading, then press Play.
4. Approach the Main Building from the south/courtyard side and inspect the facade from several angles.
5. Walk along FC Road and inspect the new shop and street props.
6. Check collisions and Android performance before treating this as a stable build.

## Controls
- Left virtual joystick: move.
- Drag the right side of the screen: look around.
- MODE button: switch WALK / FLY.
- UP / DOWN: vertical movement in FLY mode.

## Testing status
GitHub source changes are committed. Godot import/runtime and Android device performance have not been tested in this environment. The wada-pav cart still needs the exact second-gate location confirmed before placement.


### v1.9 site-plan correction
- Site-plan orientation pass: moved the complete U-shaped Main Building assembly to the marked north-east campus position (world centre x=132, z=-65), rotated its front entrance toward the west/parking side, and kept both wings extending behind the entrance.
- Added a collision-enabled roadside wada pav cart at the user-marked west-side second-gate location (world centre x=-132, z=42), with its serving side facing the roadside.
